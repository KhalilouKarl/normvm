# VwVfG § 90 — Beschlussfähigkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 90, 208134, 208708, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Ausschüsse sind beschlussfähig, wenn alle Mitglieder geladen und mehr als die Hälfte, mindestens aber drei der stimmberechtigten Mitglieder anwesend sind. Beschlüsse können auch im schriftlichen Verfahren gefasst werden, wenn kein Mitglied widerspricht.</P><P>(2) Ist eine Angelegenheit wegen Beschlussunfähigkeit zurückgestellt worden und wird der Ausschuss zur Behandlung desselben Gegenstands erneut geladen, so ist er ohne Rücksicht auf die Zahl der Erschienenen beschlussfähig, wenn darauf in dieser Ladung hingewiesen worden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 90 Abs. 1 Satz 1** (Beschlussfähigkeit der Ausschüsse). The sentence reads `Ausschüsse sind beschlussfähig, wenn alle Mitglieder geladen und mehr als die Hälfte, mindestens aber drei der stimmberechtigten Mitglieder anwesend sind.` Its conditions are modelled; the consequence (`beschlussfähig`) is not an input element. `Holds` means that the quorum conditions are met.

Out of scope: Abs. 1 Satz 2 (`Beschlüsse können auch im schriftlichen Verfahren gefasst werden, wenn kein Mitglied widerspricht.`, a separate rule on written resolutions), Abs. 2 (re-convened committee after a postponed matter, `ohne Rücksicht auf die Zahl der Erschienenen`).

| Element id | Kind | Words of the slice | Lean argument |
|---|---|---|---|
| `is_committee` (trigger) | BOOL | `Ausschüsse sind beschlussfähig` (subject of the rule) | `isCommittee` |
| `all_members_summoned` | BOOL | `wenn alle Mitglieder geladen` | `allMembersSummoned` |
| `voting_members_total` | ENUM (integer, 0 to 1000) | `der stimmberechtigten Mitglieder` (the base of the half) | `votingMembersTotal` |
| `voting_members_present` | ENUM (integer, 0 to 1000) | `mehr als die Hälfte, mindestens aber drei der stimmberechtigten Mitglieder anwesend sind` | `votingMembersPresent` |

Thresholds encoded in `holds`: `mehr als die Hälfte` as `2 * voting_members_present > voting_members_total` (the factor 2 expresses `Hälfte`), and `mindestens aber drei` as `voting_members_present >= 3`. No other number is used. `ENUM` is the integer kind the protocol offers for a count of persons; the bounds 0 and 1000 are domain bounds for the counts and are not statutory thresholds.

## Verdict rule

- **`Holds`:** `is_committee` holds, `all_members_summoned` holds, `2 * voting_members_present > voting_members_total`, and `voting_members_present >= 3`.
- **`Negated`:** `is_committee` holds, but at least one of the other conditions fails.
- **`Silent`:** `is_committee` fails. The body is not a committee to which § 90 Abs. 1 applies, so the rule is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS90`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: six voting members, four present (`Holds`) versus three present (`Negated`), since `2 * 3 > 6` fails. Only `voting_members_present` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the summoning of all members, `voting_members_total < 2 * voting_members_present` and `3 <= voting_members_present`.
- `silent_requires_no_committee`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/ausschussvorsitz.json` (Ausschussvorsitz) and `seats/ausschussmitglied.json` (Ausschussmitglied). `tests/mirror_cases.json` holds nine cases: three base cases for `Holds` (including the minimum-three and half boundary), `Negated` and `Silent`, and one isolated flip per element from the `Holds` vector (`is_committee` gives `Silent`; `all_members_summoned`, `voting_members_total` and `voting_members_present` each give `Negated`).

## Scope and limits

The verdict only states whether the quorum conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how attendance is recorded, how membership is determined, or the consequences of a resolution taken without a quorum.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
