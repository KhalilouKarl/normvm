# EStG § 7i — Erhöhte Absetzungen bei Baudenkmalen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 7i, 337341, 340387, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Bei einem im Inland belegenen Gebäude, das nach den jeweiligen landesrechtlichen Vorschriften ein Baudenkmal ist, kann der Steuerpflichtige abweichend von § 7 Absatz 4 bis 5a im Jahr der Herstellung und in den folgenden sieben Jahren jeweils bis zu 9 Prozent und in den folgenden vier Jahren jeweils bis zu 7 Prozent der Herstellungskosten für Baumaßnahmen, die nach Art und Umfang zur Erhaltung des Gebäudes als Baudenkmal oder zu seiner sinnvollen Nutzung erforderlich sind, absetzen. <SUP class="Rec">2</SUP>Eine sinnvolle Nutzung ist nur anzunehmen, wenn das Gebäude in der Weise genutzt wird, dass die Erhaltung der schützenswerten Substanz des Gebäudes auf die Dauer gewährleistet ist. <SUP class="Rec">3</SUP>Bei einem im Inland belegenen Gebäudeteil, das nach den jeweiligen landesrechtlichen Vorschriften ein Baudenkmal ist, sind die Sätze 1 und 2 entsprechend anzuwenden. <SUP class="Rec">4</SUP>Bei einem im Inland belegenen Gebäude oder Gebäudeteil, das für sich allein nicht die Voraussetzungen für ein Baudenkmal erfüllt, aber Teil einer Gebäudegruppe oder Gesamtanlage ist, die nach den jeweiligen landesrechtlichen Vorschriften als Einheit geschützt ist, kann der Steuerpflichtige die erhöhten Absetzungen von den Herstellungskosten für Baumaßnahmen vornehmen, die nach Art und Umfang zur Erhaltung des schützenswerten äußeren Erscheinungsbildes der Gebäudegruppe oder Gesamtanlage erforderlich sind. <SUP class="Rec">5</SUP>Der Steuerpflichtige kann die erhöhten Absetzungen im Jahr des Abschlusses der Baumaßnahme und in den folgenden elf Jahren auch für Anschaffungskosten in Anspruch nehmen, die auf Baumaßnahmen im Sinne der Sätze 1 bis 4 entfallen, soweit diese nach dem rechtswirksamen Abschluss eines obligatorischen Erwerbsvertrags oder eines gleichstehenden Rechtsakts durchgeführt worden sind. <SUP class="Rec">6</SUP>Die Baumaßnahmen müssen in Abstimmung mit der in Absatz 2 bezeichneten Stelle durchgeführt worden sein. <SUP class="Rec">7</SUP>Die erhöhten Absetzungen können nur in Anspruch genommen werden, soweit die Herstellungs- oder Anschaffungskosten nicht durch Zuschüsse aus öffentlichen Kassen gedeckt sind. <SUP class="Rec">8</SUP>§ 7h Absatz 1 Satz 5 ist entsprechend anzuwenden.</P><P>(2) <SUP class="Rec">1</SUP>Der Steuerpflichtige kann die erhöhten Absetzungen nur in Anspruch nehmen, wenn er durch eine nicht offensichtlich rechtswidrige Bescheinigung der nach Landesrecht zuständigen oder von der Landesregierung bestimmten Stelle die Voraussetzungen des Absatzes 1 für das Gebäude oder Gebäudeteil und für die Erforderlichkeit der Aufwendungen nachweist. <SUP class="Rec">2</SUP>Hat eine der für Denkmalschutz oder Denkmalpflege zuständigen Behörden ihm Zuschüsse gewährt, so hat die Bescheinigung auch deren Höhe zu enthalten; werden ihm solche Zuschüsse nach Ausstellung der Bescheinigung gewährt, so ist diese entsprechend zu ändern.</P><P>(3) § 7h Absatz 3 ist entsprechend anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 7i Abs. 1 Satz 1** (Absetzungen für Herstellungskosten an einem Baudenkmal), with the Gebäudeteil extension of Satz 3 and the subsidy limit of Satz 7. Satz 1 names the building, the Baudenkmal status and the works that serve preservation or useful use. Satz 7 is a further condition (`soweit ... nicht ... gedeckt`) that limits the deduction.

Out of scope: Abs. 1 Satz 2 (definition of a sinnvolle Nutzung), Satz 4 to 6 (Gebäudegruppe, Anschaffungskosten, timing of Baumaßnahmen), Satz 8 (cross-reference to § 7h), Abs. 2 (certificate of the Denkmalbehörde) and Abs. 3 (cross-reference to § 7h). The deduction rates (9 and 7 Prozent) and the periods are not modelled: they state the amount of the consequence, not a condition. No element is an integer.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `baudenkmal_in_germany` (trigger) | BOOL | `Bei einem im Inland belegenen Gebäude, das nach den jeweiligen landesrechtlichen Vorschriften ein Baudenkmal ist` (Satz 1; Satz 3 for `Gebäudeteil`) | `baudenkmalInGermany` |
| `works_for_preservation_or_useful_use` | BOOL | `Baumaßnahmen, die nach Art und Umfang zur Erhaltung des Gebäudes als Baudenkmal oder zu seiner sinnvollen Nutzung erforderlich sind` (Satz 1) | `worksForPreservationOrUsefulUse` |
| `costs_not_covered_by_public_subsidies` | BOOL | `soweit die Herstellungs- oder Anschaffungskosten nicht durch Zuschüsse aus öffentlichen Kassen gedeckt sind` (Satz 7) | `costsNotCoveredByPublicSubsidies` |

The consequence (`können ... absetzen`, `bis zu 9 Prozent`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

Simplification: Satz 7 says the deduction is allowed only `soweit` the costs are not covered by subsidies. The model reduces this to a single Boolean (`not covered in full`). A partial coverage is therefore not modelled as an amount.

## Verdict rule

- **`Holds`:** `baudenkmal_in_germany`, `works_for_preservation_or_useful_use` and `costs_not_covered_by_public_subsidies` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two further conditions fails.
- **`Silent`:** the trigger fails. The building or part is not a Baudenkmal under state law, so § 7i Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS7i`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same building with the works condition met, `Holds`, versus the same building with the works condition absent, `Negated`. Only `works_for_preservation_or_useful_use` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzverwaltung.json` (Finanzverwaltung). The works question in both seats covers both statutory alternatives (Erhaltung als Baudenkmal and sinnvolle Nutzung).

`tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (two failures), `Silent` (no Baudenkmal, all false), `Silent` with the trigger absent and mixed other values, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 7i Abs. 1 Satz 1 and Satz 7 are met in the input facts. It does not compute the deduction amount, the deduction periods, the certificate under Abs. 2, or the consequences of a Gebäudegruppe under Satz 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
