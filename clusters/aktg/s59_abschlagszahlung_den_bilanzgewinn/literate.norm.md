# AktG § 59 — Abschlagszahlung auf den Bilanzgewinn

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 59, 106654, 107368, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Satzung kann den Vorstand ermächtigen, nach Ablauf des Geschäftsjahrs auf den voraussichtlichen Bilanzgewinn einen Abschlag an die Aktionäre zu zahlen.</P><P>(2) Der Vorstand darf einen Abschlag nur zahlen, wenn ein vorläufiger Abschluß für das vergangene Geschäftsjahr einen Jahresüberschuß ergibt. Als Abschlag darf höchstens die Hälfte des Betrags gezahlt werden, der von dem Jahresüberschuß nach Abzug der Beträge verbleibt, die nach Gesetz oder Satzung in Gewinnrücklagen einzustellen sind. Außerdem darf der Abschlag nicht die Hälfte des vorjährigen Bilanzgewinns übersteigen.</P><P>(3) Die Zahlung eines Abschlags bedarf der Zustimmung des Aufsichtsrats.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 59 Abs. 2** (Zahlung eines Abschlags nach Ablauf des Geschäftsjahrs, Bedingungen des Vorstands). Sentence 1 carries the condition that a preliminary statement shows a Jahresüberschuss. Sentence 2 carries the cap of half of the amount left after deduction of Gewinnrücklagen. Sentence 3 carries the cap of half of the prior year's Bilanzgewinn. Both caps are modelled as integer inequalities `2 × advance ≤ base`, which is exact over integers and expresses "nicht ... höher als die Hälfte".

Out of scope: Abs. 1 (Satzungsermächtigung), Abs. 3 (Zustimmung des Aufsichtsrats) and the content of the Satzung. The verdict does not state that a payment is otherwise permitted.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `advance_payment_made` (trigger) | BOOL | `Der Vorstand darf einen Abschlag nur zahlen` (Abs. 2 Satz 1, presupposed by the payment) | `advancePaymentMade` |
| `preliminary_profit_shown` | BOOL | `wenn ein vorläufiger Abschluß für das vergangene Geschäftsjahr einen Jahresüberschuß ergibt` (Satz 1) | `preliminaryProfitShown` |
| `advance_amount_cents` | EUR_CENTS (0 to 100000000) | `Als Abschlag` (Satz 2; the amount paid) | `advanceAmountCents` |
| `remaining_profit_cents` | EUR_CENTS (0 to 100000000) | `höchstens die Hälfte des Betrags gezahlt werden, der von dem Jahresüberschuß nach Abzug der Beträge verbleibt` (Satz 2) | `remainingProfitCents` |
| `prior_year_profit_cents` | EUR_CENTS (0 to 100000000) | `nicht die Hälfte des vorjährigen Bilanzgewinns übersteigen` (Satz 3) | `priorYearProfitCents` |

Holds requires `2 × advance_amount_cents ≤ remaining_profit_cents` and `2 × advance_amount_cents ≤ prior_year_profit_cents`. The factor 2 is the arithmetic form of "die Hälfte" and is the only integer literal in the rule. No other numbers are used.

The consequence (the Vorstand darf den Abschlag zahlen) is not an input element. `Holds` means that the stated conditions are met.

## Verdict rule

- **`Holds`:** the trigger holds, the preliminary statement shows a Jahresüberschuss, and both half-caps are met (`holds` = `all` of the four conditions).
- **`Negated`:** the trigger holds but the surplus is not shown or one of the two half-caps is exceeded.
- **`Silent`:** the trigger fails. No advance payment is made, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS59`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the advance of 5000 cents against a remaining surplus of 10000 cents is `Holds`; the advance of 5001 cents against the same surplus is `Negated`. Only the advance amount differs (x versus x+1 at the threshold `2x ≤ remaining`).
- `holds_requires_all_elements`: `Holds` forces the trigger, the surplus condition and both half-caps.
- `silent_requires_no_trigger`: `Silent` is reached only when no advance payment is made.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/aktionaer.json` (Aktionär) and `seats/vorstand.json` (Vorstand). `tests/mirror_cases.json` holds ten cases: `Holds` (base, zero advance, both caps at exact half), `Negated` (advance one cent over the half-cap, prior profit one cent short, remaining profit one cent short, surplus not shown, multiple failures), and `Silent` (no advance, and all values violated). Every element is flipped in isolation from a `Holds` vector: the trigger flip gives `Silent`, each other flip gives `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model Abs. 1, Abs. 3 (consent of the Aufsichtsrat), the determination of the Jahresüberschuss or of Gewinnrücklagen, or the Satzung. Amounts are taken as given in EUR cents. The cap base `remaining_profit_cents` is an input and is not computed from the Bilanz.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
