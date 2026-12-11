# AktG § 36a — Leistung der Einlagen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 36a, 72919, 73575, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Bei Bareinlagen muß der eingeforderte Betrag (§ 36 Abs. 2) mindestens ein Viertel des geringsten Ausgabebetrags und bei Ausgabe der Aktien für einen höheren als diesen auch den Mehrbetrag umfassen.</P><P>(2) Sacheinlagen sind vollständig zu leisten. Besteht die Sacheinlage in der Verpflichtung, einen Vermögensgegenstand auf die Gesellschaft zu übertragen, so muß diese Leistung innerhalb von fünf Jahren nach der Eintragung der Gesellschaft in das Handelsregister zu bewirken sein. Der Wert muß dem geringsten Ausgabebetrag und bei Ausgabe der Aktien für einen höheren als diesen auch dem Mehrbetrag entsprechen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 36a Abs. 1 Satz 1** (Mindesteinzahlung bei Bareinlagen). The out-of-scope parts are Abs. 2 (Sacheinlagen, including the five-year period stated in years, which is not modelled as an integer) and the Mehrbetrag clause of Abs. 1 (see scope limits below).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `cash_contribution` (trigger) | BOOL | `Bei Bareinlagen` | `cashContribution` |
| `called_amount_cents` | EUR_CENTS (0 … 100000000) | `der eingeforderte Betrag (§ 36 Abs. 2)` | `calledAmountCents` |
| `lowest_issue_amount_cents` | EUR_CENTS (0 … 100000000) | `des geringsten Ausgabebetrags` | `lowestIssueAmountCents` |

The threshold is the fraction written in the slice, `ein Viertel`: the called amount must be at least one quarter of the lowest issue amount. Integer form: `4 × called_amount_cents ≥ lowest_issue_amount_cents`, which is exact over integers (no rounding). Both amounts are held in cents.

## Verdict rule

- **`Holds`:** the trigger holds and `4 × called_amount_cents ≥ lowest_issue_amount_cents` (`holds` = `all` of the trigger and the `ge` comparison).
- **`Negated`:** the trigger holds but the called amount is below one quarter of the lowest issue amount.
- **`Silent`:** no cash contribution (`Bei Bareinlagen` does not apply). Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS36a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: called amount 2500 cents versus 2499 cents with the lowest issue amount 10000 cents. The first is `Holds`, the second `Negated`. Only `called_amount_cents` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and the quarter condition.
- `silent_requires_no_cash_contribution`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/einlagepflichtiger_aktionaer.json` (the shareholder who owes the contribution) and `seats/gesellschaft_vorstand.json` (the company, represented by its Vorstand). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated`, `Silent`, the boundary pair 2500/2499 cents, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; the called-amount and lowest-amount flips give `Negated`).

## Scope and limits

- The Mehrbetrag clause (`bei Ausgabe der Aktien für einen höheren als diesen auch den Mehrbetrag umfassen`) is not modelled. It is a disjunction (applies only when the shares are issued above the lowest issue amount, and then requires the premium to be included), and the isolated-flip test design cannot express a disjunction of two elements without an extra condition element. It is recorded as a limit, not as an element.
- Abs. 2 (Sacheinlagen) is out of scope.
- § 36 Abs. 2 is cited only as the source of the term `eingeforderte Betrag`; its content is not modelled.
- The verdict only states whether the Abs. 1 Satz 1 condition is met by the input facts. It does not model how the amounts are established or the consequences of a shortfall.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
