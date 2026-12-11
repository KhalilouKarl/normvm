# FamFG § 115 — Zurückweisung von Angriffs- und Verteidigungsmitteln

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 115, 264136, 264584, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>In Ehesachen und Familienstreitsachen können Angriffs- und Verteidigungsmittel, die nicht rechtzeitig vorgebracht werden, zurückgewiesen werden, wenn ihre Zulassung nach der freien Überzeugung des Gerichts die Erledigung des Verfahrens verzögern würde und die Verspätung auf grober Nachlässigkeit beruht. Im Übrigen sind die Angriffs- und Verteidigungsmittel abweichend von den allgemeinen Vorschriften zuzulassen.</P></Content>
```

## Tatbestand → elements

Modelled sentence: **§ 115 Satz 1** (the rejection rule for Angriffs- und Verteidigungsmittel in Ehesachen and Familienstreitsachen). The conditions of the rule are: the means are not submitted in time, admission would delay the proceedings in the court's free judgment, and the lateness rests on gross negligence. Satz 2 (`Im Übrigen sind … zuzulassen.`) states the general rule for all other cases and is not modelled as an element; it is out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `late_submission` (trigger) | BOOL | `Angriffs- und Verteidigungsmittel, die nicht rechtzeitig vorgebracht werden` | `lateSubmission` |
| `delays_proceedings` | BOOL | `wenn ihre Zulassung nach der freien Überzeugung des Gerichts die Erledigung des Verfahrens verzögern würde` | `delaysProceedings` |
| `gross_negligence` | BOOL | `die Verspätung auf grober Nachlässigkeit beruht` | `grossNegligence` |

No element is an integer: the slice states no amount, period or count. The consequence (`zurückgewiesen werden`) is not an input element. `Holds` means that the conditions of Satz 1 are met and the rejection rule applies. The scope `In Ehesachen und Familienstreitsachen` is the proceeding type and is not modelled as a separate element; the input facts are taken to concern such a proceeding.

## Verdict rule

- **`Holds`:** `late_submission`, `delays_proceedings` and `gross_negligence` all hold (`holds` = `all` of the three elements).
- **`Negated`:** `late_submission` holds but at least one of the two further conditions fails.
- **`Silent`:** `late_submission` fails. The means were submitted in time, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS115`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: late means, admission would delay the proceedings, gross negligence present (`Holds`) versus the same facts without gross negligence (`Negated`). Only `gross_negligence` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both further conditions.
- `silent_requires_not_late`: `Silent` is reached only when `late_submission` is false.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/vorbringende_partei.json` (the party submitting the means) and `seats/gegnerische_partei.json` (the opposing party). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (missing delay, missing negligence, and both missing), `Silent` (in time, with and without negligence), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`; the delay and negligence flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Satz 1 are met in the input facts. It does not model how the court forms its free judgment on delay, how gross negligence is established, the procedural steps of the rejection, or Satz 2 (general admission rule).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
