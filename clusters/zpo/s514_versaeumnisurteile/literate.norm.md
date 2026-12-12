# ZPO § 514 — Versäumnisurteile

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 514, 619880, 620321, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Ein Versäumnisurteil kann von der Partei, gegen die es erlassen ist, mit der Berufung oder Anschlussberufung nicht angefochten werden.</P><P>(2) Ein Versäumnisurteil, gegen das der Einspruch an sich nicht statthaft ist, unterliegt der Berufung oder Anschlussberufung insoweit, als sie darauf gestützt wird, dass der Fall der schuldhaften Versäumung nicht vorgelegen habe. § 511 Abs. 2 ist nicht anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 514 Abs. 2** (Berufung gegen ein Versäumnisurteil, gegen das der Einspruch an sich nicht statthaft ist). Abs. 2 carries the conditions of the rule. Abs. 1 (exclusion of an appeal by the party against whom the default judgment was issued) is out of scope and is not modelled. The second sentence of Abs. 2 (`§ 511 Abs. 2 ist nicht anzuwenden.`) is a cross-reference and is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `appeal_against_vu` (trigger) | BOOL | `mit der Berufung oder Anschlussberufung` / `unterliegt der Berufung oder Anschlussberufung` | `appealAgainstVu` |
| `einspruch_not_statthaft` | BOOL | `gegen das der Einspruch an sich nicht statthaft ist` | `einspruchNotStatthaft` |
| `appeal_grounds_no_culpable_default` | BOOL | `insoweit, als sie darauf gestützt wird, dass der Fall der schuldhaften Versäumung nicht vorgelegen habe` | `appealGroundsNoCulpableDefault` |

No element is an integer: the slice states no amount, period or count. The consequence (`unterliegt der Berufung`) is not an input element. `Holds` means that the conditions of Abs. 2 are met, so the appeal is open to the extent it rests on the stated ground.

## Verdict rule

- **`Holds`:** the trigger holds, `einspruch_not_statthaft` holds and `appeal_grounds_no_culpable_default` holds.
- **`Negated`:** the trigger holds but at least one of the two conditions fails.
- **`Silent`:** the trigger fails. No appeal or cross-appeal is brought against a default judgment, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS514`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same appeal with both conditions met, `Holds`, versus the same appeal in which the ground is absent (`appealGroundsNoCulpableDefault` flipped to false), `Negated`.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_appeal`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/berufungsklaeger.json` (Berufungskläger, the party that brings the appeal or cross-appeal) and `seats/berufungsbeklagter.json` (Berufungsbeklagter, the opposing party). `tests/mirror_cases.json` holds six cases with six distinct input vectors: `Holds`, `Negated` (single failure, once for each condition), `Negated` (both conditions fail), `Silent` (no appeal, all false), and the isolated trigger flip from the `Holds` vector (`Silent`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model Abs. 1, the content of § 511 Abs. 2, how the facts of the culpable default are established, or the procedural consequences of an appeal under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
