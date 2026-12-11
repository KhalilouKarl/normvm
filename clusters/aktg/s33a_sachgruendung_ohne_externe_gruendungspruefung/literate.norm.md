# AktG § 33a — Sachgründung ohne externe Gründungsprüfung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 33a, 67375, 69012, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Von einer Prüfung durch Gründungsprüfer kann bei einer Gründung mit Sacheinlagen oder Sachübernahmen (§ 33 Abs. 2 Nr. 4) abgesehen werden, soweit eingebracht werden sollen: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">übertragbare Wertpapiere oder Geldmarktinstrumente im Sinne des § 2 Absatz 1 und 2 des Wertpapierhandelsgesetzes, wenn sie mit dem gewichteten Durchschnittspreis bewertet werden, zu dem sie während der letzten drei Monate vor dem Tag ihrer tatsächlichen Einbringung auf einem oder mehreren organisierten Märkten im Sinne von § 2 Absatz 11 des Wertpapierhandelsgesetzes gehandelt worden sind,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">andere als die in Nummer 1 genannten Vermögensgegenstände, wenn eine Bewertung zu Grunde gelegt wird, die ein unabhängiger, ausreichend vorgebildeter und erfahrener Sachverständiger nach den allgemein anerkannten Bewertungsgrundsätzen mit dem beizulegenden Zeitwert ermittelt hat und wenn der Bewertungsstichtag nicht mehr als sechs Monate vor dem Tag der tatsächlichen Einbringung liegt.</LA></DD></DL></P><P>(2) Absatz 1 ist nicht anzuwenden, wenn der gewichtete Durchschnittspreis der Wertpapiere oder Geldmarktinstrumente (Absatz 1 Nr. 1) durch außergewöhnliche Umstände erheblich beeinflusst worden ist oder wenn anzunehmen ist, dass der beizulegende Zeitwert der anderen Vermögensgegenstände (Absatz 1 Nr. 2) am Tag ihrer tatsächlichen Einbringung auf Grund neuer oder neu bekannt gewordener Umstände erheblich niedriger ist als der von dem Sachverständigen angenommene Wert.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 33a Abs. 1** (Verzicht auf die Prüfung durch Gründungsprüfer bei Sacheinlagen oder Sachübernahmen). Abs. 1 has an introductory clause (`Von einer Prüfung durch Gründungsprüfer kann ... abgesehen werden, soweit eingebracht werden sollen`), an alternative in Nr. 1 (securities and money-market instruments) and an alternative in Nr. 2 (other assets with an expert valuation). The alternatives are modelled as a disjunction; the consequence (`kann ... abgesehen werden`) is not an input element.

Out of scope: **Abs. 2** (exceptions under which Abs. 1 is not applied: `außergewöhnliche Umstände` and a significantly lower fair value on the contribution date). These are not modelled, so `Holds` means that the conditions of Abs. 1 are met, not that no Abs. 2 exception applies. The reference to § 33 Abs. 2 Nr. 4 is cited inside the trigger and is not modelled further. The `soweit` (to the extent) limit is applied to one contributed item at a time; the facts are one item per case.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `contribution_in_kind` (trigger) | BOOL | `bei einer Gründung mit Sacheinlagen oder Sachübernahmen (§ 33 Abs. 2 Nr. 4)` | `contributionInKind` |
| `nr1_listed_securities_weighted_price` | BOOL | `übertragbare Wertpapiere oder Geldmarktinstrumente ... wenn sie mit dem gewichteten Durchschnittspreis bewertet werden, zu dem sie während der letzten drei Monate ... auf einem oder mehreren organisierten Märkten ... gehandelt worden sind` (Nr. 1) | `nr1ListedSecuritiesWeightedPrice` |
| `nr2_independent_expert_fair_value` | BOOL | `andere als die in Nummer 1 genannten Vermögensgegenstände, wenn eine Bewertung zu Grunde gelegt wird, die ein unabhängiger, ausreichend vorgebildeter und erfahrener Sachverständiger ... mit dem beizulegenden Zeitwert ermittelt hat` (Nr. 2) | `nr2IndependentExpertFairValue` |
| `nr2_valuation_date_max_six_months` | BOOL | `wenn der Bewertungsstichtag nicht mehr als sechs Monate vor dem Tag der tatsächlichen Einbringung liegt` (Nr. 2) | `nr2ValuationDateMaxSixMonths` |

No element is an integer. The slice states the periods `drei Monate` and `sechs Monate` in months; per the protocol these are modelled as BOOL conditions (`innerhalb der Frist`), not as integers. The phrase `andere als die in Nummer 1 genannten` is a scope description of Nr. 2 and is not a separate element.

## Verdict rule

- **`Holds`:** `contribution_in_kind` holds, and either `nr1_listed_securities_weighted_price` holds, or both `nr2_independent_expert_fair_value` and `nr2_valuation_date_max_six_months` hold. In the protocol this is `all` of the trigger and `any` of the Nr. 1 element and the `all` of the two Nr. 2 elements.
- **`Negated`:** the trigger holds but neither alternative is met. Example: the Nr. 2 valuation date is more than six months before the contribution (`factsSixMonthsExceeded`).
- **`Silent`:** the trigger fails. No contribution in kind is made, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS33a`):
- `silent_witness`, `negated_witness`, `holds_witness` (Nr. 1 alternative) and `holds_nr2_witness` (Nr. 2 alternative), decided by kernel evaluation.
- `boundary_witness`: the Nr. 2 case with the valuation date within six months (`Holds`) versus the same case with the valuation date more than six months before (`Negated`). Only `nr2_valuation_date_max_six_months` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_contribution`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_holds_nr2_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/gruender.json` (einbringender Gründer) and `seats/registergericht.json` (Registergericht). Each seat question covers every alternative of the element it maps to: the trigger question names both `Sacheinlage` and `Sachübernahme`, the Nr. 1 question names the securities, the three-month weighted price and the organized market, and the Nr. 2 questions name the expert, the fair value and the six-month limit.

`tests/mirror_cases.json` holds eight distinct vectors: two `Holds` (one per alternative), two `Silent` (trigger absent, and nothing engaged), and three `Negated`. Isolated boundary flips cover every element: the trigger (`AKTG33A-C8`, from the Nr. 2 Holds vector), the Nr. 1 element (`nr1` flipped off from the Nr. 1 Holds vector gives the Negated vector `C5`), the expert valuation (`C7`) and the six-month limit (`C6`). Because the two alternatives are an OR, no single Holds vector can flip every element to Negated; the Nr. 1 flip is taken from the Nr. 1 vector and the Nr. 2 flips from the Nr. 2 vector.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met for one contributed item in the input facts. It does not model Abs. 2, the valuation itself, the content of the expert report, the `soweit` split across several items, or the consequences of the exemption for the formation procedure.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
