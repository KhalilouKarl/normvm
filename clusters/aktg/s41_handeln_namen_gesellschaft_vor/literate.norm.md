# AktG § 41 — Handeln im Namen der Gesellschaft vor der Eintragung. Verbotene Aktienausgabe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 41, 82927, 84147, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Vor der Eintragung in das Handelsregister besteht die Aktiengesellschaft als solche nicht. Wer vor der Eintragung der Gesellschaft in ihrem Namen handelt, haftet persönlich; handeln mehrere, so haften sie als Gesamtschuldner.</P><P>(2) Übernimmt die Gesellschaft eine vor ihrer Eintragung in ihrem Namen eingegangene Verpflichtung durch Vertrag mit dem Schuldner in der Weise, daß sie an die Stelle des bisherigen Schuldners tritt, so bedarf es zur Wirksamkeit der Schuldübernahme der Zustimmung des Gläubigers nicht, wenn die Schuldübernahme binnen drei Monaten nach der Eintragung der Gesellschaft vereinbart und dem Gläubiger von der Gesellschaft oder dem Schuldner mitgeteilt wird.</P><P>(3) Verpflichtungen aus nicht in der Satzung festgesetzten Verträgen über Sondervorteile, Gründungsaufwand, Sacheinlagen oder Sachübernahmen kann die Gesellschaft nicht übernehmen.</P><P>(4) Vor der Eintragung der Gesellschaft können Anteilsrechte nicht übertragen, Aktien oder Zwischenscheine nicht ausgegeben werden. Die vorher ausgegebenen Aktien oder Zwischenscheine sind nichtig. Für den Schaden aus der Ausgabe sind die Ausgeber den Inhabern als Gesamtschuldner verantwortlich.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 41 Abs. 2 Satz 1** (Übernahme einer vor der Eintragung eingegangenen Verpflichtung durch die Gesellschaft mit Wirkung ohne Gläubigerzustimmung). The slice states its conditions in one sentence. The consequence (`bedarf es ... der Zustimmung des Gläubigers nicht`) is not an input element.

Out of scope: Abs. 1 (personal liability of the acting person, one condition only), Abs. 3 (Verpflichtungen aus nicht in der Satzung festgesetzten Verträgen), and Abs. 4 (Verbot der Anteilsrechtsübertragung und Aktienausgabe vor Eintragung, including the nullity and damages consequences). The phrase `eine vor ihrer Eintragung in ihrem Namen eingegangene Verpflichtung` is the object of the trigger and is not a separate element.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `takeover_by_contract` | BOOL | `Übernimmt die Gesellschaft eine vor ihrer Eintragung in ihrem Namen eingegangene Verpflichtung durch Vertrag mit dem Schuldner in der Weise, daß sie an die Stelle des bisherigen Schuldners tritt` | trigger |
| `agreed_within_three_months` | BOOL | `wenn die Schuldübernahme binnen drei Monaten nach der Eintragung der Gesellschaft vereinbart` | condition (period in months stated as a Boolean, per the protocol) |
| `creditor_notified` | BOOL | `und dem Gläubiger von der Gesellschaft oder dem Schuldner mitgeteilt wird` | condition (the alternatives "Gesellschaft" or "Schuldner" are both covered by this one element) |

No element is an integer: the slice gives the period as "drei Monaten", which is modelled as the Boolean `agreed_within_three_months`, not as a day count.

## Verdict rule

- **`Holds`:** `takeover_by_contract` holds, `agreed_within_three_months` holds and `creditor_notified` holds. `holds` = `all` of the three elements.
- **`Negated`:** the trigger holds but the period or the notification condition fails. Example: `Negated` when the agreement falls outside the three months (`factsLate`).
- **`Silent`:** the trigger fails. No takeover by contract occurs, so Abs. 2 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS41`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same takeover notified to the creditor, with the agreement inside the three-month period (`Holds`) versus outside it (`Negated`). Only `agreed_within_three_months` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger.json` (Gläubiger) and `seats/gesellschaft.json` (Gesellschaft). The seat question for `creditor_notified` names both alternatives of the statute (Gesellschaft or Schuldner). `tests/mirror_cases.json` holds six distinct input vectors: `Holds`, three `Negated` cases (late agreement, missing notice, both), and two `Silent` cases. The isolated flips from the `Holds` vector are `AKTG41-C5` (trigger flipped, `Silent`), `AKTG41-C2` (agreement flipped, `Negated`) and `AKTG41-C3` (notice flipped, `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts. It does not model when the three-month period starts or ends in calendar terms, what counts as a valid contract, the form of the notice, or the status of the obligation before registration.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
