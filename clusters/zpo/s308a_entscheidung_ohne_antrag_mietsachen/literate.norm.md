# ZPO § 308a — Entscheidung ohne Antrag in Mietsachen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 308a, 450008, 450618, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Erachtet das Gericht in einer Streitigkeit zwischen dem Vermieter und dem Mieter oder dem Mieter und dem Untermieter wegen Räumung von Wohnraum den Räumungsanspruch für unbegründet, weil der Mieter nach den §§ 574 bis 574b des Bürgerlichen Gesetzbuchs eine Fortsetzung des Mietverhältnisses verlangen kann, so hat es in dem Urteil auch ohne Antrag auszusprechen, für welche Dauer und unter welchen Änderungen der Vertragsbedingungen das Mietverhältnis fortgesetzt wird. Vor dem Ausspruch sind die Parteien zu hören.</P><P>(2) Der Ausspruch ist selbständig anfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 308a Abs. 1 Satz 1** (Erachtet das Gericht in einer Streitigkeit … den Räumungsanspruch für unbegründet, weil der Mieter … eine Fortsetzung des Mietverhältnisses verlangen kann). The other parts are out of scope: the consequence in the same sentence (`so hat es in dem Urteil auch ohne Antrag auszusprechen, für welche Dauer und unter welchen Änderungen der Vertragsbedingungen das Mietverhältnis fortgesetzt wird`) is not an input element, and the hearing requirement (`Vor dem Ausspruch sind die Parteien zu hören.`) belongs to the procedure of that consequence. Abs. 2 (`Der Ausspruch ist selbständig anfechtbar.`) is out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `eviction_dispute_residential` (trigger) | BOOL | `in einer Streitigkeit zwischen dem Vermieter und dem Mieter oder dem Mieter und dem Untermieter wegen Räumung von Wohnraum` | `evictionDisputeResidential` |
| `eviction_claim_unfounded` | BOOL | `Erachtet das Gericht … den Räumungsanspruch für unbegründet` | `evictionClaimUnfounded` |
| `tenant_continuation_claim` | BOOL | `weil der Mieter nach den §§ 574 bis 574b des Bürgerlichen Gesetzbuchs eine Fortsetzung des Mietverhältnisses verlangen kann` | `tenantContinuationClaim` |

No element is an integer: the modelled sentence states no period, amount or count as a condition. The consequence (`auszusprechen`) is not an input element. `Holds` means that the conditions of Satz 1 are met and the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds, `eviction_claim_unfounded` holds and `tenant_continuation_claim` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the claim is not considered unfounded, or the tenant cannot demand continuation (or both).
- **`Silent`:** the trigger fails. The dispute is not an eviction dispute over residential premises between the named parties, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS308a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same eviction dispute with all conditions met, `Holds`, versus the same dispute without the tenant's continuation claim, `Negated`. Only `tenant_continuation_claim` differs.
- `holds_requires_all_elements`: `Holds` forces every condition of Satz 1.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/vermieter.json` (Vermieter) and `seats/mieter.json` (Mieter). The trigger seat questions name both alternatives of the trigger (landlord and tenant, and tenant and subtenant). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (claim founded), `Negated` (no continuation claim), `Silent` (trigger absent), `Negated` (multiple failures) and `Silent` (all false). Every element is covered by an isolated flip from the `Holds` vector: the claim flip gives `Negated`, the continuation flip gives `Negated`, and the trigger flip gives `Silent`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, how the court weighs the claim, the duration or the changed contract terms of a continued tenancy, the hearing of the parties, or the appealability under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
