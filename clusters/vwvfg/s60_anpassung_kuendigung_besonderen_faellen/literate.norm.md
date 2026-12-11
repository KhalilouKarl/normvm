# VwVfG § 60 — Anpassung und Kündigung in besonderen Fällen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 60, 146328, 147108, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Haben die Verhältnisse, die für die Festsetzung des Vertragsinhalts maßgebend gewesen sind, sich seit Abschluss des Vertrags so wesentlich geändert, dass einer Vertragspartei das Festhalten an der ursprünglichen vertraglichen Regelung nicht zuzumuten ist, so kann diese Vertragspartei eine Anpassung des Vertragsinhalts an die geänderten Verhältnisse verlangen oder, sofern eine Anpassung nicht möglich oder einer Vertragspartei nicht zuzumuten ist, den Vertrag kündigen. Die Behörde kann den Vertrag auch kündigen, um schwere Nachteile für das Gemeinwohl zu verhüten oder zu beseitigen.</P><P>(2) Die Kündigung bedarf der Schriftform, soweit nicht durch Rechtsvorschrift eine andere Form vorgeschrieben ist. Sie soll begründet werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 60 Abs. 1 Satz 1, Kündigungsalternative**. The slice states that a contracting party may terminate the contract when the decisive circumstances changed so materially that holding to the original arrangement is not reasonable, and when, `sofern eine Anpassung nicht möglich oder einer Vertragspartei nicht zuzumuten ist`, an adjustment is not possible or not reasonable. The three conditions of this alternative are modelled as elements. The Anpassung alternative (`eine Anpassung des Vertragsinhalts ... verlangen`), the authority's termination right in Satz 2, and Abs. 2 (Schriftform and reasons) are out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `circumstances_changed_materially` (trigger) | BOOL | `Haben die Verhältnisse, die für die Festsetzung des Vertragsinhalts maßgebend gewesen sind, sich seit Abschluss des Vertrags so wesentlich geändert` | `circumstancesChangedMaterially` |
| `holding_unreasonable` | BOOL | `dass einer Vertragspartei das Festhalten an der ursprünglichen vertraglichen Regelung nicht zuzumuten ist` | `holdingUnreasonable` |
| `adjustment_impossible_or_unreasonable` | BOOL | `sofern eine Anpassung nicht möglich oder einer Vertragspartei nicht zuzumuten ist` | `adjustmentImpossibleOrUnreasonable` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`den Vertrag kündigen`) is not an input element. `Holds` means that the conditions of the termination alternative are met.

## Verdict rule

- **`Holds`:** the trigger holds, `holding_unreasonable` holds, and `adjustment_impossible_or_unreasonable` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two further conditions fails. Example: `Negated` with the trigger present and both further conditions absent.
- **`Silent`:** the trigger fails. The circumstances did not change materially, so § 60 Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS60`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same contract with all conditions met, `Holds`, versus the same contract where holding to the original arrangement is not unreasonable, `Negated`. Only `holding_unreasonable` differs.
- `holds_requires_all_elements`: `Holds` forces all three elements.
- `silent_requires_no_change`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/behoerde.json` (Behörde) and `seats/vertragspartei.json` (Vertragspartei, not the authority). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no change, all false), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the two other flips give `Negated`), plus one case with the trigger absent and one further condition present.

## Scope and limits

The verdict only states whether the conditions of the termination alternative in § 60 Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, whether an adjustment is actually possible, the content of a possible adjustment, or the procedural consequences of a termination.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
