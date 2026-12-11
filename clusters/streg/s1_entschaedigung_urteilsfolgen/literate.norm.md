# StrEG § 1 — Entschädigung für Urteilsfolgen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(streg, § 1, 1793, 2243, 20074440838e0afbead91097f581e544964df21a69a8a57aa796e4f2fc58b0b3) -->
```xml-slice
<Content><P>(1) Wer durch eine strafgerichtliche Verurteilung einen Schaden erlitten hat, wird aus der Staatskasse entschädigt, soweit die Verurteilung im Wiederaufnahmeverfahren oder sonst, nachdem sie rechtskräftig geworden ist, in einem Strafverfahren fortfällt oder gemildert wird.</P><P>(2) Absatz 1 gilt entsprechend, wenn ohne Verurteilung eine Maßregel der Besserung und Sicherung oder eine Nebenfolge angeordnet worden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 1 Abs. 1** (Entschädigung aus der Staatskasse für Schäden durch eine strafgerichtliche Verurteilung, soweit die Verurteilung nach Rechtskraft im Wiederaufnahmeverfahren oder sonst in einem Strafverfahren fortfällt oder gemildert wird). Out of scope: **§ 1 Abs. 2** (entsprechende Anwendung, wenn ohne Verurteilung eine Maßregel der Besserung und Sicherung oder eine Nebenfolge angeordnet worden ist). The legal consequence („wird … aus der Staatskasse entschädigt“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `schaden_durch_verurteilung` | „Wer durch eine strafgerichtliche Verurteilung einen Schaden erlitten hat“ | BOOL | `trigger` |
| `verurteilung_rechtskraeftig` | „nachdem sie rechtskräftig geworden ist“ | BOOL | condition in `holds` |
| `verurteilung_fortgefallen_oder_gemildert` | „im Wiederaufnahmeverfahren oder sonst … in einem Strafverfahren fortfällt oder gemildert wird“ | BOOL | condition in `holds` |

The slice states no number in Abs. 1, so no integer element is used. The extent limit „soweit“ is not modelled as an integer; it is covered by the Boolean `verurteilung_fortgefallen_oder_gemildert`, which asks whether the conviction is abolished or mitigated at all.

## Verdict rule

- **`Silent`:** `schaden_durch_verurteilung` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `verurteilung_rechtskraeftig` and `verurteilung_fortgefallen_oder_gemildert` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, one all-false base Negated, two Silent, and two Negated cases that flip one of the two conditions from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness` (conviction not final), `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `verurteilung_fortgefallen_oder_gemildert` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/betroffene_person.json` (Antragstellende) and `seats/staatskasse.json` (Entschädigungsschuldnerin) map the same three core fields. The trigger question on each seat names the damage and the conviction. The finality question names „rechtskräftig“. The abolition question names both alternatives of the statute: „im Wiederaufnahmeverfahren oder sonst in einem Strafverfahren“ and „fortfällt oder gemildert“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
