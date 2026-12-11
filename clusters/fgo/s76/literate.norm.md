# FGO § 76 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(fgo, § 76, 90119, 91453, 0ca08cc0abd790da04ce3d8f7707950c8e837234a28a50669a02118729abcafe) -->
```xml-slice
<Content><P>(1) Das Gericht erforscht den Sachverhalt von Amts wegen. Die Beteiligten sind dabei heranzuziehen. Sie haben ihre Erklärungen über tatsächliche Umstände vollständig und der Wahrheit gemäß abzugeben und sich auf Anforderung des Gerichts zu den von den anderen Beteiligten vorgebrachten Tatsachen zu erklären. § 90 Abs. 2, § 93 Abs. 3 Satz 2, § 97, §§ 99, 100 der Abgabenordnung gelten sinngemäß. Das Gericht ist an das Vorbringen und an die Beweisanträge der Beteiligten nicht gebunden.</P><P>(2) Der Vorsitzende hat darauf hinzuwirken, dass Formfehler beseitigt, sachdienliche Anträge gestellt, unklare Anträge erläutert, ungenügende tatsächliche Angaben ergänzt, ferner alle für die Feststellung und Beurteilung des Sachverhalts wesentlichen Erklärungen abgegeben werden.</P><P>(3) Erklärungen und Beweismittel, die erst nach Ablauf der von der Finanzbehörde nach § 364b Abs. 1 der Abgabenordnung gesetzten Frist im Einspruchsverfahren oder im finanzgerichtlichen Verfahren vorgebracht werden, kann das Gericht zurückweisen und ohne weitere Ermittlungen entscheiden. § 79b Abs. 3 gilt entsprechend.</P><P>(4) Die Verpflichtung der Finanzbehörde zur Ermittlung des Sachverhalts (§§ 88, 89 Abs. 1 der Abgabenordnung) wird durch das finanzgerichtliche Verfahren nicht berührt.</P></Content>
```

## Modelled subsection

§ 76 Abs. 3 Satz 1 (power to reject late statements and evidence). Out of scope and not modelled: Abs. 1 (Amtsermittlung and duties of the parties), Abs. 2 (Vorsitzender), Abs. 3 Satz 2 (reference to § 79b Abs. 3), Abs. 4 (Verpflichtung der Finanzbehörde).

## Tatbestand → elements

| Element id | Statutory words (slice, Abs. 3 Satz 1) | Lean field |
|---|---|---|
| `late_submission` (trigger) | "Erklärungen und Beweismittel, die erst nach Ablauf der" | `lateSubmission` |
| `deadline_364b_set` | "von der Finanzbehörde nach § 364b Abs. 1 der Abgabenordnung gesetzten Frist" | `deadlineSet` |
| `proceeding_einspruch_or_fg` | "im Einspruchsverfahren oder im finanzgerichtlichen Verfahren" | `proceedingEinspruchOrFg` |

The consequence "kann das Gericht zurückweisen und ohne weitere Ermittlungen entscheiden" is not an element. `Holds` records that the statutory consequence is available.

## Verdict rule

- `Silent`: `late_submission` is false. Abs. 3 Satz 1 is not engaged.
- `Holds`: `late_submission`, `deadline_364b_set` and `proceeding_einspruch_or_fg` are all true.
- `Negated`: `late_submission` is true and at least one of the other two elements is false.

The statutory "kann" (may) is not modelled as a discretionary decision. `Holds` does not state that the court exercises the power.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`): `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation); `boundary_witness` (same submission, deadline element flipped from true to false: `Holds` versus `Negated`); `holds_requires_all_elements` and `silent_requires_late_submission` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds eight vectors covering the full truth table of the three elements, including one isolated flip per element from the Holds vector.

## Opposing seats

`seats/klaeger.json` (Kläger) and `seats/finanzbehoerde.json` (Beklagte Finanzbehörde). Both map the three core fields. The objection-procedure and tax-court alternative of `proceeding_einspruch_or_fg` is asked in both seats.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
