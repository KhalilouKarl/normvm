# ZPO § 47 — Unaufschiebbare Amtshandlungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 47, 173891, 174424, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Ein abgelehnter Richter hat vor Erledigung des Ablehnungsgesuchs nur solche Handlungen vorzunehmen, die keinen Aufschub gestatten.</P><P>(2) Wird ein Richter während der Verhandlung abgelehnt und würde die Entscheidung über die Ablehnung eine Vertagung der Verhandlung erfordern, so kann der Termin unter Mitwirkung des abgelehnten Richters fortgesetzt werden. Wird die Ablehnung für begründet erklärt, so ist der nach Anbringung des Ablehnungsgesuchs liegende Teil der Verhandlung zu wiederholen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 47 Abs. 1 Satz 1** (Beschränkung der Handlungen eines abgelehnten Richters vor Erledigung des Ablehnungsgesuchs). Abs. 1 Satz 1 carries the condition and the restriction of the rule (`Ein abgelehnter Richter hat vor Erledigung des Ablehnungsgesuchs nur solche Handlungen vorzunehmen, die keinen Aufschub gestatten.`). Abs. 2 (Fortsetzung einer Verhandlung bei Ablehnung während der Verhandlung und Wiederholung des Verhandlungsteils nach begründeter Ablehnung) is out of scope.

The statute states no amount, period or count, so no integer element is modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `richter_abgelehnt` (part of trigger) | BOOL | `Ein abgelehnter Richter` | `richterAbgelehnt` |
| `vor_erledigung` (part of trigger) | BOOL | `vor Erledigung des Ablehnungsgesuchs` | `vorErledigung` |
| `keinen_aufschub_gestattet` | BOOL | `solche Handlungen …, die keinen Aufschub gestatten` | `keinenAufschubGestattet` |

Why two trigger elements: `richter_abgelehnt` records the status of the judge (a challenge is directed against him), while `vor_erledigung` records the timing of the act relative to the decision on the challenge. The trigger is their conjunction. Without the timing condition, an act after the decision would be classified under the restriction, which the text does not say.

The consequence of the rule (the restriction to acts that permit no delay) is not an input element. `Holds` means that the act is within the scope the text permits.

## Verdict rule

- **trigger** = `richter_abgelehnt` ∧ `vor_erledigung`. If it is false, the verdict is `Silent`: no judge is acting while a challenge request is pending, so Abs. 1 is not engaged.
- **`Holds`:** the trigger holds and `keinen_aufschub_gestattet` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the act does not permit delay. The act falls outside the restriction in Abs. 1 Satz 1.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS47`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same act before the decision, `Holds` (permits no delay) versus `Negated` (permits delay). Only `keinen_aufschub_gestattet` differs.
- `holds_requires_all_elements`: `Holds` forces all three conditions.
- `silent_requires_not_engaged`: `Silent` is reached only when the judge is not challenged or the challenge request is already decided.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/ablehnender_beteiligter.json` (party who filed the challenge) and `seats/gegenbeteiligter.json` (opposing party). `tests/mirror_cases.json` holds seven distinct vectors: the `Holds` vector, one isolated flip per element from it (trigger flips give `Silent`, the keinen-Aufschub flip gives `Negated`), and three further vectors covering `Silent` with all conditions false.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model when a challenge request is filed or decided, whether a ground for challenge exists, which acts permit no delay in a given case, or the consequences of acts performed in breach of the restriction.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
