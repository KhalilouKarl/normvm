# AktG § 142 — Bestellung der Sonderprüfer

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 142, 342587, 346967, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Zur Prüfung von Vorgängen bei der Gründung oder der Geschäftsführung, namentlich auch bei Maßnahmen der Kapitalbeschaffung und Kapitalherabsetzung, kann die Hauptversammlung mit einfacher Stimmenmehrheit Prüfer (Sonderprüfer) bestellen. Bei der Beschlußfassung kann ein Mitglied des Vorstands oder des Aufsichtsrats weder für sich noch für einen anderen mitstimmen, wenn die Prüfung sich auf Vorgänge erstrecken soll, die mit der Entlastung eines Mitglieds des Vorstands oder des Aufsichtsrats oder der Einleitung eines Rechtsstreits zwischen der Gesellschaft und einem Mitglied des Vorstands oder des Aufsichtsrats zusammenhängen. Für ein Mitglied des Vorstands oder des Aufsichtsrats, das nach Satz 2 nicht mitstimmen kann, kann das Stimmrecht auch nicht durch einen anderen ausgeübt werden.</P><P>(2) Lehnt die Hauptversammlung einen Antrag auf Bestellung von Sonderprüfern zur Prüfung eines Vorgangs bei der Gründung oder eines nicht über fünf Jahre zurückliegenden Vorgangs bei der Geschäftsführung ab, so hat das Gericht auf Antrag von Aktionären, deren Anteile bei Antragstellung zusammen den hundertsten Teil des Grundkapitals oder einen anteiligen Betrag von 100 000 Euro erreichen, Sonderprüfer zu bestellen, wenn Tatsachen vorliegen, die den Verdacht rechtfertigen, dass bei dem Vorgang Unredlichkeiten oder grobe Verletzungen des Gesetzes oder der Satzung vorgekommen sind; dies gilt auch für nicht über zehn Jahre zurückliegende Vorgänge, sofern die Gesellschaft zur Zeit des Vorgangs börsennotiert war. Die Antragsteller haben nachzuweisen, dass sie seit mindestens drei Monaten vor dem Tag der Hauptversammlung Inhaber der Aktien sind und dass sie die Aktien bis zur Entscheidung über den Antrag halten. Für eine Vereinbarung zur Vermeidung einer solchen Sonderprüfung gilt § 149 entsprechend.</P><P>(3) Die Absätze 1 und 2 gelten nicht für Vorgänge, die Gegenstand einer Sonderprüfung nach § 258 sein können.</P><P>(4) Hat die Hauptversammlung Sonderprüfer bestellt, so hat das Gericht auf Antrag von Aktionären, deren Anteile bei Antragstellung zusammen den hundertsten Teil des Grundkapitals oder einen anteiligen Betrag von 100 000 Euro erreichen, einen anderen Sonderprüfer zu bestellen, wenn dies aus einem in der Person des bestellten Sonderprüfers liegenden Grund geboten erscheint, insbesondere, wenn der bestellte Sonderprüfer nicht die für den Gegenstand der Sonderprüfung erforderlichen Kenntnisse hat, seine Befangenheit zu besorgen ist oder Bedenken wegen seiner Zuverlässigkeit bestehen. Der Antrag ist binnen zwei Wochen seit dem Tag der Hauptversammlung zu stellen.</P><P>(5) Das Gericht hat außer den Beteiligten auch den Aufsichtsrat und im Fall des Absatzes 4 den von der Hauptversammlung bestellten Sonderprüfer zu hören. Gegen die Entscheidung ist die Beschwerde zulässig. Über den Antrag gemäß den Absätzen 2 und 4 entscheidet das Landgericht, in dessen Bezirk die Gesellschaft ihren Sitz hat.</P><P>(6) Die vom Gericht bestellten Sonderprüfer haben Anspruch auf Ersatz angemessener barer Auslagen und auf Vergütung für ihre Tätigkeit. Die Auslagen und die Vergütung setzt das Gericht fest. Gegen die Entscheidung ist die Beschwerde zulässig; die Rechtsbeschwerde ist ausgeschlossen. Aus der rechtskräftigen Entscheidung findet die Zwangsvollstreckung nach der Zivilprozeßordnung statt.</P><P>(7) Ist für die Gesellschaft als Emittentin von zugelassenen Wertpapieren im Sinne des § 2 Absatz 1 des Wertpapierhandelsgesetzes mit Ausnahme von Anteilen und Aktien an offenen Investmentvermögen im Sinne des § 1 Absatz 4 des Kapitalanlagegesetzbuchs die Bundesrepublik Deutschland der Herkunftsstaat (§ 2 Absatz 13 des Wertpapierhandelsgesetzes), so hat im Falle des Absatzes 1 Satz 1 der Vorstand und im Falle des Absatzes 2 Satz 1 das Gericht der Bundesanstalt für Finanzdienstleistungsaufsicht die Bestellung des Sonderprüfers und dessen Prüfungsbericht mitzuteilen; darüber hinaus hat das Gericht den Eingang eines Antrags auf Bestellung eines Sonderprüfers mitzuteilen.</P><P>(8) Auf das gerichtliche Verfahren nach den Absätzen 2 bis 6 sind die Vorschriften des Gesetzes über das Verfahren in Familiensachen und in den Angelegenheiten der freiwilligen Gerichtsbarkeit anzuwenden, soweit in diesem Gesetz nichts anderes bestimmt ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 142 Abs. 2** (gerichtliche Bestellung von Sonderprüfern nach Ablehnung durch die Hauptversammlung). Sentence 1 carries the conditions: the general meeting rejects an application (`Lehnt die Hauptversammlung einen Antrag auf Bestellung von Sonderprüfern ... ab`), the applicants' shares reach the threshold (`deren Anteile bei Antragstellung zusammen den hundertsten Teil des Grundkapitals oder einen anteiligen Betrag von 100 000 Euro erreichen`), facts justify the suspicion (`wenn Tatsachen vorliegen, die den Verdacht rechtfertigen`) and the period condition (`eines nicht über fünf Jahre zurückliegenden Vorgangs bei der Geschäftsführung`, extended to ten years for a company listed at the time). Sentence 2 carries the holding-period proof.

