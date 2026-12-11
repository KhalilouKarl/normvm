# FamGKG § 7 — Verjährung, Verzinsung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famgkg, § 7, 24061, 25388, 2e8974b9acf3e4e385f40006eedf66e534651a482eab424d85894f6d456c9cd3) -->
```xml-slice
<Content><P>(1) Ansprüche auf Zahlung von Kosten verjähren in vier Jahren nach Ablauf des Kalenderjahres, in dem das Verfahren durch rechtskräftige Entscheidung über die Kosten, durch Vergleich oder in sonstiger Weise beendet ist. Bei Vormundschaften und Dauerpflegschaften beginnt die Verjährung mit der Fälligkeit der Kosten.</P><P>(2) Ansprüche auf Rückerstattung von Kosten verjähren in vier Jahren nach Ablauf des Kalenderjahres, in dem die Zahlung erfolgt ist. Die Verjährung beginnt jedoch nicht vor dem in Absatz 1 bezeichneten Zeitpunkt. Durch Einlegung eines Rechtsbehelfs mit dem Ziel der Rückerstattung wird die Verjährung wie durch Klageerhebung gehemmt.</P><P>(3) Auf die Verjährung sind die Vorschriften des Bürgerlichen Gesetzbuchs anzuwenden; die Verjährung wird nicht von Amts wegen berücksichtigt. Die Verjährung der Ansprüche auf Zahlung von Kosten beginnt auch durch die Aufforderung zur Zahlung oder durch eine dem Schuldner mitgeteilte Stundung erneut. Ist der Aufenthalt des Kostenschuldners unbekannt, genügt die Zustellung durch Aufgabe zur Post unter seiner letzten bekannten Anschrift. Bei Kostenbeträgen unter 25 Euro beginnt die Verjährung weder erneut noch wird sie gehemmt.</P><P>(4) Ansprüche auf Zahlung und Rückerstattung von Kosten werden nicht verzinst.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 7 Abs. 1 Satz 1** (Verjährung der Ansprüche auf Zahlung von Kosten). Out of scope: § 7 Abs. 1 Satz 2 (Beginn bei Vormundschaften und Dauerpflegschaften mit der Fälligkeit), § 7 Abs. 2 (Rückerstattungsansprüche), § 7 Abs. 3 (Anwendung des Bürgerlichen Gesetzbuchs, erneuter Beginn, Zustellung, Kleinbeträge) and § 7 Abs. 4 (keine Verzinsung). The legal consequence of Satz 1 („verjähren“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1 Satz 1) | Kind | Role |
|---|---|---|---|
| `zahlungsanspruch_kosten` | „Ansprüche auf Zahlung von Kosten“ | BOOL | `trigger` |
| `verfahren_beendet` | „das Verfahren durch rechtskräftige Entscheidung über die Kosten, durch Vergleich oder in sonstiger Weise beendet ist“ | BOOL | condition in `holds` |
| `vierjahresfrist_abgelaufen` | „in vier Jahren nach Ablauf des Kalenderjahres, in dem das Verfahren … beendet ist“ | BOOL | condition in `holds` |

The period is stated in years, so it is modelled as one Boolean element (`vierjahresfrist_abgelaufen`), not as an integer. The slice states no euro amount in Satz 1, so no EUR_CENTS element is used.

Modelling note: the period runs from the calendar year in which the proceedings ended. The end of the proceedings and the elapsed period are kept as two elements because the statute names them as separate conditions. This split is a modelling choice and is open for review.

## Verdict rule

- **`Silent`:** `zahlungsanspruch_kosten` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `verfahren_beendet` and `vierjahresfrist_abgelaufen` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six distinct cases: one Holds, three Negated (including the isolated flips of `vierjahresfrist_abgelaufen` and `verfahren_beendet`), and two Silent (including the isolated flip of `zahlungsanspruch_kosten`).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `vierjahresfrist_abgelaufen` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/kostenglaeubiger.json` (Kostengläubiger) and `seats/kostenschuldner.json` (Kostenschuldner) map the same three core fields. The trigger question names the statutory object („Ansprüche auf Zahlung von Kosten“). The end-of-proceedings question names every alternative of Satz 1: „rechtskräftige Entscheidung über die Kosten“, „Vergleich“ and „sonstige Weise“. The period question names „vier Jahre“ and „nach Ablauf des Kalenderjahres“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
