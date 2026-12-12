# ZPO § 94 — Kosten bei übergegangenem Anspruch

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 94, 221423, 221838, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Macht der Kläger einen auf ihn übergangenen Anspruch geltend, ohne dass er vor der Erhebung der Klage dem Beklagten den Übergang mitgeteilt und auf Verlangen nachgewiesen hat, so fallen ihm die Prozesskosten insoweit zur Last, als sie dadurch entstanden sind, dass der Beklagte durch die Unterlassung der Mitteilung oder des Nachweises veranlasst worden ist, den Anspruch zu bestreiten.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 94 Satz 1** (Kostenlast des Klägers bei Geltendmachung eines übergegangenen Anspruchs ohne vorherige Mitteilung und Nachweis). The slice contains one sentence; it is modelled as a whole. The clause `so fallen ihm die Prozesskosten insoweit zur Last, als sie ...` (the consequence, including the limitation to the costs caused by the omission) is not an input element. `Holds` means that the consequence applies. No other subsection exists in the scaffolded slice.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `plaintiff_asserts_transferred_claim` (trigger) | BOOL | `Macht der Kläger einen auf ihn übergangenen Anspruch geltend` | `claimAssertedTransferred` |
| `notice_or_proof_omitted` | BOOL | `ohne dass er vor der Erhebung der Klage dem Beklagten den Übergang mitgeteilt und auf Verlangen nachgewiesen hat` | `noticeOrProofOmitted` |
| `defendant_induced_to_contest` | BOOL | `dass der Beklagte durch die Unterlassung der Mitteilung oder des Nachweises veranlasst worden ist, den Anspruch zu bestreiten` | `defendantInducedToContest` |

No element is an integer: the slice states no amount, period or count. The cost amount is not split into an integer element; the words `insoweit` and `als sie dadurch entstanden sind` describe the consequence and are therefore not modelled as inputs.

## Verdict rule

- **`Holds`:** the trigger holds, `notice_or_proof_omitted` holds and `defendant_induced_to_contest` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the omission or the causal link fails. Example: `Negated` when notice or proof was given before filing (`factsNoticeGiven`).
- **`Silent`:** the trigger fails. The plaintiff asserts no transferred claim, so § 94 is not engaged.

The alternatives inside the omission element are covered by the seat questions: the omission may consist in not notifying the transfer before filing, or in not proving it on request (the statute's conjunction `mitgeteilt und auf Verlangen nachgewiesen`).

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS94`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same claim with the omission present and the causal link present, `Holds`, versus the same claim with notice given, `Negated`. Only `noticeOrProofOmitted` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_claim`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/party_a.json` (Kläger) and `seats/party_b.json` (Beklagter). `tests/mirror_cases.json` holds six cases: `Holds` (all conditions), `Negated` (multiple failures), `Silent` (no transferred claim, all false), one trigger flip from the `Holds` vector (`Silent`), and one isolated flip per remaining element from the `Holds` vector (`Negated`).

## Scope and limits

The verdict only states whether the conditions of § 94 Satz 1 are met in the input facts. It does not model the amount of the costs, the cost-allocation after the decision, the content of the transfer, the question whether the claim has in fact passed to the plaintiff, or how the facts are established.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