Out of scope: Abs. 1 (appointment by the general meeting), Abs. 3 (exclusion where § 258 applies), Abs. 4 (replacement of an appointed special auditor), Abs. 5 (hearing and jurisdiction), Abs. 6 (costs and remuneration), Abs. 7 (notification to BaFin), Abs. 8 (applicable procedure). The consequence (`hat das Gericht ... Sonderprüfer zu bestellen`) is not an input element; `Holds` means that its conditions are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `hv_rejected_application` (trigger) | BOOL | `Lehnt die Hauptversammlung einen Antrag auf Bestellung von Sonderprüfern ... ab` | `hvRejectedApplication` |
| `threshold_met` | BOOL | `Aktionären, deren Anteile bei Antragstellung zusammen den hundertsten Teil des Grundkapitals oder einen anteiligen Betrag von 100 000 Euro erreichen` | `thresholdMet` |
| `suspicion_facts` | BOOL | `wenn Tatsachen vorliegen, die den Verdacht rechtfertigen, dass bei dem Vorgang Unredlichkeiten oder grobe Verletzungen des Gesetzes oder der Satzung vorgekommen sind` | `suspicionFacts` |
| `period_in_scope` | BOOL | `eines Vorgangs bei der Gründung oder eines nicht über fünf Jahre zurückliegenden Vorgangs bei der Geschäftsführung`; `nicht über zehn Jahre zurückliegende Vorgänge, sofern die Gesellschaft zur Zeit des Vorgangs börsennotiert war` | `periodInScope` |
| `holding_period_proven` | BOOL | `Die Antragsteller haben nachzuweisen, dass sie seit mindestens drei Monaten vor dem Tag der Hauptversammlung Inhaber der Aktien sind und dass sie die Aktien bis zur Entscheidung über den Antrag halten.` (Satz 2) | `holdingPeriodProven` |

No element is an integer. The slice states amounts, periods and counts, but the rule compares them only against fixed thresholds and time windows; each comparison is recorded as a Boolean fact, so that no threshold is invented in the model. The 100 000 Euro amount and the one-hundredth share are kept inside `threshold_met` as one alternative condition. The three-month and five- and ten-year periods are kept inside the Boolean elements.

## Verdict rule

- **`Holds`:** the trigger holds, and `threshold_met`, `suspicion_facts`, `period_in_scope` and `holding_period_proven` all hold (`holds` = `all` of the four positive elements).
- **`Negated`:** the trigger holds but at least one of the four conditions fails. Example: `Negated` with the suspicion facts absent (`factsNoSuspicion`).
- **`Silent`:** the trigger fails. The general meeting did not reject the application, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS142`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application with all conditions met, `Holds`, versus the same application without suspicion facts, `Negated`. Only `suspicion_facts` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_rejection`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/antragsteller_aktionaer.json` (Antragsteller, Aktionäre) and `seats/gesellschaft.json` (Gesellschaft). Each seat question covers both alternatives of `threshold_met` and both periods of `period_in_scope`. `tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (multiple failures), `Silent` (no rejection, all false), a `Silent` trigger flip with the other conditions present, and one isolated flip per condition from the `Holds` vector (threshold, suspicion, period and holding period each give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, whether the § 258 exclusion of Abs. 3 applies, the court's discretion or the effect of a decision under Abs. 2 or Abs. 4 to 8.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
