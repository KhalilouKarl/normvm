# TierSchG § 4 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tierschg, § 4, 15834, 18490, 97f1c4bf8cf136d3e5646dfa27a911e8d8df0e7dce8729f48e4642db90b93c1c) -->
```xml-slice
<Content><P>(1) Ein Wirbeltier darf nur unter wirksamer Schmerzausschaltung (Betäubung) in einem Zustand der Wahrnehmungs- und Empfindungslosigkeit oder sonst, soweit nach den gegebenen Umständen zumutbar, nur unter Vermeidung von Schmerzen getötet werden. Ist die Tötung eines Wirbeltieres ohne Betäubung im Rahmen weidgerechter Ausübung der Jagd oder auf Grund anderer Rechtsvorschriften zulässig oder erfolgt sie im Rahmen zulässiger Schädlingsbekämpfungsmaßnahmen, so darf die Tötung nur vorgenommen werden, wenn hierbei nicht mehr als unvermeidbare Schmerzen entstehen. Ein Wirbeltier töten darf nur, wer die dazu notwendigen Kenntnisse und Fähigkeiten hat.</P><P>(1a) Personen, die berufs- oder gewerbsmäßig regelmäßig Wirbeltiere zum Zweck des Tötens betäuben oder töten, haben gegenüber der zuständigen Behörde einen Sachkundenachweis zu erbringen. Wird im Rahmen einer Tätigkeit nach Satz 1 Geflügel in Anwesenheit einer Aufsichtsperson zum Zweck des Tötens betäubt oder getötet, so hat außer der Person, die die Tiere betäubt oder tötet, auch die Aufsichtsperson den Sachkundenachweis zu erbringen. Werden im Rahmen einer Tätigkeit nach Satz 1 Fische in Anwesenheit einer Aufsichtsperson zum Zweck des Tötens betäubt oder getötet, so genügt es, wenn diese den Sachkundenachweis erbringt. Die Sätze 1 bis 3 gelten nicht für das Betäuben zum Zweck des Tötens und das Töten von Wirbeltieren, die zur Verwendung in Tierversuchen bestimmt sind oder deren Organe oder Gewebe dazu bestimmt sind, zu wissenschaftlichen Zwecken verwendet zu werden.</P><P>(2) Für das Schlachten eines warmblütigen Tieres gilt § 4a.</P><P>(3) Für das Töten von Wirbeltieren, ausschließlich um ihre Organe oder Gewebe zu wissenschaftlichen Zwecken zu verwenden, gilt § 7a Absatz 2 Nummer 1 entsprechend. Hunde, Katzen und Primaten dürfen zu wissenschaftlichen Zwecken nur getötet werden, soweit sie entweder für einen solchen Zweck oder für eine Verwendung in Tierversuchen gezüchtet worden sind. Abweichend von Satz 2 kann die zuständige Behörde, soweit es mit dem Schutz der Tiere vereinbar ist, das Töten von Tieren, die nicht nach Satz 2 gezüchtet worden sind, genehmigen, soweit <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">nach Satz 2 gezüchtete Tiere mit den Eigenschaften, die für den jeweiligen Zweck erforderlich sind, nicht zur Verfügung stehen oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die jeweiligen wissenschaftlichen Zwecke die Verwendung von Tieren erforderlich machen, die nicht nach Satz 2 gezüchtet worden sind.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled sentence: **§ 4 Abs. 1 Satz 2** (Tötung eines Wirbeltieres ohne Betäubung). Its conditions are the two trigger parts and the pain condition of the same sentence. Sentence 1 (Schmerzausschaltung as the general rule), Satz 3 (Kenntnisse und Fähigkeiten), Abs. 1a (Sachkundenachweis), Abs. 2 (reference to § 4a) and Abs. 3 (scientific purposes) are out of scope. The verdict therefore states only whether the conditions of Satz 2 are met in the input facts.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `killed_without_anaesthesia` (trigger, part 1) | BOOL | `Ist die Tötung eines Wirbeltieres ohne Betäubung` | `killedWithoutAnaesthesia` |
| `lawful_hunt_law_or_pest_control` (trigger, part 2) | BOOL | `im Rahmen weidgerechter Ausübung der Jagd oder auf Grund anderer Rechtsvorschriften zulässig oder erfolgt sie im Rahmen zulässiger Schädlingsbekämpfungsmaßnahmen` | `lawfulHuntLawOrPestControl` |
| `only_unavoidable_pain` | BOOL | `so darf die Tötung nur vorgenommen werden, wenn hierbei nicht mehr als unvermeidbare Schmerzen entstehen` | `onlyUnavoidablePain` |

No element is an integer: the slice states no numeric threshold for this sentence. The consequence (the killing `darf nur vorgenommen werden`) is not an input element. `Holds` means that the conditions of Satz 2 are met. The trigger has two parts because the slice names two separate facts: the absence of anaesthesia and the legal basis of the killing. The legal basis lists three alternatives (`weidgerechter Ausübung der Jagd`, `anderer Rechtsvorschriften`, `zulässiger Schädlingsbekämpfungsmaßnahmen`), which are combined in one Boolean element.

## Verdict rule

- **`Holds`:** both trigger parts hold and `only_unavoidable_pain` holds (`holds` = `all` of the three elements).
- **`Negated`:** both trigger parts hold but `only_unavoidable_pain` does not hold.
- **`Silent`:** at least one trigger part fails. The killing is then not one under Satz 2, and Satz 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.TierschgS4`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same lawful killing without anaesthesia, with unavoidable pain (`Holds`) versus with more than unavoidable pain (`Negated`). Only `only_unavoidable_pain` differs.
- `holds_requires_all_elements`: `Holds` forces all three elements to be true.
- `silent_requires_no_trigger`: `Silent` is reached only when the conjunction of the two trigger parts is false.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/behoerde.json` (Behörde) and `seats/betroffene_person.json` (betroffene Person). `tests/mirror_cases.json` holds eight cases, which is every Boolean vector of the three elements: `Holds` (all true), `Negated` (only the pain condition false), `Silent` (a trigger part false, with each combination of the other values), and one isolated flip per element from the `Holds` vector (trigger flips give `Silent`, the pain flip gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of Satz 2 are met in the input facts. It does not model how pain is measured or assessed, which methods of killing exist, or the consequences of a finding under the Tierschutzrecht.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
