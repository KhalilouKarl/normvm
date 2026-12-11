# ZPO § 43 — Verlust des Ablehnungsrechts

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 43, 170939, 171190, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Eine Partei kann einen Richter wegen Besorgnis der Befangenheit nicht mehr ablehnen, wenn sie sich bei ihm, ohne den ihr bekannten Ablehnungsgrund geltend zu machen, in eine Verhandlung eingelassen oder Anträge gestellt hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 43** (the sole sentence of the section). The statute states that a party can no longer reject a judge for bias (`Besorgnis der Befangenheit`) if it has, without asserting the ground it knows, engaged in a hearing with the judge or filed motions with the judge. The consequence (`nicht mehr ablehnen`) is not an input element; `Holds` means that the condition of the rule is met. No other subsection exists in this section, so none is out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `ablehnungsgrund_bekannt` (trigger) | BOOL | `den ihr bekannten Ablehnungsgrund` | `ablehnungsgrundBekannt` |
| `eingelassen_oder_antrag_gestellt` | BOOL | `in eine Verhandlung eingelassen oder Anträge gestellt hat` (either alternative suffices) | `eingelassenOderAntragGestellt` |
| `grund_nicht_geltend_gemacht` | BOOL | `ohne den ihr bekannten Ablehnungsgrund geltend zu machen` | `grundNichtGeltendGemacht` |

No element is an integer: the slice states no amount, period or count. The party and the judge (`Eine Partei`, `einen Richter`) are presupposed and are not modelled as elements.

## Verdict rule

- **`Holds`:** the trigger holds, and `eingelassen_oder_antrag_gestellt` and `grund_nicht_geltend_gemacht` both hold (`holds` = `all` of the two positive elements).
- **`Negated`:** the trigger holds, but the party has neither engaged in a hearing nor filed motions, or it has asserted the known ground beforehand.
- **`Silent`:** the trigger fails. The party does not know the ground for rejection, so § 43 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS43`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same party with all conditions met, `Holds`, versus the same party without engagement or motion, `Negated`. Only `eingelassen_oder_antrag_gestellt` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_ground_unknown`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/ablehnende_partei.json` (party seeking rejection) and `seats/gegenpartei.json` (opposing party). The engagement element is asked with both statutory alternatives in one question. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (ground unknown, all false), one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; engagement flip and assertion flip give `Negated`), and one further `Silent` case with the trigger absent.

## Scope and limits

The verdict only states whether the conditions of § 43 are met in the input facts. It does not model when a ground for rejection arises, what counts as a hearing (`Verhandlung`) or a motion (`Antrag`) in detail, the procedure for rejection, or the consequences of a rejection that is not barred.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
