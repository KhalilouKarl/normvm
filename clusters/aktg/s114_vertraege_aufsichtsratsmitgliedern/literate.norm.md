# AktG § 114 — Verträge mit Aufsichtsratsmitgliedern

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 114, 246142, 247046, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Verpflichtet sich ein Aufsichtsratsmitglied außerhalb seiner Tätigkeit im Aufsichtsrat durch einen Dienstvertrag, durch den ein Arbeitsverhältnis nicht begründet wird, oder durch einen Werkvertrag gegenüber der Gesellschaft zu einer Tätigkeit höherer Art, so hängt die Wirksamkeit des Vertrags von der Zustimmung des Aufsichtsrats ab.</P><P>(2) Gewährt die Gesellschaft auf Grund eines solchen Vertrags dem Aufsichtsratsmitglied eine Vergütung, ohne daß der Aufsichtsrat dem Vertrag zugestimmt hat, so hat das Aufsichtsratsmitglied die Vergütung zurückzugewähren, es sei denn, daß der Aufsichtsrat den Vertrag genehmigt. Ein Anspruch des Aufsichtsratsmitglieds gegen die Gesellschaft auf Herausgabe der durch die geleistete Tätigkeit erlangten Bereicherung bleibt unberührt; der Anspruch kann jedoch nicht gegen den Rückgewähranspruch aufgerechnet werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 114 Abs. 2** (Vergütung, die die Gesellschaft auf Grund eines Vertrags nach Abs. 1 ohne Zustimmung des Aufsichtsrats gewährt). Sentence 1 of Abs. 2 carries the conditions of the rule: `Gewährt die Gesellschaft auf Grund eines solchen Vertrags dem Aufsichtsratsmitglied eine Vergütung, ohne daß der Aufsichtsrat dem Vertrag zugestimmt hat`, and the exception `es sei denn, daß der Aufsichtsrat den Vertrag genehmigt`. The contract kind is taken from Abs. 1 (`durch einen Dienstvertrag, durch den ein Arbeitsverhältnis nicht begründet wird, oder durch einen Werkvertrag gegenüber der Gesellschaft zu einer Tätigkeit höherer Art`), which Abs. 2 refers to with `eines solchen Vertrags`.

Out of scope: Abs. 1 (the Zustimmung requirement for the validity of the contract, modelled only as far as Abs. 2 refers to it), the second sentence of Abs. 2 (the claim for the enrichment and the set-off bar `nicht gegen den Rückgewähranspruch aufgerechnet`), and the content of the Rückgewähr itself.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `remuneration_granted` (trigger) | BOOL | `Gewährt die Gesellschaft auf Grund eines solchen Vertrags dem Aufsichtsratsmitglied eine Vergütung` | `remunerationGranted` |
| `contract_abs1_type` | BOOL | `Verpflichtet sich ein Aufsichtsratsmitglied außerhalb seiner Tätigkeit im Aufsichtsrat durch einen Dienstvertrag, durch den ein Arbeitsverhältnis nicht begründet wird, oder durch einen Werkvertrag gegenüber der Gesellschaft zu einer Tätigkeit höherer Art` (Abs. 1, referred to by `eines solchen Vertrags`) | `contractAbs1Type` |
| `aufsichtsrat_zustimmung` | BOOL | `ohne daß der Aufsichtsrat dem Vertrag zugestimmt hat` (negated in `holds`) | `aufsichtsratZustimmung` |
| `aufsichtsrat_genehmigung` | BOOL | `es sei denn, daß der Aufsichtsrat den Vertrag genehmigt` (exception, negated in `holds`) | `aufsichtsratGenehmigung` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`hat ... die Vergütung zurückzugewähren`) is not an input element. `Holds` means that the conditions of Abs. 2 are met, so the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds, `contract_abs1_type` holds, and neither `aufsichtsrat_zustimmung` nor `aufsichtsrat_genehmigung` holds (`holds` = `all` of the two positive elements and `not` of the two negated elements).
- **`Negated`:** the trigger holds but the contract is not of the Abs. 1 kind, or the Aufsichtsrat has consented or approves the contract.
- **`Silent`:** the trigger fails. No remuneration is granted under such a contract, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS114`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same contract without Zustimmung, `Holds`, versus the same contract with the Genehmigung present, `Negated`. Only `aufsichtsrat_genehmigung` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the contract kind, and the absence of Zustimmung and Genehmigung.
- `silent_requires_no_remuneration`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/gesellschaft.json` (Gesellschaft) and `seats/aufsichtsratsmitglied.json` (Aufsichtsratsmitglied). Both seats cover both alternatives of the contract kind in Abs. 1 (Dienstvertrag without Arbeitsverhältnis, Werkvertrag). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no remuneration, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; the contract-kind flip, the Zustimmung flip and the Genehmigung flip give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, whether an Abs. 1 contract is validly concluded, the amount or the enrichment claim of the Aufsichtsratsmitglied, or the set-off rule of the second sentence.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
