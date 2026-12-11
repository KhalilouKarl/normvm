# AktG § 199 — Ausgabe der Bezugsaktien

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 199, 428076, 428916, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Der Vorstand darf die Bezugsaktien nur in Erfüllung des im Beschluß über die bedingte Kapitalerhöhung festgesetzten Zwecks und nicht vor der vollen Leistung des Gegenwerts ausgeben, der sich aus dem Beschluß ergibt.</P><P>(2) Der Vorstand darf Bezugsaktien gegen Wandelschuldverschreibungen nur ausgeben, wenn der Unterschied zwischen dem Ausgabebetrag der zum Umtausch eingereichten Schuldverschreibungen und dem höheren geringsten Ausgabebetrag der für sie zu gewährenden Bezugsaktien aus einer anderen Gewinnrücklage, soweit sie zu diesem Zweck verwandt werden kann, oder durch Zuzahlung des Umtauschberechtigten gedeckt ist. Dies gilt nicht, wenn der Gesamtbetrag, zu dem die Schuldverschreibungen ausgegeben sind, den geringsten Ausgabebetrag der Bezugsaktien insgesamt erreicht oder übersteigt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 199 Abs. 2** (Ausgabe von Bezugsaktien gegen Wandelschuldverschreibungen). Sentence 1 states the condition for issuance (`nur ausgeben, wenn der Unterschied ... gedeckt ist`). Sentence 2 (`Dies gilt nicht, wenn der Gesamtbetrag ... erreicht oder übersteigt`) is an exception to it.

Out of scope: Abs. 1 (issuance only for the purpose of the conditional capital increase and not before full payment of the consideration). Its conditions are not modelled here.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `issued_against_convertible_bonds` (trigger) | BOOL | `Bezugsaktien gegen Wandelschuldverschreibungen ausgeben` (Satz 1) | `issuedAgainstConvertibleBonds` |
| `difference_covered` | BOOL | `wenn der Unterschied ... aus einer anderen Gewinnrücklage, soweit sie zu diesem Zweck verwandt werden kann, oder durch Zuzahlung des Umtauschberechtigten gedeckt ist` (Satz 1) | `differenceCovered` |
| `bond_total_reaches_min_issue_amount` | BOOL | `wenn der Gesamtbetrag, zu dem die Schuldverschreibungen ausgegeben sind, den geringsten Ausgabebetrag der Bezugsaktien insgesamt erreicht oder übersteigt` (Satz 2) | `bondTotalReachesMinIssueAmount` |

No element is an integer. The slice states no amount or count as a number; the two amounts in Satz 2 are compared only as facts (`erreicht oder übersteigt`), so each is a BOOL. The legal consequence (`nur ausgeben`, `gilt nicht`) is not an input element. `Holds` means that the issuance meets the condition of Abs. 2.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `difference_covered` or `bond_total_reaches_min_issue_amount` holds (`holds` = `all` of the trigger and `any` of the two alternatives).
- **`Negated`:** the trigger holds, but neither alternative holds.
- **`Silent`:** the trigger fails. No issuance of Bezugsaktien against convertible bonds takes place, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS199`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsHolds` (coverage present) gives `Holds`; `factsNegated` (coverage absent, Satz 2 exception absent) gives `Negated`. The vectors differ only in `difference_covered`.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one of the two alternatives.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/vorstand.json` (Vorstand der Gesellschaft) and `seats/umtauschberechtigter.json` (Umtauschberechtigter Inhaber der Wandelschuldverschreibungen). Each seat's coverage question names both statutory alternatives (other Gewinnrücklage and Zuzahlung).

`tests/mirror_cases.json` holds seven cases: three `Holds` (one per alternative and both together), one `Negated`, and `Silent` cases. The isolated flip from a `Holds` vector gives `Negated` for the coverage element and for the Satz 2 element; both flips produce the same input vector (no convertible-bond coverage, no Satz 2 exception), so it is stored once. The trigger flip gives `Silent`.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model the amounts behind the coverage, the origin of a Gewinnrücklage, the Zuzahlung amount, or the lowest issue amount of the shares. It also does not model Abs. 1.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
