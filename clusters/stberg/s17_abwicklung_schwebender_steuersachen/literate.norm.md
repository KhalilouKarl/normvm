# StBerG § 17 — Abwicklung schwebender Steuersachen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 17, 107949, 109237, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Ist die Anerkennung als Lohnsteuerhilfeverein erloschen, zurückgenommen oder widerrufen worden, so kann die zuständige Aufsichtsbehörde auf Antrag des Vereins erlauben, dass der Verein einen Beauftragten zur Abwicklung der schwebenden Steuersachen bestellt.</P><P>(2) Der Beauftragte darf nur bestellt werden, wenn er <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">eine der in § 20 Absatz 2 bezeichneten Voraussetzungen erfüllt und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">über einen Versicherungsschutz für die Abwicklung der schwebenden Steuersachen verfügt.</LA></DD></DL></P><P>(3) Eine Erlaubnis nach Absatz 1 soll höchstens für ein Jahr erteilt werden; sie kann jederzeit widerrufen werden. Auf Antrag des Vereins kann die Erlaubnis um bis zu ein Jahr verlängert werden, wenn glaubhaft gemacht wird, dass schwebende Steuersachen noch nicht zu Ende geführt werden konnten.</P><P>(4) Dem Beauftragten obliegt es, die schwebenden Steuersachen abzuwickeln. Ihm stehen die Befugnisse nach § 4 zu. Der Beauftragte gilt für die schwebenden Steuersachen als von dem jeweiligen Mitglied des Vereins bevollmächtigt, sofern dieses nicht für die Wahrnehmung seiner Rechte in anderer Weise gesorgt hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 17 Abs. 2** (Voraussetzungen, unter denen der Beauftragte bestellt werden darf). Its first sentence sets out the two conditions of the rule: `Der Beauftragte darf nur bestellt werden, wenn er` with Nr. 1 (`eine der in § 20 Absatz 2 bezeichneten Voraussetzungen erfüllt und`) and Nr. 2 (`über einen Versicherungsschutz für die Abwicklung der schwebenden Steuersachen verfügt.`).

Out of scope: Abs. 1 (Erlaubnis der Aufsichtsbehörde auf Antrag, Anerkennung erloschen, zurückgenommen oder widerrufen), Abs. 3 (Dauer und Verlängerung der Erlaubnis), Abs. 4 (Aufgaben und Befugnisse des Beauftragten). The statutory cross-references `§ 20 Absatz 2` and `§ 4` appear only as references; the content of § 20 Abs. 2 is not modelled, and only the Boolean `meets_20_abs2_requirement` stands for the reference in Nr. 1.

The slice states no amount, period or count for this subsection, so no integer element is used.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `appointment_in_question` (trigger) | BOOL | `Der Beauftragte darf nur bestellt werden, wenn er` (the appointment of a Beauftragter under Abs. 1 is under review) | `appointmentInQuestion` |
| `meets_20_abs2_requirement` | BOOL | `eine der in § 20 Absatz 2 bezeichneten Voraussetzungen erfüllt` (Nr. 1) | `meets20Abs2Requirement` |
| `has_insurance_cover` | BOOL | `über einen Versicherungsschutz für die Abwicklung der schwebenden Steuersachen verfügt` (Nr. 2) | `hasInsuranceCover` |

The consequence (`darf ... bestellt werden`) is not an input element. `Holds` means that the conditions of Abs. 2 are met for an appointment under review.

## Verdict rule

- **`Holds`:** the trigger holds, `meets_20_abs2_requirement` holds and `has_insurance_cover` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of Nr. 1 or Nr. 2 fails.
- **`Silent`:** the trigger fails. No appointment is under review, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS17`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same appointment with both conditions met, `Holds`, versus the same appointment without the insurance cover, `Negated`. Only `has_insurance_cover` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions.
- `silent_requires_no_appointment`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/aufsichtsbehoerde.json` (zuständige Aufsichtsbehörde) and `seats/verein.json` (Lohnsteuerhilfeverein). Each seat question covers the full wording of its element, including both alternatives of Nr. 1 (`eine der`) through the phrase `eine der in § 20 Absatz 2 bezeichneten Voraussetzungen`.

`tests/mirror_cases.json` holds six cases: `Holds` (all conditions met), `Negated` (both Nr. 1 and Nr. 2 fail), `Silent` (no appointment, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, each condition flip gives `Negated`). The six input vectors are distinct.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met by the input facts. It does not model the licensing decision under Abs. 1, the duration of an Erlaubnis under Abs. 3, the powers of the Beauftragten under Abs. 4, or the content of § 20 Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
