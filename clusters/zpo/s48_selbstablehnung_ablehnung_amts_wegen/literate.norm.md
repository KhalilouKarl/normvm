# ZPO § 48 — Selbstablehnung; Ablehnung von Amts wegen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 48, 174696, 175075, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Das für die Erledigung eines Ablehnungsgesuchs zuständige Gericht hat auch dann zu entscheiden, wenn ein solches Gesuch nicht angebracht ist, ein Richter aber von einem Verhältnis Anzeige macht, das seine Ablehnung rechtfertigen könnte, oder wenn aus anderer Veranlassung Zweifel darüber entstehen, ob ein Richter kraft Gesetzes ausgeschlossen sei.</P></Content>
```

## Tatbestand → elements

Modelled sentence: the single sentence of § 48 as pinned in the slice above (the pinned text carries no Absatz marker). The modelled rule is the court's duty to decide even without a recusal motion (`hat auch dann zu entscheiden, wenn ein solches Gesuch nicht angebracht ist`), with its two alternative occasions. The duty itself (`hat ... zu entscheiden`) is the consequence and is not an input element. No other sentence of the law is modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `no_request_filed` (trigger) | BOOL | `wenn ein solches Gesuch nicht angebracht ist` | `noRequestFiled` |
| `judge_reports_relationship` | BOOL | `ein Richter aber von einem Verhältnis Anzeige macht, das seine Ablehnung rechtfertigen könnte` | `reportsRelationship` |
| `doubts_on_statutory_exclusion` | BOOL | `oder wenn aus anderer Veranlassung Zweifel darüber entstehen, ob ein Richter kraft Gesetzes ausgeschlossen sei` | `doubtsArise` |

No element is an integer: the slice states no period, amount or count. The two alternatives are joined by `oder` in the slice and are modelled as `any` in `holds`.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `judge_reports_relationship` and `doubts_on_statutory_exclusion` holds (`holds` = `all` of the trigger and `any` of the two alternatives).
- **`Negated`:** the trigger holds but neither alternative holds.
- **`Silent`:** the trigger fails. A recusal motion was filed, so the case-without-motion rule of this sentence is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS48`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case without a motion, where the judge's report is present (`Holds`) versus absent (`Negated`). Only `judge_reports_relationship` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_motion_filed`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/verfahrensbeteiligte.json` (Verfahrensbeteiligte) and `seats/gericht.json` (Gericht). Each seat carries one question per element, covering both alternatives. `tests/mirror_cases.json` holds seven cases: `Holds` with each alternative alone and with both, `Negated` (no alternative), `Silent` (motion filed, with and without an alternative), and one isolated flip from the `Holds` vector `(true, true, false)` for the trigger (gives `Silent`). The flip of the judge's report from that vector gives `(true, false, false)`, which is the same input as the `Negated` case `ZPO48-C4-NO-ALTERNATIVE-NEGATED`; the flip of the doubts alternative from `(true, false, true)` gives the same vector, so one case covers both isolated alternative flips.

## Scope and limits

The verdict only states whether the condition of this sentence is met in the input facts. It does not model how the facts are established, how a judge's report or a doubt is reached, which court decides under the first sentence, or how the decision is made once the court has to decide.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
