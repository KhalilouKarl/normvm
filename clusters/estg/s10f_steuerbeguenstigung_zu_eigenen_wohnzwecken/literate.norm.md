# EStG § 10f — Steuerbegünstigung für zu eigenen Wohnzwecken genutzte Baudenkmale und Gebäude in Sanierungsgebieten und städtebaulichen Entwicklungsbereichen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 10f, 444233, 447883, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Der Steuerpflichtige kann Aufwendungen an einem eigenen Gebäude im Kalenderjahr des Abschlusses der Baumaßnahme und in den neun folgenden Kalenderjahren jeweils bis zu 9 Prozent wie Sonderausgaben abziehen, wenn die Voraussetzungen des § 7h oder des § 7i vorliegen. <SUP class="Rec">2</SUP>Dies gilt nur, soweit er das Gebäude in dem jeweiligen Kalenderjahr zu eigenen Wohnzwecken nutzt und die Aufwendungen nicht in die Bemessungsgrundlage nach § 10e oder dem Eigenheimzulagengesetz einbezogen hat. <SUP class="Rec">3</SUP>Für Zeiträume, für die der Steuerpflichtige erhöhte Absetzungen von Aufwendungen nach § 7h oder § 7i abgezogen hat, kann er für diese Aufwendungen keine Abzugsbeträge nach Satz 1 in Anspruch nehmen. <SUP class="Rec">4</SUP>Eine Nutzung zu eigenen Wohnzwecken liegt auch vor, wenn Teile einer zu eigenen Wohnzwecken genutzten Wohnung unentgeltlich zu Wohnzwecken überlassen werden.</P><P>(2) <SUP class="Rec">1</SUP>Der Steuerpflichtige kann Erhaltungsaufwand, der an einem eigenen Gebäude entsteht und nicht zu den Betriebsausgaben oder Werbungskosten gehört, im Kalenderjahr des Abschlusses der Maßnahme und in den neun folgenden Kalenderjahren jeweils bis zu 9 Prozent wie Sonderausgaben abziehen, wenn die Voraussetzungen des § 11a Absatz 1 in Verbindung mit § 7h Absatz 2 oder des § 11b Satz 1 oder 2 in Verbindung mit § 7i Absatz 1 Satz 2 und Absatz 2 vorliegen. <SUP class="Rec">2</SUP>Dies gilt nur, soweit der Steuerpflichtige das Gebäude in dem jeweiligen Kalenderjahr zu eigenen Wohnzwecken nutzt und diese Aufwendungen nicht nach § 10e Absatz 6 oder § 10i abgezogen hat. <SUP class="Rec">3</SUP>Soweit der Steuerpflichtige das Gebäude während des Verteilungszeitraums zur Einkunftserzielung nutzt, ist der noch nicht berücksichtigte Teil des Erhaltungsaufwands im Jahr des Übergangs zur Einkunftserzielung wie Sonderausgaben abzuziehen. <SUP class="Rec">4</SUP>Absatz 1 Satz 4 ist entsprechend anzuwenden.</P><P>(3) <SUP class="Rec">1</SUP>Die Abzugsbeträge nach den Absätzen 1 und 2 kann der Steuerpflichtige nur bei einem Gebäude in Anspruch nehmen. <SUP class="Rec">2</SUP>Ehegatten, bei denen die Voraussetzungen des § 26 Absatz 1 vorliegen, können die Abzugsbeträge nach den Absätzen 1 und 2 bei insgesamt zwei Gebäuden abziehen. <SUP class="Rec">3</SUP>Gebäuden im Sinne der Absätze 1 und 2 stehen Gebäude gleich, für die Abzugsbeträge nach § 52 Absatz 21 Satz 6 in Verbindung mit § 51 Absatz 1 Nummer 2 Buchstabe x oder Buchstabe y des Einkommensteuergesetzes 1987 in der Fassung der Bekanntmachung vom 27. Februar 1987 (BGBl. I S. 657) in Anspruch genommen worden sind; Entsprechendes gilt für Abzugsbeträge nach § 52 Absatz 21 Satz 7.</P><P>(4) <SUP class="Rec">1</SUP>Sind mehrere Steuerpflichtige Eigentümer eines Gebäudes, so ist Absatz 3 mit der Maßgabe anzuwenden, dass der Anteil des Steuerpflichtigen an einem solchen Gebäude dem Gebäude gleichsteht. <SUP class="Rec">2</SUP>Erwirbt ein Miteigentümer, der für seinen Anteil bereits Abzugsbeträge nach Absatz 1 oder Absatz 2 abgezogen hat, einen Anteil an demselben Gebäude hinzu, kann er für danach von ihm durchgeführte Maßnahmen im Sinne der Absätze 1 oder 2 auch die Abzugsbeträge nach den Absätzen 1 und 2 in Anspruch nehmen, die auf den hinzuerworbenen Anteil entfallen. <SUP class="Rec">3</SUP>§ 10e Absatz 5 Satz 2 und 3 sowie Absatz 7 ist sinngemäß anzuwenden.</P><P>(5) Die Absätze 1 bis 4 sind auf Gebäudeteile, die selbständige unbewegliche Wirtschaftsgüter sind, und auf Eigentumswohnungen entsprechend anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 10f Abs. 1** (Abzug von Aufwendungen an einem eigenen Gebäude wie Sonderausgaben, wenn die Voraussetzungen des § 7h oder des § 7i vorliegen). Sentences 1 to 3 carry the conditions. Sentence 4 (deemed residential use by free-of-charge transfer of parts of a dwelling) is folded into the element `used_for_own_residence` as an alternative way of meeting the usage condition and is not a separate element.

