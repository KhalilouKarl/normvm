# ZPO § 251 — Ruhen des Verfahrens

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 251, 383562, 383900, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Das Gericht hat das Ruhen des Verfahrens anzuordnen, wenn beide Parteien dies beantragen und anzunehmen ist, dass wegen Schwebens von Vergleichsverhandlungen oder aus sonstigen wichtigen Gründen diese Anordnung zweckmäßig ist. Die Anordnung hat auf den Lauf der im § 233 bezeichneten Fristen keinen Einfluss.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 251 Abs. 1 Satz 1** (gerichtliche Anordnung des Ruhens des Verfahrens auf gemeinsamen Antrag beider Parteien). The sentence is modelled as three conditions:

Out of scope: Satz 2 (`Die Anordnung hat auf den Lauf der im § 233 bezeichneten Fristen keinen Einfluss.`), which states a consequence of the order and a cross-reference to § 233; it is not modelled. The cross-referenced § 233 is not modelled. Abs. 2 and further subsections of § 251 are not part of the pinned slice and are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `both_parties_apply` (trigger) | BOOL | `wenn beide Parteien dies beantragen` | `bothPartiesApply` |
| `settlement_or_important_reason` | BOOL | `wegen Schwebens von Vergleichsverhandlungen oder aus sonstigen wichtigen Gründen` | `settlementOrImportantReason` |
| `order_expedient` | BOOL | `anzunehmen ist, dass … diese Anordnung zweckmäßig ist` | `orderExpedient` |

No element is an integer: the slice states no amount, period or count. The consequence (`hat das Ruhen anzuordnen`) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met and the order applies.

## Verdict rule

- **`Holds`:** the trigger holds, `settlement_or_important_reason` holds and `order_expedient` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the reason or the expedience assumption fails.
- **`Silent`:** the trigger fails. The parties do not both apply for the stay, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS251`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same proceeding with both parties applying and a reason present, `Holds` when the expedience assumption holds, versus `Negated` when it does not. Only `order_expedient` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_joint_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). The seat question for `settlement_or_important_reason` covers both statutory alternatives (Schweben von Vergleichsverhandlungen and sonstige wichtige Gründe). `tests/mirror_cases.json` holds eight cases, covering all eight input vectors: `Holds` (all true), `Negated` (reason absent; expedience absent; trigger alone; trigger with reason), and `Silent` (no joint application, with the other elements all false or both true). The isolated flips from the `Holds` vector are: trigger flip gives `Silent`, reason flip gives `Negated`, expedience flip gives `Negated`.

## Scope and limits

The verdict only states whether the conditions of § 251 Abs. 1 Satz 1 are met in the input facts. It does not model how the court assesses the expedience of an order, how the facts are established, or the procedural consequences of the stay under Satz 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
