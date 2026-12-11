# PBefG § 15 — Erteilung und Versagung der Genehmigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(pbefg, § 15, 67319, 69442, 636db1c2f81182fcb2b08ef55e5891b6c761dd021b7f1bd2f06d3841fef75a71) -->
```xml-slice
<Content><P>(1) Die Entscheidung über den Antrag erfolgt schriftlich oder in elektronischer Form mit einer dauerhaft überprüfbaren Signatur nach § 37 Absatz 4 des Verwaltungsverfahrensgesetzes; sie ist den Antragstellern und, soweit diese Einwendungen erhoben haben, auch den in § 14 Abs. 1 Nr. 1 und 2 genannten Personen und Stellen zuzustellen. Über den Antrag ist innerhalb von 3 Monaten nach Eingang bei der Genehmigungsbehörde zu entscheiden. Kann die Prüfung des Antrags in dieser Zeit nicht abgeschlossen werden, ist die Frist vor ihrem Ablauf in einem den Antragstellern mitzuteilenden Zwischenbescheid um den Zeitraum zu verlängern, der notwendig ist, um die Prüfung abschließen zu können. Die Verlängerung der in Satz 2 bezeichneten Frist darf höchstens 3 Monate betragen. Die Genehmigung gilt als erteilt, wenn sie nicht innerhalb der Frist versagt wird. Die Frist für eine Entscheidung über einen Antrag auf Erteilung einer Genehmigung für einen Verkehr mit Straßenbahnen, Obussen oder Kraftfahrzeugen im Linienverkehr beginnt frühestens mit dem ersten Kalendertag nach dem Ablauf der Antragsfrist in § 12 Absatz 5 oder 6.</P><P>(2) Ist die Entscheidung über den Antrag unanfechtbar geworden, wird dem Antragsteller eine Genehmigungsurkunde erteilt. Einer juristischen Person darf die Genehmigungsurkunde erst ausgehändigt werden, wenn die Eintragung in das Register nachgewiesen ist.</P><P>(3) Die Genehmigung kann unter Bedingungen und Auflagen erteilt werden, sofern sich diese Nebenbestimmungen im Rahmen des Gesetzes und der auf Grund dieses Gesetzes erlassenen Rechtsverordnungen halten. Wurden dem Genehmigungsantrag weitere Bestandteile im Sinne des § 12 Absatz 1a hinzugefügt, so ist deren Einhaltung durch eine Auflage zur Genehmigung abzusichern, in deren Kontrolle die zuständige Behörde auf ihren Wunsch eingebunden werden kann.</P><P>(4) Die Genehmigung darf nicht vorläufig oder mit einem Vorbehalt des Widerrufs erteilt werden.</P><P>(5) Die Genehmigungsbehörde hat die zuständige Berufsgenossenschaft von der Erteilung der Genehmigung zu unterrichten.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 15 Abs. 1 Satz 2 bis 5** (Entscheidungsfrist von 3 Monaten nach Eingang bei der Genehmigungsbehörde und die Regel, dass die Genehmigung als erteilt gilt, wenn sie nicht innerhalb der Frist versagt wird). Out of scope: Abs. 1 Satz 1 (Form und Zustellung der Entscheidung), Abs. 1 Satz 6 (späterer Fristbeginn für Linienverkehr; the model covers the general Frist starting at Eingang only), Abs. 2 (Genehmigungsurkunde), Abs. 3 (Nebenbestimmungen), Abs. 4 (keine vorläufige Genehmigung) and Abs. 5 (Unterrichtung der Berufsgenossenschaft). The legal consequence of Satz 5 („gilt als erteilt“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `antrag_eingegangen` | „Über den Antrag ist innerhalb von 3 Monaten nach Eingang bei der Genehmigungsbehörde zu entscheiden“ (Eingang als Fristbeginn) | BOOL | `trigger` |
| `entscheidungsfrist_abgelaufen` | „innerhalb von 3 Monaten nach Eingang“; „Kann die Prüfung des Antrags in dieser Zeit nicht abgeschlossen werden, ist die Frist vor ihrem Ablauf in einem […] Zwischenbescheid um den Zeitraum zu verlängern“; „Die Verlängerung der in Satz 2 bezeichneten Frist darf höchstens 3 Monate betragen“ | BOOL | condition in `holds` |
| `nicht_innerhalb_frist_versagt` | „Die Genehmigung gilt als erteilt, wenn sie nicht innerhalb der Frist versagt wird“ (Versagung als Bedingung) | BOOL | condition in `holds` |

The slice gives the period in months (3 Monate, höchstens 3 Monate). Following the protocol for periods in months, the period is a Boolean element (`entscheidungsfrist_abgelaufen`) and not an integer. No integer element is used.

The Zwischenbescheid extension of Satz 3 and 4 is folded into the single element `entscheidungsfrist_abgelaufen`, which is read as "the Frist, possibly extended, has expired". The extension is not modelled as a separate element. This is a modelling choice and the seats name both alternatives (3 Monate, Verlängerung durch Zwischenbescheid).

## Verdict rule

- **`Silent`:** `antrag_eingegangen` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `entscheidungsfrist_abgelaufen` is true, and `nicht_innerhalb_frist_versagt` is true.
- **`Negated`:** the trigger is true, but the period has not expired or the permit was refused within the period.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six distinct input vectors: one Holds, three Negated (one isolated flip each for the period and the refusal element, plus one vector with both false) and two Silent (one isolated trigger flip and the all-false vector).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `entscheidungsfrist_abgelaufen` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/antragsteller.json` (Antragsteller) and `seats/genehmigungsbehoerde.json` (Genehmigungsbehörde) map the same three core fields. The trigger question on each seat names the Eingang bei der Genehmigungsbehörde. The period question names both the 3-Monats-Frist and the Verlängerung durch Zwischenbescheid (höchstens 3 Monate). The refusal question names the Versagung innerhalb der Frist.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
