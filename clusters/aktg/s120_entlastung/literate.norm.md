# AktG § 120 — Entlastung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 120, 263366, 264230, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Hauptversammlung beschließt alljährlich in den ersten acht Monaten des Geschäftsjahrs über die Entlastung der Mitglieder des Vorstands und über die Entlastung der Mitglieder des Aufsichtsrats. Über die Entlastung eines einzelnen Mitglieds ist gesondert abzustimmen, wenn die Hauptversammlung es beschließt oder eine Minderheit es verlangt, deren Anteile zusammen den zehnten Teil des Grundkapitals oder den anteiligen Betrag von einer Million Euro erreichen.</P><P>(2) Durch die Entlastung billigt die Hauptversammlung die Verwaltung der Gesellschaft durch die Mitglieder des Vorstands und des Aufsichtsrats. Die Entlastung enthält keinen Verzicht auf Ersatzansprüche.</P><P>(3) Die Verhandlung über die Entlastung soll mit der Verhandlung über die Verwendung des Bilanzgewinns verbunden werden.</P><P>(4) (weggefallen)</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 120 Abs. 1 Satz 2** (gesonderte Abstimmung über die Entlastung eines einzelnen Mitglieds). The sentence `Über die Entlastung eines einzelnen Mitglieds ist gesondert abzustimmen, wenn die Hauptversammlung es beschließt oder eine Minderheit es verlangt, deren Anteile zusammen den zehnten Teil des Grundkapitals oder den anteiligen Betrag von einer Million Euro erreichen.` carries the conditions. Out of scope: Abs. 1 Satz 1 (annual discharge vote in the first eight months, and the discharge of the Vorstand and the Aufsichtsrat), Abs. 2 (meaning of the discharge and the waiver of claims), Abs. 3 (linking with the vote on the Bilanzgewinn), and Abs. 4 (weggefallen).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `single_member_discharge` (trigger) | BOOL | `Über die Entlastung eines einzelnen Mitglieds` | `singleMemberDischarge` |
| `hv_orders_separate_vote` | BOOL | `wenn die Hauptversammlung es beschließt` | `hvOrdersSeparateVote` |
| `minority_demands_separate_vote` | BOOL | `oder eine Minderheit es verlangt, deren Anteile zusammen den zehnten Teil des Grundkapitals oder den anteiligen Betrag von einer Million Euro erreichen` | `minorityDemandsSeparateVote` |

No element is an integer. The slice states the thresholds (one tenth of the Grundkapital, one million euros), but the first is a share of a capital amount that the slice does not give, and the two are alternatives. Both are therefore kept as one qualitative Boolean, `minority_demands_separate_vote`, rather than inventing a numeric comparison. The consequence (`ist gesondert abzustimmen`) is not an input element. `Holds` means that the separate vote applies.

## Verdict rule

- **`Holds`:** `single_member_discharge` holds and at least one of `hv_orders_separate_vote` and `minority_demands_separate_vote` holds (`holds` = `all` of the trigger and `any` of the two alternatives).
- **`Negated`:** the trigger holds but neither alternative holds. The discharge is not voted on separately under Satz 2 (example: `factsNegated`).
- **`Silent`:** the trigger fails. No single-member discharge is at issue, so Satz 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS120`):
- `silent_witness`, `negated_witness`, `holds_witness`, `minority_holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same single-member discharge with the general-meeting alternative present (`Holds`, `factsHolds`) versus absent (`Negated`, `factsNegated`). Only `hv_orders_separate_vote` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_minority_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/minderheitsaktionaer.json` (Minderheitsaktionär) and `seats/gesellschaft.json` (Gesellschaft). Each seat asks about both statutory alternatives. `tests/mirror_cases.json` holds six cases: `Holds` through the general-meeting alternative, `Holds` through the minority alternative, `Holds` with both, `Negated` with neither alternative, `Silent` with no single-member discharge, and the trigger flip from the `Holds` vector (`Silent`). Flipping either alternative alone from its `Holds` vector gives the same input vector (trigger present, both alternatives absent), so one case (`AKTG120-C4`) serves as the isolated flip for both alternatives and is not duplicated.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 2 are met in the input facts. It does not model the share holdings, the Grundkapital, how the facts are established, or the procedure of the general meeting.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
