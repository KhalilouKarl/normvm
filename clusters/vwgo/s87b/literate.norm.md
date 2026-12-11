# VwGO § 87b — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 87b, 129963, 132283, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Der Vorsitzende oder der Berichterstatter kann dem Kläger eine Frist setzen zur Angabe der Tatsachen, durch deren Berücksichtigung oder Nichtberücksichtigung im Verwaltungsverfahren er sich beschwert fühlt. Die Fristsetzung nach Satz 1 kann mit der Fristsetzung nach § 82 Abs. 2 Satz 2 verbunden werden.</P><P>(2) Der Vorsitzende oder der Berichterstatter kann einem Beteiligten unter Fristsetzung aufgeben, zu bestimmten Vorgängen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Tatsachen anzugeben oder Beweismittel zu bezeichnen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Urkunden oder andere bewegliche Sachen vorzulegen sowie elektronische Dokumente zu übermitteln, soweit der Beteiligte dazu verpflichtet ist.</LA></DD></DL></P><P>(3) Das Gericht kann Erklärungen und Beweismittel, die erst nach Ablauf einer nach den Absätzen 1 und 2 gesetzten Frist vorgebracht werden, zurückweisen und ohne weitere Ermittlungen entscheiden, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">ihre Zulassung nach der freien Überzeugung des Gerichts die Erledigung des Rechtsstreits verzögern würde und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Beteiligte die Verspätung nicht genügend entschuldigt und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">der Beteiligte über die Folgen einer Fristversäumung belehrt worden ist.</LA></DD></DL>Der Entschuldigungsgrund ist auf Verlangen des Gerichts glaubhaft zu machen. Satz 1 gilt nicht, wenn es mit geringem Aufwand möglich ist, den Sachverhalt auch ohne Mitwirkung des Beteiligten zu ermitteln.</P><P>(4) Abweichend von Absatz 3 hat das Gericht in Verfahren nach § 48 Absatz 1 Satz 1 Nummer 3 bis 15 und § 50 Absatz 1 Nummer 6 Erklärungen und Beweismittel, die erst nach Ablauf einer nach den Absätzen 1 und 2 gesetzten Frist vorgebracht werden, zurückzuweisen und ohne weitere Ermittlungen zu entscheiden, wenn der Beteiligte <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Verspätung nicht genügend entschuldigt und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">über die Folgen einer Fristversäumung belehrt worden ist.</LA></DD></DL>Absatz 3 Satz 2 und 3 gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 87b Abs. 3** (Zurückweisung von Erklärungen und Beweismitteln, die nach Ablauf einer nach den Absätzen 1 und 2 gesetzten Frist vorgebracht werden). Sentence 1 carries the conditions (`Das Gericht kann ... zurückweisen und ohne weitere Ermittlungen entscheiden, wenn`, followed by Nummern 1 to 3). Sentence 3 (`Satz 1 gilt nicht, wenn es mit geringem Aufwand möglich ist, den Sachverhalt auch ohne Mitwirkung des Beteiligten zu ermitteln.`) is modelled as the exception `facts_establishable_without_cooperation`.

Out of scope: Abs. 1 and Abs. 2 (setting of deadlines, only referenced as the source of the trigger), Abs. 3 Satz 2 (the excuse must be made credible on request, a procedural rule and not a condition), Abs. 4 (the separate rule for the proceedings listed in § 48 Abs. 1 Satz 1 Nr. 3 bis 15 and § 50 Abs. 1 Nr. 6, which is not modelled here), and the referenced § 82 Abs. 2 Satz 2.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `late_submission_after_deadline` (trigger) | BOOL | `Erklärungen und Beweismittel, die erst nach Ablauf einer nach den Absätzen 1 und 2 gesetzten Frist vorgebracht werden` | `lateSubmissionAfterDeadline` |
| `admission_delays_proceedings` | BOOL | `ihre Zulassung nach der freien Überzeugung des Gerichts die Erledigung des Rechtsstreits verzögern würde` (Nr. 1) | `admissionDelaysProceedings` |
| `delay_not_sufficiently_excused` | BOOL | `der Beteiligte die Verspätung nicht genügend entschuldigt` (Nr. 2) | `delayNotSufficientlyExcused` |
| `warned_about_consequences` | BOOL | `der Beteiligte über die Folgen einer Fristversäumung belehrt worden ist` (Nr. 3) | `warnedAboutConsequences` |
| `facts_establishable_without_cooperation` | BOOL | `Satz 1 gilt nicht, wenn es mit geringem Aufwand möglich ist, den Sachverhalt auch ohne Mitwirkung des Beteiligten zu ermitteln` (exception) | `factsEstablishableWithoutCooperation` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`zurückweisen` and `ohne weitere Ermittlungen entscheiden`) is not an input element. `Holds` means that the conditions for the court's power under Abs. 3 are met; it does not state that the court must reject the submission.

## Verdict rule

- **`Holds`:** the trigger holds, `admission_delays_proceedings`, `delay_not_sufficiently_excused` and `warned_about_consequences` hold, and `facts_establishable_without_cooperation` does not hold (`holds` = `all` of the three positive conditions and the trigger, plus `not` of the exception).
- **`Negated`:** the trigger holds but at least one condition fails or the Satz 3 exception applies. Example: `Negated` with the exception present (`factsExcluded`).
- **`Silent`:** the trigger fails. No late submission after a deadline set under Abs. 1 or 2 is present, so Abs. 3 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS87b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same late submission with all conditions met, `Holds`, versus the same submission with the Satz 3 exception present, `Negated`. Only `facts_establishable_without_cooperation` differs.
- `holds_requires_all_elements`: `Holds` forces every condition and the absence of the exception.
- `silent_requires_late_submission`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). The seat questions cover both statutory alternatives of the trigger (the deadline set under Abs. 1 and the deadline set under Abs. 2). `tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (multiple failures), `Silent` (no late submission, all false), `Silent` (trigger absent with all other conditions true), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 are met in the input facts. It does not model how the court assesses the free conviction on delay, the content of the deadline set under Abs. 1 or Abs. 2, the credibility requirement of Abs. 3 Satz 2, the separate rule of Abs. 4, or the procedural consequences of a rejection.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
