# EStG § 4i — Sonderbetriebsausgabenabzug bei Vorgängen mit Auslandsbezug

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 4i, 211386, 211836, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P><SUP class="Rec">1</SUP>Aufwendungen dürfen nicht als Sonderbetriebsausgaben abgezogen werden, soweit sie auch die Steuerbemessungsgrundlage in einem anderen Staat mindern. <SUP class="Rec">2</SUP>Satz 1 gilt nicht, soweit diese Aufwendungen Erträge desselben Steuerpflichtigen mindern, die bei ihm sowohl der inländischen Besteuerung unterliegen als auch nachweislich der tatsächlichen Besteuerung in dem anderen Staat.</P></Content>
```

## Tatbestand → elements

Modelled rule: **§ 4i Satz 1 and Satz 2** (the single paragraph of § 4i; no Absatz numbering in the pinned text). Satz 1 states the Abzugsverbot; Satz 2 states the exception to it. The pinned text has no further subsections, so nothing is out of scope within § 4i, but the modelling below is a whole-case Boolean reading of the words `soweit`.

| Element id | Kind | Words of the slice | Lean parameter |
|---|---|---|---|
| `reduces_foreign_tax_base` (trigger) | BOOL | `soweit sie auch die Steuerbemessungsgrundlage in einem anderen Staat mindern` (Satz 1) | `reducesForeignTaxBase` |
| `reduces_same_taxpayer_income` | BOOL | `Erträge desselben Steuerpflichtigen mindern` (Satz 2) | `reducesSameTaxpayerIncome` |
| `income_taxed_in_both_states` | BOOL | `die bei ihm sowohl der inländischen Besteuerung unterliegen als auch nachweislich der tatsächlichen Besteuerung in dem anderen Staat` (Satz 2) | `incomeTaxedInBothStates` |

No element is an integer: the slice states no amount, period or count. The consequence (`nicht als Sonderbetriebsausgaben abgezogen werden`) is not an input element. `Holds` means that the Abzugsverbot of Satz 1 applies.

Satz 2 is modelled as one exception built from two conditions. It applies only when both `reduces_same_taxpayer_income` and `income_taxed_in_both_states` hold, and the verdict uses `not (all [reduces_same_taxpayer_income, income_taxed_in_both_states])`.

## Verdict rule

- **`Holds`:** the trigger holds and the Satz 2 exception does not apply (`holds` = `all [trigger, not (all [reduces_same_taxpayer_income, income_taxed_in_both_states])]`).
- **`Negated`:** the trigger holds and the Satz 2 exception applies (both Satz 2 conditions hold). The Abzugsverbot is not engaged.
- **`Silent`:** the trigger fails. The expenses do not reduce a tax base in another state, so § 4i is not engaged.

Boundary: the two Satz 2 conditions are individually insufficient. With `reduces_same_taxpayer_income` alone, or with `income_taxed_in_both_states` alone, the verdict stays `Holds`. Only the conjunction flips it to `Negated`.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS4i`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same expenses with `reduces_same_taxpayer_income` true and `income_taxed_in_both_states` false (`Holds`), versus the same with `income_taxed_in_both_states` also true (`Negated`). Only `income_taxed_in_both_states` differs.
- `holds_requires_trigger`: `Holds` forces the trigger and the absence of the Satz 2 exception.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (the taxpayer) and `seats/finanzamt.json` (the tax office). `tests/mirror_cases.json` holds all eight Boolean vectors of the three elements: `Holds` (three vectors), `Negated` (the full Satz 2 exception), and `Silent` (trigger false, four vectors). Isolated flips from the `Holds` vector `(true, false, false)`: the trigger flip gives `Silent`. Flipping either Satz 2 condition alone gives `Holds` and not `Negated`, because the exception needs both conditions; this is the verdict the model yields and is recorded as such in the mirror cases.

## Scope and limits

The verdict states only whether the Satz 1 Abzugsverbot applies to the facts entered. `soweit` (to the extent) makes Satz 1 and the Satz 2 exception partial in the statute. The model reduces this to whole-case Booleans and does not compute the amount that is not deductible. It does not model how the facts (in particular the proof of taxation abroad, `nachweislich`) are established, the amounts of the expenses, or the tax consequences of the verdict.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
