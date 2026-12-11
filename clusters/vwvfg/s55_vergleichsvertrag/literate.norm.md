# VwVfG § 55 — Vergleichsvertrag

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 55, 141997, 142409, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>Ein öffentlich-rechtlicher Vertrag im Sinne des § 54 Satz 2, durch den eine bei verständiger Würdigung des Sachverhalts oder der Rechtslage bestehende Ungewissheit durch gegenseitiges Nachgeben beseitigt wird (Vergleich), kann geschlossen werden, wenn die Behörde den Abschluss des Vergleichs zur Beseitigung der Ungewissheit nach pflichtgemäßem Ermessen für zweckmäßig hält.</P></Content>
```

## Tatbestand → elements

Modelled sentence: **§ 55** (Vergleichsvertrag as a public-law contract). The sentence carries the conditions of the rule (`kann geschlossen werden, wenn …`). The consequence (`kann geschlossen werden`) is not an input element. The reference to § 54 Satz 2 (the type of public-law contract) is a cross-reference and is not modelled; the definition of the contract type is out of scope.

Out of scope: the content of § 54 Satz 2 (the contract type, presupposed only by `Ein öffentlich-rechtlicher Vertrag im Sinne des § 54 Satz 2`) and the procedural rules for concluding such a contract in other sections.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `uncertainty_exists` (trigger) | BOOL | `eine bei verständiger Würdigung des Sachverhalts oder der Rechtslage bestehende Ungewissheit` | `uncertaintyExists` |
| `resolved_by_mutual_concession` | BOOL | `durch gegenseitiges Nachgeben beseitigt wird (Vergleich)` | `resolvedByMutualConcession` |
| `authority_deems_expedient` | BOOL | `wenn die Behörde den Abschluss des Vergleichs zur Beseitigung der Ungewissheit nach pflichtgemäßem Ermessen für zweckmäßig hält` | `authorityDeemsExpedient` |

No element is an integer: the slice states no amount, period or count. The trigger is the existence of an uncertainty of the kind described (on reasonable assessment of the facts or of the law); if it is absent, § 55 is not engaged.

## Verdict rule

- **`Holds`:** the trigger holds, `resolved_by_mutual_concession` holds and `authority_deems_expedient` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the removal by mutual concession or the expedience finding is absent.
- **`Silent`:** the trigger fails. No uncertainty of the described kind exists, so § 55 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS55`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same settlement with all conditions met, `Holds`, versus the same settlement in which the authority does not consider it expedient, `Negated`. Only `authority_deems_expedient` differs.
- `holds_requires_all_elements`: `Holds` forces each of the three elements.
- `silent_requires_no_uncertainty`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/behoerde.json` (Behörde) and `seats/buerger.json` (Beteiligter). The seat questions for `uncertainty_exists` name both statutory alternatives (Sachverhalt and Rechtslage). `tests/mirror_cases.json` holds seven distinct input vectors: `Holds`, `Silent` (no uncertainty, all false), `Silent` (trigger absent, other elements mixed), `Negated` (multiple failures), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of the sentence are met in the input facts. It does not model how the uncertainty is established, the content of the settlement, the procedural form of its conclusion, or the legal effects of a concluded settlement.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
