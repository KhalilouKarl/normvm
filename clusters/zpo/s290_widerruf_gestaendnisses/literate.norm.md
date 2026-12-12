# ZPO § 290 — Widerruf des Geständnisses

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 290, 427109, 427410, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Der Widerruf hat auf die Wirksamkeit des gerichtlichen Geständnisses nur dann Einfluss, wenn die widerrufende Partei beweist, dass das Geständnis der Wahrheit nicht entspreche und durch einen Irrtum veranlasst sei. In diesem Fall verliert das Geständnis seine Wirksamkeit.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 290 Satz 1** (Wirkung des Widerrufs: `Der Widerruf hat auf die Wirksamkeit des gerichtlichen Geständnisses nur dann Einfluss, wenn die widerrufende Partei beweist, dass das Geständnis der Wahrheit nicht entspreche und durch einen Irrtum veranlasst sei.`). Satz 2 (`In diesem Fall verliert das Geständnis seine Wirksamkeit.`) states the consequence and is not an input element. The rule has no numeric threshold, so every element is BOOL.

Out of scope: the statute has no further subsections. The verdict does not model how the proof is conducted, the evidentiary standard applied by the court, or the procedural form of the revocation.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `widerruf_erklaert` (trigger) | BOOL | `Der Widerruf` (Satz 1, subject of the rule) | `widerrufErklaert` |
| `unwahrheit_bewiesen` | BOOL | `die widerrufende Partei beweist, dass das Geständnis der Wahrheit nicht entspreche` | `unwahrheitBewiesen` |
| `irrtum_bewiesen` | BOOL | `beweist, dass … durch einen Irrtum veranlasst sei` | `irrtumBewiesen` |

The consequence (`verliert das Geständnis seine Wirksamkeit`) is not an input element. `Holds` means that the consequence applies.

## Verdict rule

- **`Holds`:** `widerruf_erklaert`, `unwahrheit_bewiesen` and `irrtum_bewiesen` all hold (`holds` = `all` of the three).
- **`Negated`:** the revocation is declared but at least one of the two proofs is not established. The revocation then has no effect on the Wirksamkeit of the confession.
- **`Silent`:** no revocation is declared. § 290 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS290`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same revocation with both proofs established, `Holds`, versus the same revocation with the proof of error not established, `Negated`. Only `irrtum_bewiesen` differs.
- `holds_requires_all_elements`: `Holds` forces the revocation and both proofs.
- `silent_requires_no_revocation`: `Silent` is reached only when no revocation is declared.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/widerrufende_partei.json` (Widerrufende Partei) and `seats/gegenpartei.json` (Gegenpartei). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (no proof), `Silent` (no revocation), one isolated flip of each proof element from the `Holds` vector (`ZPO290-C4`, `ZPO290-C5`, both `Negated`), and one isolated flip of the trigger from the `Holds` vector (`ZPO290-C6`, `Silent`).

## Scope and limits

The verdict only states whether the conditions of § 290 Satz 1 are met in the input facts. It does not model how the facts are established, the standard of proof, or the effect of a revocation on other procedural acts.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
