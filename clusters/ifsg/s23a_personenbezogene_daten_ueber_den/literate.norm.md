# IfSG § 23a — Personenbezogene Daten über den Impf- und Serostatus von Beschäftigten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 23a, 212543, 213255, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>Soweit es zur Erfüllung von Verpflichtungen aus § 23 Absatz 3 in Bezug auf übertragbare Krankheiten erforderlich ist, darf der Arbeitgeber personenbezogene Daten eines Beschäftigten über dessen Impf- und Serostatus verarbeiten, um über die Begründung eines Beschäftigungsverhältnisses oder über die Art und Weise einer Beschäftigung zu entscheiden. Dies gilt nicht in Bezug auf übertragbare Krankheiten, die im Rahmen einer leitliniengerechten Behandlung nach dem Stand der medizinischen Wissenschaft nicht mehr übertragen werden können. § 22 Absatz 2 des Bundesdatenschutzgesetzes gilt entsprechend. Die Bestimmungen des allgemeinen Datenschutzrechts bleiben unberührt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 23a Satz 1 and Satz 2** (Verarbeitung von Impf- und Serostatusdaten durch den Arbeitgeber). Satz 1 carries the permission and its conditions (`darf der Arbeitgeber personenbezogene Daten eines Beschäftigten über dessen Impf- und Serostatus verarbeiten`, `Soweit ... erforderlich ist`, `um über die Begründung eines Beschäftigungsverhältnisses oder über die Art und Weise einer Beschäftigung zu entscheiden`). Satz 2 (`Dies gilt nicht in Bezug auf übertragbare Krankheiten, die ... nicht mehr übertragen werden können.`) is modelled as the exception.

Out of scope: the cross-reference to § 22 Abs. 2 BDSG (`gilt entsprechend`) and the saving clause (`Die Bestimmungen des allgemeinen Datenschutzrechts bleiben unberührt.`), which appear only as references. The content of § 23 Abs. 3 is not modelled; it enters only as the Boolean `necessary_for_section23_abs3_obligations`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `employee_vaccination_serostatus_processing` (trigger) | BOOL | `personenbezogene Daten eines Beschäftigten über dessen Impf- und Serostatus verarbeiten` | `employeeVaccinationSerostatusProcessing` |
| `necessary_for_section23_abs3_obligations` | BOOL | `Soweit es zur Erfüllung von Verpflichtungen aus § 23 Absatz 3 in Bezug auf übertragbare Krankheiten erforderlich ist` | `necessaryForSection23Abs3Obligations` |
| `purpose_hiring_or_manner` | BOOL | `um über die Begründung eines Beschäftigungsverhältnisses oder über die Art und Weise einer Beschäftigung zu entscheiden` (both alternatives in one element) | `purposeHiringOrManner` |
| `disease_no_longer_transmissible_under_treatment` | BOOL | `Dies gilt nicht in Bezug auf übertragbare Krankheiten, die im Rahmen einer leitliniengerechten Behandlung nach dem Stand der medizinischen Wissenschaft nicht mehr übertragen werden können` (exception) | `diseaseNoLongerTransmissibleUnderTreatment` |

No element is an integer: the slice states no amount, period or count. The permission itself (`darf ... verarbeiten`) is the consequence and is not an input element. `Holds` means that the permission applies to the input facts.

## Verdict rule

- **`Holds`:** the trigger holds, `necessary_for_section23_abs3_obligations` and `purpose_hiring_or_manner` hold, and `disease_no_longer_transmissible_under_treatment` does not hold (`holds` = `all` of the three positive elements and `not` of the exception).
- **`Negated`:** the trigger holds but a condition fails or the exception applies. Example: `Negated` with the exception present (`factsExcluded`).
- **`Silent`:** the trigger fails. The employer does not process such data, so § 23a is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.IfsgS23a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same processing with all conditions met, `Holds`, versus the same processing with the Satz 2 exception present, `Negated`. Only `disease_no_longer_transmissible_under_treatment` differs.
- `holds_requires_all_elements`: `Holds` forces every condition and the absence of the exception.
- `silent_requires_no_processing`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/arbeitgeber.json` (Arbeitgeber) and `seats/beschaeftigter.json` (Beschäftigter). The purpose element covers both statutory alternatives (Begründung eines Beschäftigungsverhältnisses; Art und Weise einer Beschäftigung) in one seat question. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no processing, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other three give `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 23a Satz 1 and Satz 2 are met in the input facts. It does not model how the facts are established, the data-protection obligations that follow from the permission, or the content of § 23 Abs. 3 and § 22 Abs. 2 BDSG.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
