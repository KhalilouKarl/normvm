# AktG § 77 — Geschäftsführung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 77, 156846, 157642, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Besteht der Vorstand aus mehreren Personen, so sind sämtliche Vorstandsmitglieder nur gemeinschaftlich zur Geschäftsführung befugt. Die Satzung oder die Geschäftsordnung des Vorstands kann Abweichendes bestimmen; es kann jedoch nicht bestimmt werden, daß ein oder mehrere Vorstandsmitglieder Meinungsverschiedenheiten im Vorstand gegen die Mehrheit seiner Mitglieder entscheiden.</P><P>(2) Der Vorstand kann sich eine Geschäftsordnung geben, wenn nicht die Satzung den Erlaß der Geschäftsordnung dem Aufsichtsrat übertragen hat oder der Aufsichtsrat eine Geschäftsordnung für den Vorstand erläßt. Die Satzung kann Einzelfragen der Geschäftsordnung bindend regeln. Beschlüsse des Vorstands über die Geschäftsordnung müssen einstimmig gefaßt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 77 Abs. 2** (Geschäftsordnung des Vorstands). Sentence 1 carries the right of the Vorstand to give itself rules, with the condition `wenn nicht` (no transfer of the enactment to the Aufsichtsrat and no Aufsichtsrat rules). Sentence 3 carries the unanimity requirement for resolutions on the rules. The trigger is the resolution on the rules (`Beschlüsse des Vorstands über die Geschäftsordnung`).

Out of scope: Abs. 1 (joint management and its deviations, including the prohibition in its sentence 2), and Abs. 2 sentence 2 (`Die Satzung kann Einzelfragen der Geschäftsordnung bindend regeln.`), which is a further power of the articles of association and is not modelled here.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `resolution_on_rules` (trigger) | BOOL | `Beschlüsse des Vorstands über die Geschäftsordnung` (Satz 3) | `resolutionOnRules` |
| `resolution_unanimous` | BOOL | `müssen einstimmig gefaßt werden` (Satz 3) | `resolutionUnanimous` |
| `rules_competence_withdrawn` | BOOL | `wenn nicht die Satzung den Erlaß der Geschäftsordnung dem Aufsichtsrat übertragen hat oder der Aufsichtsrat eine Geschäftsordnung für den Vorstand erläßt` (Satz 1) | `rulesCompetenceWithdrawn` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (the Vorstand `kann sich eine Geschäftsordnung geben`) is not an input element. `Holds` means that the conditions of Abs. 2 are met for the resolution.

## Verdict rule

- **`Holds`:** the trigger holds, the resolution is unanimous, and the competence to enact the rules is not withdrawn (`holds` = `all` of the trigger and `resolution_unanimous`, and `not` of `rules_competence_withdrawn`).
- **`Negated`:** the trigger holds but the resolution is not unanimous, or the competence is withdrawn (or both).
- **`Silent`:** the trigger fails. No resolution on the rules of procedure exists, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS77`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same resolution, unanimous and with competence not withdrawn, `Holds`, versus the same resolution with `resolution_unanimous` flipped to false, `Negated`. Only `resolution_unanimous` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, unanimity, and the absence of the withdrawal of competence.
- `silent_requires_no_resolution`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/party_a.json` (Vorstandsmitglied) and `seats/party_b.json` (Gesellschaft). Each seat's question for `rules_competence_withdrawn` covers both statutory alternatives (transfer by the Satzung and enactment by the Aufsichtsrat). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (two failures), `Silent` (no resolution, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the resolution was taken, the content of the articles of association, or the validity of the Geschäftsordnung beyond Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
