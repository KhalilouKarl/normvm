# EStG § 42f — Lohnsteuer-Außenprüfung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 42f, 942615, 943968, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) Für die Außenprüfung der Einbehaltung oder Übernahme und Abführung der Lohnsteuer ist das Betriebsstättenfinanzamt zuständig.</P><P>(2) <SUP class="Rec">1</SUP>Für die Mitwirkungspflicht des Arbeitgebers bei der Außenprüfung gilt § 200 der Abgabenordnung. <SUP class="Rec">2</SUP>Darüber hinaus haben die Arbeitnehmer des Arbeitgebers dem mit der Prüfung Beauftragten jede gewünschte Auskunft über Art und Höhe ihrer Einnahmen zu geben und auf Verlangen die etwa in ihrem Besitz befindlichen Bescheinigungen für den Lohnsteuerabzug sowie die Belege über bereits entrichtete Lohnsteuer vorzulegen. <SUP class="Rec">3</SUP>Dies gilt auch für Personen, bei denen es streitig ist, ob sie Arbeitnehmer des Arbeitgebers sind oder waren.</P><P>(3) <SUP class="Rec">1</SUP>In den Fällen des § 38 Absatz 3a ist für die Außenprüfung das Betriebsstättenfinanzamt des Dritten zuständig; § 195 Satz 2 der Abgabenordnung bleibt unberührt. <SUP class="Rec">2</SUP>Die Außenprüfung ist auch beim Arbeitgeber zulässig; dessen Mitwirkungspflichten bleiben neben den Pflichten des Dritten bestehen.</P><P>(4) Auf Verlangen des Arbeitgebers können die Außenprüfung und die Prüfungen durch die Träger der Rentenversicherung (§ 28p des Vierten Buches Sozialgesetzbuch) zur gleichen Zeit durchgeführt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 42f Abs. 2 Satz 2 und 3** (Auskunftspflicht der Arbeitnehmer des Arbeitgebers gegenüber dem mit der Prüfung Beauftragten bei der Lohnsteuer-Außenprüfung). Satz 2 carries the rule (`haben die Arbeitnehmer des Arbeitgebers dem mit der Prüfung Beauftragten jede gewünschte Auskunft über Art und Höhe ihrer Einnahmen zu geben`). Satz 3 (`Dies gilt auch für Personen, bei denen es streitig ist, ob sie Arbeitnehmer des Arbeitgebers sind oder waren.`) extends the rule to disputed persons and is merged into one element with Satz 2.

Out of scope: Abs. 1 (Zuständigkeit des Betriebsstättenfinanzamts), Abs. 2 Satz 1 (Verweis auf § 200 AO), the Vorlage duty for Bescheinigungen and Belege in Abs. 2 Satz 2 (second duty in the same sentence, not modelled), Abs. 3 (Betriebsstättenfinanzamt des Dritten, Außenprüfung beim Arbeitgeber) and Abs. 4 (gleichzeitige Prüfung durch Rentenversicherungsträger).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `lohnsteuer_audit_by_authorised_person` (trigger) | BOOL | `Außenprüfung` with `dem mit der Prüfung Beauftragten` (Abs. 2 Satz 2) | `auditByAuthorisedPerson` |
| `person_is_or_disputed_employee` | BOOL | `die Arbeitnehmer des Arbeitgebers` (Satz 2) or `Personen, bei denen es streitig ist, ob sie Arbeitnehmer des Arbeitgebers sind oder waren` (Satz 3) | `personIsOrDisputedEmployee` |
| `requested_info_concerns_income` | BOOL | `jede gewünschte Auskunft über Art und Höhe ihrer Einnahmen` (Satz 2) | `requestedInfoConcernsIncome` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`haben ... zu geben`) is not an input element. `Holds` means that the conditions of Satz 2 and 3 are met for the person and the requested information.

## Verdict rule

- **`Holds`:** the trigger holds, `person_is_or_disputed_employee` holds and `requested_info_concerns_income` holds.
- **`Negated`:** the trigger holds but the person condition or the income-information condition fails.
- **`Silent`:** the trigger fails. No audit is carried out by the person authorised to conduct it, so Abs. 2 Satz 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS42f`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same audit with the person condition satisfied (`Holds`) versus the same audit with the person not an employee and the status not disputed (`Negated`). Only `personIsOrDisputedEmployee` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both positive conditions.
- `silent_requires_no_audit`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/finanzamt.json` (Finanzamt, Prüfer) and `seats/arbeitgeber.json` (Arbeitgeber). Each seat question for the person condition covers both the employee alternative (Satz 2) and the disputed-status alternative (Satz 3, including `sind oder waren`).

`tests/mirror_cases.json` holds six distinct vectors: `Holds`, `Negated` (employee condition missing), `Negated` (income condition missing), `Negated` (both missing), `Silent` (trigger false with the other conditions true) and `Silent` (all false). Each single-element flip from the `Holds` vector is covered: the trigger flip gives `Silent`, the employee flip and the income flip give `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 2 und 3 are met in the input facts. It does not model how an employee's status is established, what information is in fact requested, the content of the information given, the separate Vorlage duty for Bescheinigungen and Belege, or any consequence under the Abgabenordnung.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
