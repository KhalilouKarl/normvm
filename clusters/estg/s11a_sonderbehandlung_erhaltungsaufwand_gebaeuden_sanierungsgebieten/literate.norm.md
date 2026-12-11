# EStG § 11a — Sonderbehandlung von Erhaltungsaufwand bei Gebäuden in Sanierungsgebieten und städtebaulichen Entwicklungsbereichen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 11a, 456533, 458228, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Der Steuerpflichtige kann durch Zuschüsse aus Sanierungs- oder Entwicklungsförderungsmitteln nicht gedeckten Erhaltungsaufwand für Maßnahmen im Sinne des § 177 des Baugesetzbuchs an einem im Inland belegenen Gebäude in einem förmlich festgelegten Sanierungsgebiet oder städtebaulichen Entwicklungsbereich auf zwei bis fünf Jahre gleichmäßig verteilen. <SUP class="Rec">2</SUP>Satz 1 ist entsprechend anzuwenden auf durch Zuschüsse aus Sanierungs- oder Entwicklungsförderungsmitteln nicht gedeckten Erhaltungsaufwand für Maßnahmen, die der Erhaltung, Erneuerung und funktionsgerechten Verwendung eines Gebäudes im Sinne des Satzes 1 dienen, das wegen seiner geschichtlichen, künstlerischen oder städtebaulichen Bedeutung erhalten bleiben soll, und zu deren Durchführung sich der Eigentümer neben bestimmten Modernisierungsmaßnahmen gegenüber der Gemeinde verpflichtet hat.</P><P>(2) <SUP class="Rec">1</SUP>Wird das Gebäude während des Verteilungszeitraums veräußert, ist der noch nicht berücksichtigte Teil des Erhaltungsaufwands im Jahr der Veräußerung als Betriebsausgaben oder Werbungskosten abzusetzen. <SUP class="Rec">2</SUP>Das Gleiche gilt, wenn ein nicht zu einem Betriebsvermögen gehörendes Gebäude in ein Betriebsvermögen eingebracht oder wenn ein Gebäude aus dem Betriebsvermögen entnommen oder wenn ein Gebäude nicht mehr zur Einkunftserzielung genutzt wird.</P><P>(3) Steht das Gebäude im Eigentum mehrerer Personen, ist der in Absatz 1 bezeichnete Erhaltungsaufwand von allen Eigentümern auf den gleichen Zeitraum zu verteilen.</P><P>(4) § 7h Absatz 1a bis 3 ist entsprechend anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 11a Abs. 1 Satz 1** (Verteilung des nicht durch Zuschüsse gedeckten Erhaltungsaufwands auf zwei bis fünf Jahre). The rule's conditions are the words `Der Steuerpflichtige kann durch Zuschüsse aus Sanierungs- oder Entwicklungsförderungsmitteln nicht gedeckten Erhaltungsaufwand für Maßnahmen im Sinne des § 177 des Baugesetzbuchs an einem im Inland belegenen Gebäude in einem förmlich festgelegten Sanierungsgebiet oder städtebaulichen Entwicklungsbereich`. The consequence (`auf zwei bis fünf Jahre gleichmäßig verteilen`) is not an input element.

Out of scope: Abs. 1 Satz 2 (extension to buildings of historic or artistic significance with a Gemeinde commitment), Abs. 2 (sale, contribution, withdrawal or end of use during the distribution period), Abs. 3 (several owners) and Abs. 4 (cross-reference to § 7h Abs. 1a bis 3).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `unfunded_maintenance_cost` (trigger) | BOOL | `nicht gedeckten Erhaltungsaufwand`, `durch Zuschüsse aus Sanierungs- oder Entwicklungsförderungsmitteln` | `unfundedMaintenanceCost` |
| `measure_177_baugb` | BOOL | `für Maßnahmen im Sinne des § 177 des Baugesetzbuchs` | `measure177Baugb` |
| `building_in_designated_area` | BOOL | `an einem im Inland belegenen Gebäude in einem förmlich festgelegten Sanierungsgebiet oder städtebaulichen Entwicklungsbereich` | `buildingInDesignatedArea` |

No element is an integer: the period `zwei bis fünf Jahre` is the consequence of the rule and therefore not modelled as an input. The taxpayer (`Der Steuerpflichtige`) is a presupposition of the rule and not a separate element.

## Verdict rule

- **`Holds`:** `unfunded_maintenance_cost`, `measure_177_baugb` and `building_in_designated_area` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but `measure_177_baugb` or `building_in_designated_area` does not.
- **`Silent`:** the trigger fails, i.e. the expenditure is covered by subsidies from Sanierungs- or Entwicklungsförderungsmittel, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS11a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same expenditure with all conditions met, `Holds`, versus the same expenditure for a measure not within § 177 BauGB, `Negated`. Only `measure_177_baugb` differs.
- `holds_requires_all_elements`: `Holds` forces each of the three conditions.
- `silent_requires_no_unfunded`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzamt.json` (Finanzamt). The area element covers both statutory alternatives (Sanierungsgebiet and städtebaulicher Entwicklungsbereich) in each seat question. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (measure and area missing), `Silent` (no unfunded expenditure, all false), `Silent` (measure condition only, no unfunded expenditure), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the expenditure or the measure is established, the subsidy amounts, the distribution period, or the consequences of a sale or other event during the distribution period.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
