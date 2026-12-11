# ZPO § 54 — Besondere Ermächtigung zu Prozesshandlungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 54, 179449, 179785, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Einzelne Prozesshandlungen, zu denen nach den Vorschriften des bürgerlichen Rechts eine besondere Ermächtigung erforderlich ist, sind ohne sie gültig, wenn die Ermächtigung zur Prozessführung im Allgemeinen erteilt oder die Prozessführung auch ohne eine solche Ermächtigung im Allgemeinen statthaft ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 54** (single sentence, no Absatz). The whole sentence is modelled: its trigger (`Einzelne Prozesshandlungen, zu denen … eine besondere Ermächtigung erforderlich ist`) and its two alternatives joined by `oder` (`die Ermächtigung zur Prozessführung im Allgemeinen erteilt` or `die Prozessführung auch ohne eine solche Ermächtigung im Allgemeinen statthaft ist`). The consequence (`sind ohne sie gültig`) is not an input element; `Holds` means that the consequence applies.

Out of scope: the content of the civil-law provisions (`nach den Vorschriften des bürgerlichen Rechts`) that determine whether a special authorization is required. They enter only as the Boolean `special_authorization_required`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `special_authorization_required` (trigger) | BOOL | `Einzelne Prozesshandlungen, zu denen nach den Vorschriften des bürgerlichen Rechts eine besondere Ermächtigung erforderlich ist` | `specialAuthorizationRequired` |
| `general_authorization_granted` | BOOL | `die Ermächtigung zur Prozessführung im Allgemeinen erteilt` | `generalAuthorizationGranted` |
| `general_permission_without_authorization` | BOOL | `die Prozessführung auch ohne eine solche Ermächtigung im Allgemeinen statthaft ist` | `generallyPermittedWithoutAuthorization` |

No element is an integer: the slice states no amount, period or count.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of the two alternatives holds (`holds` = `all` of the trigger and `any` of `general_authorization_granted` and `general_permission_without_authorization`).
- **`Negated`:** the trigger holds but neither alternative holds.
- **`Silent`:** the trigger fails. No special authorization is required, so § 54 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS54`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds vector with the general authorization granted, versus the same act with neither alternative present (Negated). Only `general_authorization_granted` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/prozesshandelnde_partei.json` (the party performing the procedural act) and `seats/prozessgegner.json` (the opposing party). Each seat asks about the trigger and both alternatives of the norm.

`tests/mirror_cases.json` holds seven cases:
- Holds via the general authorization (C1), Holds with both alternatives (C2), Holds via the general permission only (C3).
- Negated with neither alternative (C4). This vector is the isolated flip of `general_authorization_granted` from C1 and of `general_permission_without_authorization` from C3; both flips yield the same input, so one case carries both.
- Silent with no trigger (C5), and one isolated trigger flip from C1 (C6) and from C3 (C7).

## Scope and limits

The verdict only states whether the conditions of § 54 are met in the input facts. It does not decide whether a given procedural act requires a special authorization under the civil-law provisions, whether an authorization was in fact granted, or the consequences of a finding of validity or invalidity in a specific proceeding.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
