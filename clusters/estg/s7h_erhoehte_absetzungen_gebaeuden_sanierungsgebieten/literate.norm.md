# EStG § 7h — Erhöhte Absetzungen bei Gebäuden in Sanierungsgebieten und städtebaulichen Entwicklungsbereichen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 7h, 333877, 336997, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Bei einem im Inland belegenen Gebäude in einem förmlich festgelegten Sanierungsgebiet oder städtebaulichen Entwicklungsbereich kann der Steuerpflichtige abweichend von § 7 Absatz 4 bis 5a im Jahr der Herstellung und in den folgenden sieben Jahren jeweils bis zu 9 Prozent und in den folgenden vier Jahren jeweils bis zu 7 Prozent der Herstellungskosten für Modernisierungs- und Instandsetzungsmaßnahmen im Sinne des § 177 des Baugesetzbuchs absetzen. <SUP class="Rec">2</SUP>Satz 1 ist entsprechend anzuwenden auf Herstellungskosten für Maßnahmen, die der Erhaltung, Erneuerung und funktionsgerechten Verwendung eines Gebäudes im Sinne des Satzes 1 dienen, das wegen seiner geschichtlichen, künstlerischen oder städtebaulichen Bedeutung erhalten bleiben soll, und zu deren Durchführung sich der Eigentümer neben bestimmten Modernisierungsmaßnahmen gegenüber der Gemeinde verpflichtet hat. <SUP class="Rec">3</SUP>Der Steuerpflichtige kann die erhöhten Absetzungen im Jahr des Abschlusses der Maßnahme und in den folgenden elf Jahren auch für Anschaffungskosten in Anspruch nehmen, die auf Maßnahmen im Sinne der Sätze 1 und 2 entfallen, soweit diese nach dem rechtswirksamen Abschluss eines obligatorischen Erwerbsvertrags oder eines gleichstehenden Rechtsakts durchgeführt worden sind. <SUP class="Rec">4</SUP>Die erhöhten Absetzungen können nur in Anspruch genommen werden, soweit die Herstellungs- oder Anschaffungskosten durch Zuschüsse aus Sanierungs- oder Entwicklungsförderungsmitteln nicht gedeckt sind. <SUP class="Rec">5</SUP>Nach Ablauf des Begünstigungszeitraums ist ein Restwert den Herstellungs- oder Anschaffungskosten des Gebäudes oder dem an deren Stelle tretenden Wert hinzuzurechnen; die weiteren Absetzungen für Abnutzung sind einheitlich für das gesamte Gebäude nach dem sich hiernach ergebenden Betrag und dem für das Gebäude maßgebenden Prozentsatz zu bemessen.</P><P>(1a) <SUP class="Rec">1</SUP>Absatz 1 ist nicht anzuwenden, sofern Maßnahmen zur Herstellung eines neuen Gebäudes führen. <SUP class="Rec">2</SUP>Die Prüfung, ob Maßnahmen zur Herstellung eines neuen Gebäudes führen, obliegt der Finanzbehörde.</P><P>(2) <SUP class="Rec">1</SUP>Der Steuerpflichtige kann die erhöhten Absetzungen nur in Anspruch nehmen, wenn er durch eine nicht offensichtlich rechtswidrige Bescheinigung der zuständigen Gemeindebehörde die Voraussetzungen des Absatzes 1 für das Gebäude und die Maßnahmen nachweist; die Bescheinigung hat die Höhe der Aufwendungen für die Maßnahmen nach Absatz 1 Satz 1 und 2 zu enthalten. <SUP class="Rec">2</SUP>Sind ihm Zuschüsse aus Sanierungs- oder Entwicklungsförderungsmitteln gewährt worden, so hat die Bescheinigung auch deren Höhe zu enthalten; werden ihm solche Zuschüsse nach Ausstellung der Bescheinigung gewährt, so ist diese entsprechend zu ändern.</P><P>(3) Die Absätze 1 bis 2 sind auf Gebäudeteile, die selbständige unbewegliche Wirtschaftsgüter sind, sowie auf Eigentumswohnungen und auf im Teileigentum stehende Räume entsprechend anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 7h Abs. 1 Satz 1** (erhöhte Absetzungen für Modernisierungs- und Instandsetzungsmaßnahmen an einem Gebäude in einem förmlich festgelegten Sanierungsgebiet oder städtebaulichen Entwicklungsbereich). The exception in **Abs. 1a Satz 1** (`Absatz 1 ist nicht anzuwenden, sofern Maßnahmen zur Herstellung eines neuen Gebäudes führen.`) is modelled as a further Boolean element, because it switches off Abs. 1 for the case at hand.

Out of scope: Satz 2 (extension to maintenance of listed buildings), Satz 3 (acquisition costs and eleven-year period), Satz 4 (subsidy coverage: the deduction is limited to the amount not covered by subsidies, which is a partial amount and is not reduced to a Boolean here), Satz 5 (residual value), Abs. 1a Satz 2 (competence of the tax authority), Abs. 2 (certificate of the municipality), and Abs. 3 (application to parts of buildings and condominiums). The rates (9 Prozent, 7 Prozent) and the periods (sieben Jahre, vier Jahre) describe the amount and duration of the deduction (the consequence), not a condition, and are therefore not modelled as elements. No integer element is used for this reason.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `in_designated_area` (trigger) | BOOL | `Bei einem im Inland belegenen Gebäude in einem förmlich festgelegten Sanierungsgebiet oder städtebaulichen Entwicklungsbereich` (Satz 1) | `inDesignatedArea` |
| `modernisation_or_repair_measures` | BOOL | `Herstellungskosten für Modernisierungs- und Instandsetzungsmaßnahmen im Sinne des § 177 des Baugesetzbuchs` (Satz 1) | `modernisationOrRepairMeasures` |
| `creates_new_building` | BOOL | `sofern Maßnahmen zur Herstellung eines neuen Gebäudes führen` (Abs. 1a Satz 1, exception) | `createsNewBuilding` |

The consequence (`kann der Steuerpflichtige ... absetzen`) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met and the Abs. 1a Satz 1 exception does not apply.

## Verdict rule

- **`Holds`:** `in_designated_area` holds, `modernisation_or_repair_measures` holds, and `creates_new_building` does not hold (`holds` = `all` of the two positive elements and `not` of the exception).
- **`Negated`:** the trigger holds but the measures are not modernisation or repair measures, or the measures lead to a new building.
- **`Silent`:** the trigger fails. The building is not in a designated area, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS7h`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same building with the measures as modernisation or repair measures, `Holds`, versus the same building where the measures lead to a new building, `Negated`. Only `creates_new_building` differs.
- `holds_requires_all_elements`: `Holds` forces the designated area, the modernisation or repair measures, and the absence of a new building.
- `silent_requires_no_area`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzbehoerde.json` (Finanzbehörde). The seat questions for the trigger cover both alternatives (Sanierungsgebiet and städtebaulicher Entwicklungsbereich), and the seat questions for the measures cover both alternatives (Modernisierung and Instandsetzung).

`tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Negated` (new-building exception), `Silent` (no area, all false), `Silent` with the trigger absent and the other conditions present, `Negated` with the measures not modernisation or repair, and `Silent` as the isolated trigger flip from the `Holds` vector.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 and the Abs. 1a Satz 1 exception are met in the input facts. It does not model the amount of the deduction, the subsidy limit of Satz 4, the periods, the certificate under Abs. 2, or the acquisition-cost rule of Satz 3. It does not decide whether the measures are within § 177 BauGB beyond the Boolean stated by the user.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