Out of scope: Abs. 2 (Erhaltungsaufwand, own rules with § 11a and § 11b), Abs. 3 (number of buildings), Abs. 4 (co-owners) and Abs. 5 (parts of buildings and condominiums). Also out of scope: the content of § 7h, § 7i, § 10e, § 10i, § 26 and § 52 Abs. 21 of the EStG and the Eigenheimzulagengesetz, which appear only as cross-references. The consequence of Abs. 1 (the deduction of up to 9 Prozent wie Sonderausgaben in the year of completion and the nine following calendar years) is not an input element. The period is part of the consequence and is not modelled as a Boolean element. The rate of 9 Prozent is stated in the slice but is part of the consequence, not a condition, so no integer element is defined.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `expenses_on_own_building` (trigger) | BOOL | `Aufwendungen an einem eigenen Gebäude` (Satz 1) | `expensesOnOwnBuilding` |
| `requirements_7h_or_7i_met` | BOOL | `wenn die Voraussetzungen des § 7h oder des § 7i vorliegen` (Satz 1) | `requirements7hOr7iMet` |
| `used_for_own_residence` | BOOL | `nutzt ... zu eigenen Wohnzwecken` (Satz 2); `Eine Nutzung zu eigenen Wohnzwecken liegt auch vor, wenn Teile ... unentgeltlich zu Wohnzwecken überlassen werden` (Satz 4) | `usedForOwnResidence` |
| `included_in_10e_or_eigzulg_base` | BOOL | `die Aufwendungen nicht in die Bemessungsgrundlage nach § 10e oder dem Eigenheimzulagengesetz einbezogen hat` (Satz 2, negated in `holds`) | `includedInBase` |
| `erhoehte_absetzungen_taken` | BOOL | `Für Zeiträume, für die der Steuerpflichtige erhöhte Absetzungen von Aufwendungen nach § 7h oder § 7i abgezogen hat` (Satz 3, negated in `holds`) | `erhoehteAbsetzungenTaken` |

No element is an integer. The slice states the rate (9 Prozent) and the period (neun folgenden Kalenderjahren) only as parts of the consequence. The element `used_for_own_residence` refers to the calendar year (`in dem jeweiligen Kalenderjahr`) in which the deduction is claimed, and this is the year-by-year condition of Satz 2.

## Verdict rule

- **`Holds`:** the trigger holds, `requirements_7h_or_7i_met` and `used_for_own_residence` hold, `included_in_10e_or_eigzulg_base` does not hold and `erhoehte_absetzungen_taken` does not hold (`holds` = `all` of the three positive elements and `not` of the two negative elements, together with the trigger).
- **`Negated`:** the trigger holds but at least one condition fails, or the base inclusion or the prior increased depreciation is present. Example: `Negated` with the prior increased depreciation present (`factsPriorTaken`).
- **`Silent`:** the trigger fails. No expenditure on an own building exists, so § 10f Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS10f`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same building with all conditions met, `Holds`, versus the same building with increased depreciation taken for the period, `Negated`. Only `erhoehte_absetzungen_taken` differs.
- `holds_requires_all_elements`: `Holds` forces every positive condition and the absence of both negative elements.
- `silent_requires_no_expenses`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzamt.json` (Finanzamt). Each seat question covers both alternatives where the element refers to them: § 7h and § 7i (`requirements_7h_or_7i_met`, `erhoehte_absetzungen_taken`), § 10e and the Eigenheimzulagengesetz (`included_in_10e_or_eigzulg_base`), and the Satz 4 alternative of residential use (`used_for_own_residence`).

`tests/mirror_cases.json` holds nine cases: `Holds` (C1), `Negated` with several failures (C2), `Silent` with no expenditure (C3), a `Silent` case in which the other conditions are met (C4), and one isolated flip per element from the `Holds` vector: the trigger flip gives `Silent` (C5), the other four flips give `Negated` (C6 to C9). All input vectors are distinct.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, whether the building qualifies under § 7h or § 7i in detail, the amount of the deduction, the allocation among co-owners or the consequences under Abs. 2 to Abs. 5.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
