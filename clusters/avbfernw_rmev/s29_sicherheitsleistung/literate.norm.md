# AVBFernwärmeV § 29 — Sicherheitsleistung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(avbfernw_rmev, § 29, 46199, 47023, 564b2c397659d2cc94ec1ab766c33c10afe7af5596e1a47dfa70aaac6c211d45) -->
```xml-slice
<Content><P>(1) Ist der Kunde oder Anschlußnehmer zur Vorauszahlung nicht in der Lage, so kann das Fernwärmeversorgungsunternehmen in angemessener Höhe Sicherheitsleistung verlangen.</P><P>(2) Barsicherheiten werden zum jeweiligen Basiszinssatz nach § 247 des Bürgerlichen Gesetzbuchs verzinst.</P><P>(3) Ist der Kunde oder Anschlußnehmer in Verzug und kommt er nach erneuter Zahlungsaufforderung nicht unverzüglich seinen Zahlungsverpflichtungen aus dem Versorgungsverhältnis nach, so kann sich das Fernwärmeversorgungsunternehmen aus der Sicherheit bezahlt machen. Hierauf ist in der Zahlungsaufforderung hinzuweisen. Kursverluste beim Verkauf von Wertpapieren gehen zu Lasten des Kunden oder Anschlußnehmers.</P><P>(4) Die Sicherheit ist zurückzugeben, wenn ihre Voraussetzungen weggefallen sind.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 29 Abs. 3 Satz 1** (Befriedigung aus der Sicherheit, wenn der Kunde oder Anschlußnehmer in Verzug ist und nach erneuter Zahlungsaufforderung nicht unverzüglich seinen Zahlungsverpflichtungen nachkommt, mit dem Hinweis in der Zahlungsaufforderung). The other parts are out of scope: § 29 Abs. 1 (Sicherheitsleistung bei fehlender Vorauszahlungsfähigkeit, „in angemessener Höhe“), § 29 Abs. 2 (Verzinsung von Barsicherheiten nach § 247 BGB), § 29 Abs. 3 Satz 3 (Kursverluste bei Wertpapieren) and § 29 Abs. 4 (Rückgabe der Sicherheit). The legal consequence of Satz 1 (sich aus der Sicherheit bezahlt machen) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 3 Satz 1 and zweiter Satz) | Kind | Role |
|---|---|---|---|
| `in_verzug` | „Ist der Kunde oder Anschlußnehmer in Verzug“ | BOOL | `trigger` |
| `nach_erneuter_zahlungsaufforderung_nicht_nachgekommen` | „und kommt er nach erneuter Zahlungsaufforderung nicht unverzüglich seinen Zahlungsverpflichtungen aus dem Versorgungsverhältnis nach“ | BOOL | condition in `holds` |
| `hinweis_in_zahlungsaufforderung` | „Hierauf ist in der Zahlungsaufforderung hinzuweisen.“ | BOOL | condition in `holds` |

The slice states no number in Abs. 3 Satz 1, so no integer element is used. No day count or period is stated for „unverzüglich“, so it is kept inside the Boolean element `nach_erneuter_zahlungsaufforderung_nicht_nachgekommen` and is not converted into an integer.

The notice sentence „Hierauf ist in der Zahlungsaufforderung hinzuweisen“ is read as a formal requirement stated in the same subsection, and is therefore modelled as a condition of `holds`. Whether a notice defect has any further effect is not stated in the slice and is not modelled.

## Verdict rule

- **`Silent`:** `in_verzug` is false. The rule is not engaged.
- **`Holds`:** `in_verzug` is true, and `nach_erneuter_zahlungsaufforderung_nicht_nachgekommen` and `hinweis_in_zahlungsaufforderung` are both true.
- **`Negated`:** `in_verzug` is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six distinct input vectors: Holds (all true); Silent with all false (C2) and Silent with the trigger flipped from Holds (C4); Negated with both conditions false (C3), with the renewed-demand condition flipped from Holds (C5) and with the notice condition flipped from Holds (C6).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `hinweis_in_zahlungsaufforderung` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/versorgungsunternehmen.json` (Fernwärmeversorgungsunternehmen, Gläubiger) and `seats/kunde_anschlussnehmer.json` (Kunde oder Anschlußnehmer, Sicherheitsgeber) map the same three core fields. The default question on each seat names both alternatives „Kunde“ and „Anschlußnehmer“. The renewed-demand question names both „erneuter Zahlungsaufforderung“ and „nicht unverzüglich“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
