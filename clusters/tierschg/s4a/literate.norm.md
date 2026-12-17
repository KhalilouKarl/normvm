# TierSchG § 4a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tierschg, § 4a, 18695, 19750, 97f1c4bf8cf136d3e5646dfa27a911e8d8df0e7dce8729f48e4642db90b93c1c) -->
```xml-slice
<Content><P>(1) Ein warmblütiges Tier darf nur geschlachtet werden, wenn es vor Beginn des Blutentzugs zum Zweck des Schlachtens betäubt worden ist.</P><P>(2) Abweichend von Absatz 1 bedarf es keiner Betäubung, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">sie bei Notschlachtungen nach den gegebenen Umständen nicht möglich ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die zuständige Behörde eine Ausnahmegenehmigung für ein Schlachten ohne Betäubung (Schächten) erteilt hat; sie darf die Ausnahmegenehmigung nur insoweit erteilen, als es erforderlich ist, den Bedürfnissen von Angehörigen bestimmter Religionsgemeinschaften im Geltungsbereich dieses Gesetzes zu entsprechen, denen zwingende Vorschriften ihrer Religionsgemeinschaft das Schächten vorschreiben oder den Genuss von Fleisch nicht geschächteter Tiere untersagen oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">dies als Ausnahme durch Rechtsverordnung nach § 4b Nr. 3 bestimmt ist.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 4a Abs. 2** (Ausnahmen vom Betäubungsgebot). Abs. 2 opens with `Abweichend von Absatz 1 bedarf es keiner Betäubung, wenn` and lists three alternatives (Nr. 1 to 3). Abs. 1 (`Ein warmblütiges Tier darf nur geschlachtet werden, wenn es vor Beginn des Blutentzugs zum Zweck des Schlachtens betäubt worden ist.`) is the rule from which the exception deviates; it enters only through the trigger element.

Out of scope: Abs. 1 as a standalone rule; the limitation in Nr. 2 that the permit may be granted only insofar as needed for religious communities (`sie darf die Ausnahmegenehmigung nur insoweit erteilen, ...`), which is modelled only as the fact that a permit was granted; the content of § 4b Nr. 3, which appears only as a cross-reference; and the notion of Notschlachtung, which is taken as a Boolean fact.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `slaughter_without_stunning` (trigger) | BOOL | `Abweichend von Absatz 1 bedarf es keiner Betäubung` (the situation Abs. 1 would otherwise regulate) | trigger |
| `emergency_stunning_impossible` | BOOL | `bei Notschlachtungen nach den gegebenen Umständen nicht möglich ist` (Nr. 1) | alternative |
| `authority_permit_granted` | BOOL | `die zuständige Behörde eine Ausnahmegenehmigung für ein Schlachten ohne Betäubung (Schächten) erteilt hat` (Nr. 2) | alternative |
| `regulation_exception` | BOOL | `dies als Ausnahme durch Rechtsverordnung nach § 4b Nr. 3 bestimmt ist` (Nr. 3) | alternative |

No element is an integer: the slice states no number, period or amount for this subsection.

The consequence (`bedarf es keiner Betäubung`) is not an input element. `Holds` means that the exemption from stunning applies. The three alternatives of Nr. 1 to 3 are combined with `any`.

## Verdict rule

- **`Silent`:** `slaughter_without_stunning` is false. Abs. 2 is not engaged (the animal is stunned as Abs. 1 requires, or no slaughter without stunning is at issue).
- **`Holds`:** `slaughter_without_stunning` is true and at least one of the three alternatives holds.
- **`Negated`:** `slaughter_without_stunning` is true and none of the three alternatives holds.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.TierschgS4a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `Holds` with only Nr. 1 present, versus `Negated` with Nr. 1 absent and nothing else changed. Only `emergency_stunning_impossible` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger is false.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/behoerde.json` (the competent authority) and `seats/schlachtbetrieb.json` (the slaughter operator). Each seat carries one question for the trigger and one for each of Nr. 1 to 3.

`tests/mirror_cases.json` holds eight cases with distinct input vectors. Cases C1 to C3 are `Holds`, each with one alternative only. C4 is `Holds` with all alternatives. C5 is `Negated` with no alternative. C6 is `Silent` by flipping the trigger in C1. C7 and C8 are `Silent`.

The isolated flip of each alternative from its single-alternative `Holds` vector (C1, C2 and C3) yields the same input vector (trigger true, all alternatives false). Under the rule against duplicate input vectors it is recorded once, as C5. The flip of the trigger is C6.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not establish the facts (for example whether stunning was in fact impossible in an emergency), does not check the limits on permits or regulations, and does not model the consequences of a slaughter without stunning.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
