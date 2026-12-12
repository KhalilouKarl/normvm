# FamFG § 248 — Einstweilige Anordnung bei Feststellung der Vaterschaft

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 248, 421415, 422630, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Ein Antrag auf Erlass einer einstweiligen Anordnung, durch den ein Mann auf Zahlung von Unterhalt für ein Kind oder dessen Mutter in Anspruch genommen wird, ist, wenn die Vaterschaft des Mannes nach § 1592 Nr. 1 und 2 oder § 1593 des Bürgerlichen Gesetzbuchs nicht besteht, nur zulässig, wenn ein Verfahren auf Feststellung der Vaterschaft nach § 1600d des Bürgerlichen Gesetzbuchs anhängig ist.</P><P>(2) Im Fall des Absatzes 1 ist das Gericht zuständig, bei dem das Verfahren auf Feststellung der Vaterschaft im ersten Rechtszug anhängig ist; während der Anhängigkeit beim Beschwerdegericht ist dieses zuständig.</P><P>(3) § 1600d Abs. 2 und 3 des Bürgerlichen Gesetzbuchs gilt entsprechend.</P><P>(4) Das Gericht kann auch anordnen, dass der Mann für den Unterhalt Sicherheit in bestimmter Höhe zu leisten hat.</P><P>(5) Die einstweilige Anordnung tritt auch außer Kraft, wenn der Antrag auf Feststellung der Vaterschaft zurückgenommen oder rechtskräftig zurückgewiesen worden ist. In diesem Fall hat derjenige, der die einstweilige Anordnung erwirkt hat, dem Mann den Schaden zu ersetzen, der ihm aus der Vollziehung der einstweiligen Anordnung entstanden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 248 Abs. 1** (Zulässigkeit eines Antrags auf Erlass einer einstweiligen Anordnung, durch den ein Mann auf Zahlung von Unterhalt in Anspruch genommen wird). The sentence of Abs. 1 is the only rule modelled. Abs. 1 carries the conditions of the rule: the application is admissible only if the paternity conditions are met (`nur zulässig, wenn ... anhängig ist`). Abs. 2 (Zuständigkeit), Abs. 3 (Verweis auf § 1600d Abs. 2 und 3 BGB), Abs. 4 (Sicherheitsleistung) and Abs. 5 (Außerkrafttreten und Schadensersatz) are out of scope. The cross-references to §§ 1592, 1593 and 1600d BGB enter only as the Boolean facts below and their content is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `maintenance_claim_against_man` (trigger) | BOOL | `Ein Antrag auf Erlass einer einstweiligen Anordnung, durch den ein Mann auf Zahlung von Unterhalt für ein Kind oder dessen Mutter in Anspruch genommen wird` | `maintenanceClaimAgainstMan` |
| `paternity_not_established` | BOOL | `wenn die Vaterschaft des Mannes nach § 1592 Nr. 1 und 2 oder § 1593 des Bürgerlichen Gesetzbuchs nicht besteht` | `paternityNotEstablished` |
| `paternity_proceeding_pending` | BOOL | `wenn ein Verfahren auf Feststellung der Vaterschaft nach § 1600d des Bürgerlichen Gesetzbuchs anhängig ist` | `paternityProceedingPending` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`nur zulässig`) is not an input element. `Holds` means that the admissibility requirement of Abs. 1 is met.

## Verdict rule

- **`Holds`:** the trigger holds and either `paternity_not_established` does not hold (the paternity is not absent under the cited provisions) or `paternity_proceeding_pending` holds. The holds block is `any` of `not paternity_not_established` and `paternity_proceeding_pending`.
- **`Negated`:** the trigger holds, `paternity_not_established` holds and `paternity_proceeding_pending` does not hold. Example: `factsNegated`.
- **`Silent`:** the trigger fails. The application does not claim maintenance from a man, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS248`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same claim with paternity absent, `Negated` without a pending proceeding, and `Holds` with a pending proceeding. Only `paternity_proceeding_pending` differs.
- `paternity_boundary_witness`: the same claim without a pending proceeding, `Negated` with paternity absent and `Holds` with paternity established. Only `paternity_not_established` differs.
- `holds_requires_admissibility`: `Holds` forces the trigger and the admissibility alternative.
- `silent_requires_no_claim`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller, the child or the mother) and `seats/antragsgegner_mann.json` (Antragsgegner, the man). `tests/mirror_cases.json` holds seven cases: `Holds` (both alternatives of the admissibility rule), `Negated` (paternity absent, no proceeding), and `Silent` (no claim against a man, with each remaining flag varied). Isolated flips: the trigger flip from the `Holds` vectors gives `Silent`, the paternity flip gives `Holds` or `Negated` as the disjunction requires, and the pending flip from the `Holds` vector gives `Negated`.

## Scope and limits

The verdict only states whether the admissibility condition of Abs. 1 is met in the input facts. It does not model how the facts are established, the court's jurisdiction under Abs. 2, the security order under Abs. 4, or the expiry and damages rule under Abs. 5.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
