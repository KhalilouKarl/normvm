# VwVfG § 86 — Abberufung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 86, 205306, 205854, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>Personen, die zu ehrenamtlicher Tätigkeit herangezogen worden sind, können von der Stelle, die sie berufen hat, abberufen werden, wenn ein wichtiger Grund vorliegt. Ein wichtiger Grund liegt insbesondere vor, wenn der ehrenamtlich Tätige <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">seine Pflicht gröblich verletzt oder sich als unwürdig erwiesen hat,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">seine Tätigkeit nicht mehr ordnungsgemäß ausüben kann.</LA></DD> </DL></P></Content>
```

## Tatbestand → elements

Modelled rule: the single paragraph of § 86 in the pinned slice. Its first sentence states the removal condition (`ein wichtiger Grund vorliegt`), and its second sentence lists the grounds that `insbesondere` constitute a wichtiger Grund (numbered items 1 and 2). Both sentences are modelled through the four elements below. The slice has no Absatz numbering, so the modelled text is the whole paragraph.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `called_to_honorary_role` (trigger) | BOOL | `Personen, die zu ehrenamtlicher Tätigkeit herangezogen worden sind` | scope of the rule (Satz 1) |
| `serious_duty_breach` | BOOL | `seine Pflicht gröblich verletzt` (Satz 2, Nr. 1, first alternative) | ground |
| `proved_unworthy` | BOOL | `sich als unwürdig erwiesen hat` (Satz 2, Nr. 1, second alternative) | ground |
| `unable_to_perform` | BOOL | `seine Tätigkeit nicht mehr ordnungsgemäß ausüben kann` (Satz 2, Nr. 2) | ground |

No element is an integer: the slice states no amount, period or count. The consequence (`abberufen werden`) and the removing authority (`von der Stelle, die sie berufen hat`) are not input elements. `Holds` means that the modelled removal conditions are met.

## Verdict rule

- **`Silent`:** `called_to_honorary_role` does not hold. The rule is not engaged.
- **`Holds`:** `called_to_honorary_role` holds and at least one of `serious_duty_breach`, `proved_unworthy` or `unable_to_perform` holds (`holds` = `all` of the trigger and `any` of the three grounds).
- **`Negated`:** the trigger holds and none of the three grounds holds.

Scope limit on `Negated`: the slice says `insbesondere`, so the three items are the enumerated grounds. The general clause `ein wichtiger Grund` beyond these items is not modelled as a separate element. `Negated` therefore means that none of the enumerated grounds is present in the input facts. It does not state that no wichtiger Grund exists.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS86`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same person with only `serious_duty_breach` present gives `Holds`, and the same person with no ground gives `Negated`. Only `serious_duty_breach` differs.
- `holds_requires_trigger_and_ground`: `Holds` forces the trigger and at least one ground.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/behoerde.json` (the authority that called the person) and `seats/ehrenamtlich_taetiger.json` (the honorary person). `tests/mirror_cases.json` holds nine cases: `Holds` vectors with one, two and three grounds, `Negated` with no ground, `Silent` with the trigger absent, and one isolated flip per element. The isolated flips start from the `Holds` vector with only `serious_duty_breach` present. The flip of that ground gives `Negated`. The flip of the trigger gives `Silent`. Flips that add `proved_unworthy` or `unable_to_perform` stay `Holds`, because the rule is an `any` over the grounds.

## Scope and limits

The verdict only states whether the modelled removal conditions of § 86 are met in the input facts. It does not model the removing authority, the procedure for a removal, the discretion expressed by `können`, or any ground beyond the two enumerated items. Holds does not state that a removal takes place.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
