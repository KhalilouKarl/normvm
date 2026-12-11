# AGG § 10 — Zulässige unterschiedliche Behandlung wegen des Alters

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(agg, § 10, 14313, 17199, 28f399667634fbf6e99cf0640fc286ef3c3e5d32ab1b57b45c657c7b35e322b1) -->
```xml-slice
<Content><P>Ungeachtet des § 8 ist eine unterschiedliche Behandlung wegen des Alters auch zulässig, wenn sie objektiv und angemessen und durch ein legitimes Ziel gerechtfertigt ist. Die Mittel zur Erreichung dieses Ziels müssen angemessen und erforderlich sein. Derartige unterschiedliche Behandlungen können insbesondere Folgendes einschließen: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Festlegung besonderer Bedingungen für den Zugang zur Beschäftigung und zur beruflichen Bildung sowie besonderer Beschäftigungs- und Arbeitsbedingungen, einschließlich der Bedingungen für Entlohnung und Beendigung des Beschäftigungsverhältnisses, um die berufliche Eingliederung von Jugendlichen, älteren Beschäftigten und Personen mit Fürsorgepflichten zu fördern oder ihren Schutz sicherzustellen,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Festlegung von Mindestanforderungen an das Alter, die Berufserfahrung oder das Dienstalter für den Zugang zur Beschäftigung oder für bestimmte mit der Beschäftigung verbundene Vorteile,</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">die Festsetzung eines Höchstalters für die Einstellung auf Grund der spezifischen Ausbildungsanforderungen eines bestimmten Arbeitsplatzes oder auf Grund der Notwendigkeit einer angemessenen Beschäftigungszeit vor dem Eintritt in den Ruhestand,</LA></DD> <DT>4.</DT><DD Font="normal"><LA Size="normal">die Festsetzung von Altersgrenzen bei den betrieblichen Systemen der sozialen Sicherheit als Voraussetzung für die Mitgliedschaft oder den Bezug von Altersrente oder von Leistungen bei Invalidität einschließlich der Festsetzung unterschiedlicher Altersgrenzen im Rahmen dieser Systeme für bestimmte Beschäftigte oder Gruppen von Beschäftigten und die Verwendung von Alterskriterien im Rahmen dieser Systeme für versicherungsmathematische Berechnungen,</LA></DD> <DT>5.</DT><DD Font="normal"><LA Size="normal">eine Vereinbarung, die die Beendigung des Beschäftigungsverhältnisses ohne Kündigung zu einem Zeitpunkt vorsieht, zu dem der oder die Beschäftigte eine Rente wegen Alters beantragen kann; § 41 des Sechsten Buches Sozialgesetzbuch bleibt unberührt,</LA></DD> <DT>6.</DT><DD Font="normal"><LA Size="normal">Differenzierungen von Leistungen in Sozialplänen im Sinne des Betriebsverfassungsgesetzes, wenn die Parteien eine nach Alter oder Betriebszugehörigkeit gestaffelte Abfindungsregelung geschaffen haben, in der die wesentlich vom Alter abhängenden Chancen auf dem Arbeitsmarkt durch eine verhältnismäßig starke Betonung des Lebensalters erkennbar berücksichtigt worden sind, oder Beschäftigte von den Leistungen des Sozialplans ausgeschlossen haben, die wirtschaftlich abgesichert sind, weil sie, gegebenenfalls nach Bezug von Arbeitslosengeld, rentenberechtigt sind.</LA></DD> </DL></P></Content>
```

## Tatbestand → elements

The modelled rule is the general justification clause of AGG § 10 Satz 1 and 2 (the sentence beginning "Ungeachtet des § 8 ist eine unterschiedliche Behandlung wegen des Alters auch zulässig, wenn ..."). Subsection modelled: the single operative paragraph of § 10 in the pinned slice. The illustrative examples in Nr. 1 to 6 (introduced by "insbesondere") are out of scope and are not modelled.

| Element id | Kind | Statutory words (from the slice) |
|---|---|---|
| `age_differential` (trigger) | BOOL | "eine unterschiedliche Behandlung wegen des Alters" |
| `objective_and_appropriate` | BOOL | "wenn sie objektiv und angemessen" |
| `legitimate_aim` | BOOL | "durch ein legitimes Ziel gerechtfertigt ist" |
| `means_appropriate_necessary` | BOOL | "Die Mittel zur Erreichung dieses Ziels müssen angemessen und erforderlich sein" |

No integer element is used: the slice states no number, amount, period or rate that could serve as a threshold. The reference to § 8 ("Ungeachtet des § 8") is a cross-reference that sets aside the prohibition in § 8; it is not modelled as an element.

## Three-valued verdict

- **`Silent`:** `age_differential` is false. The unequal treatment on grounds of age is absent and § 10 is not engaged.
- **`Holds`:** `age_differential` is true and `objective_and_appropriate`, `legitimate_aim` and `means_appropriate_necessary` are all true. The statutory combination of conditions is met.
- **`Negated`:** `age_differential` is true and at least one of the three justification conditions is false.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AggS10`, imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness`: non-empty witnesses, decided by kernel evaluation.
- `boundary_witness`: 3 of 4 conditions (means not necessary, `Negated`) versus 4 of 4 conditions (`Holds`), with the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_difference` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and mirror cases

Two seats: `seats/arbeitgeber.json` (treating party) and `seats/benachteiligte_person.json` (affected person). Both map the four core fields; each statutory alternative of E2 ("objektiv und angemessen") and E4 ("angemessen und erforderlich") is covered by the seat question. `tests/mirror_cases.json` holds seven fixtures: the base Holds vector, an isolated flip of each element (trigger flip gives `Silent`, the other three give `Negated`), an all-false `Silent` vector and a multiple-failure `Negated` vector.

## Scope limits

- Only the general justification clause of § 10 is modelled. The examples Nr. 1 to 6 are not modelled.
- Whether a given differentiation is "objektiv", "angemessen", "erforderlich" or serves a "legitimes Ziel" is a factual and evaluative question. This cluster takes the four conditions as Boolean inputs and does not decide them.
- The relation of § 10 to § 8 and to the other exceptions of Abschnitt 2 AGG is not modelled.
- Burden of proof and procedural questions are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
