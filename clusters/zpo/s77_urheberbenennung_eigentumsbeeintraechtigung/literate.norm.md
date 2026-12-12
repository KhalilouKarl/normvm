# ZPO § 77 — Urheberbenennung bei Eigentumsbeeinträchtigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 77, 197740, 198200, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Ist von dem Eigentümer einer Sache oder von demjenigen, dem ein Recht an einer Sache zusteht, wegen einer Beeinträchtigung des Eigentums oder seines Rechts Klage auf Beseitigung der Beeinträchtigung oder auf Unterlassung weiterer Beeinträchtigungen erhoben, so sind die Vorschriften des § 76 entsprechend anzuwenden, sofern der Beklagte die Beeinträchtigung in Ausübung des Rechtes eines Dritten vorgenommen zu haben behauptet.</P></Content>
```

## Tatbestand → elements

Modelled sentence: the single sentence of § 77 (it has no further subsections). Its consequence (`so sind die Vorschriften des § 76 entsprechend anzuwenden`) is not an input element; `Holds` means that the consequence applies. The cross-reference to § 76 is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `removal_or_injunction_claim` (trigger) | BOOL | `Klage auf Beseitigung der Beeinträchtigung oder auf Unterlassung weiterer Beeinträchtigungen erhoben` | `removalOrInjunctionClaim` |
| `claimant_owner_or_rightholder` | BOOL | `von dem Eigentümer einer Sache oder von demjenigen, dem ein Recht an einer Sache zusteht` | `claimantOwnerOrRightholder` |
| `defendant_claims_third_party_right` | BOOL | `sofern der Beklagte die Beeinträchtigung in Ausübung des Rechtes eines Dritten vorgenommen zu haben behauptet` | `defendantClaimsThirdPartyRight` |

The claimant element covers both alternatives of the slice (owner, or holder of a right in a thing); the seats ask about both. The impairment (`wegen einer Beeinträchtigung des Eigentums oder seines Rechts`) is presupposed by the claim and is not a separate element. No element is an integer: the slice states no amount, period or count.

## Verdict rule

- **`Holds`:** the trigger holds, `claimant_owner_or_rightholder` holds and `defendant_claims_third_party_right` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the claimant condition or the third-party assertion fails.
- **`Silent`:** the trigger fails. No removal or injunction claim has been filed, so § 77 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS77`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the claim with both conditions met, `Holds`, versus the same claim with the claimant condition absent, `Negated`; and with the third-party assertion absent, `Negated`.
- `holds_requires_all_elements`: `Holds` forces the claim and both conditions.
- `silent_requires_no_claim`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds seven cases: `Holds`, two `Negated` base cases, two `Silent` base cases, and one isolated flip per element from the `Holds` vector (claimant flip gives `Negated`, assertion flip gives `Negated`, trigger flip gives `Silent`).

## Scope and limits

The verdict only states whether the conditions of § 77 are met in the input facts. It does not model how the facts are established, whether the defendant's assertion is true, or the content of the § 76 procedure that applies by reference.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
