# AktG § 48 — Verantwortlichkeit des Vorstands und des Aufsichtsrats

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 48, 90588, 91246, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>Mitglieder des Vorstands und des Aufsichtsrats, die bei der Gründung ihre Pflichten verletzen, sind der Gesellschaft zum Ersatz des daraus entstehenden Schadens als Gesamtschuldner verpflichtet; sie sind namentlich dafür verantwortlich, daß eine zur Annahme von Einzahlungen auf die Aktien bestimmte Stelle (§ 54 Abs. 3) hierzu geeignet ist, und daß die eingezahlten Beträge zur freien Verfügung des Vorstands stehen. Für die Sorgfaltspflicht und Verantwortlichkeit der Mitglieder des Vorstands und des Aufsichtsrats bei der Gründung gelten im übrigen §§ 93 und 116 mit Ausnahme von § 93 Abs. 4 Satz 3 und 4 und Abs. 6.</P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 48 Satz 1** (Haftung der Mitglieder des Vorstands und des Aufsichtsrats für Pflichtverletzungen bei der Gründung). The slice has one operative sentence; the rule is modelled on its first clause. The following parts are out of scope: the clause `sie sind namentlich dafür verantwortlich, daß …` (a separate responsibility for the Stelle and the Einzahlungen), and the cross-reference `§§ 93 und 116` with its exceptions in the last sentence. The consequence (`sind … zum Ersatz … als Gesamtschuldner verpflichtet`) is not an input element. `Holds` means that the consequence applies.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `founding_duty_breach` (trigger) | BOOL | `Mitglieder … die bei der Gründung ihre Pflichten verletzen` | `foundingDutyBreach` |
| `organ_member` | BOOL | `Mitglieder des Vorstands und des Aufsichtsrats` | `organMember` |
| `damage_caused` | BOOL | `der daraus entstehenden Schadens` | `damageCaused` |

No element is an integer: the slice states no amount, period or count. The slice does not fix a threshold for the damage, so `damage_caused` is a plain Boolean fact.

## Verdict rule

- **`Holds`:** `founding_duty_breach`, `organ_member` and `damage_caused` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but `organ_member` or `damage_caused` fails.
- **`Silent`:** `founding_duty_breach` fails. No breach during the founding is at issue, so § 48 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS48`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same breach by an organ member, with damage (`Holds`) versus without damage (`Negated`). Only `damage_caused` differs.
- `holds_requires_all_elements`: `Holds` forces the breach, the organ membership and the damage.
- `silent_requires_no_breach`: `Silent` is reached only when no founding duty breach is at issue.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/gesellschaft.json` (the company as claimant) and `seats/organmitglied.json` (the board or supervisory board member as defendant). The `organ_member` questions name both alternatives of the statute, Vorstand and Aufsichtsrat. `tests/mirror_cases.json` holds six cases: `Holds`, `Silent` (no breach, all false), `Negated` (organ membership and damage both absent), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; organ-member flip and damage flip give `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 48 Satz 1 are met in the input facts. It does not model how the breach or the damage is established, the amount of damage, causation beyond the Boolean fact, the joint and several allocation among several liable persons, or the separate responsibility clause and the cross-referenced provisions of §§ 93 and 116.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
