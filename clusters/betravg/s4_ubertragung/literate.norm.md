# BetrAVG § 4 — Übertragung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betravg, § 4, 26209, 29927, d9fb83aae0b3890ebf65389e93256b9632363e9ef0a57dfec8b838f6d3078df5) -->
```xml-slice
<Content><P>(1) Unverfallbare Anwartschaften und laufende Leistungen dürfen nur unter den Voraussetzungen der folgenden Absätze übertragen werden.</P><P>(2) Nach Beendigung des Arbeitsverhältnisses kann im Einvernehmen des ehemaligen mit dem neuen Arbeitgeber sowie dem Arbeitnehmer <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Zusage vom neuen Arbeitgeber übernommen werden oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Wert der vom Arbeitnehmer erworbenen unverfallbaren Anwartschaft auf betriebliche Altersversorgung (Übertragungswert) auf den neuen Arbeitgeber übertragen werden, wenn dieser eine wertgleiche Zusage erteilt; für die neue Anwartschaft gelten die Regelungen über Entgeltumwandlung entsprechend.</LA></DD></DL></P><P>(3) Der Arbeitnehmer kann innerhalb eines Jahres nach Beendigung des Arbeitsverhältnisses von seinem ehemaligen Arbeitgeber verlangen, dass der Übertragungswert auf den neuen Arbeitgeber oder auf die Versorgungseinrichtung nach § 22 des neuen Arbeitgebers übertragen wird, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die betriebliche Altersversorgung über einen Pensionsfonds, eine Pensionskasse oder eine Direktversicherung durchgeführt worden ist und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Übertragungswert die Beitragsbemessungsgrenze in der allgemeinen Rentenversicherung nicht übersteigt.</LA></DD></DL>Der Anspruch richtet sich gegen den Versorgungsträger, wenn die versicherungsförmige Lösung nach § 2 Abs. 2 oder 3 vorliegt oder soweit der Arbeitnehmer die Versicherung oder Versorgung mit eigenen Beiträgen fortgeführt hat. Der neue Arbeitgeber ist verpflichtet, eine dem Übertragungswert wertgleiche Zusage zu erteilen und über einen Pensionsfonds, eine Pensionskasse oder eine Direktversicherung durchzuführen. Für die neue Anwartschaft gelten die Regelungen über Entgeltumwandlung entsprechend. Ist der neue Arbeitgeber zu einer Durchführung über eine Versorgungseinrichtung nach § 22 bereit, ist die betriebliche Altersversorgung dort durchzuführen; die Sätze 3 und 4 sind in diesem Fall nicht anzuwenden.</P><P>(4) Wird die Betriebstätigkeit eingestellt und das Unternehmen liquidiert, kann eine Zusage von einer Pensionskasse oder einem Unternehmen der Lebensversicherung ohne Zustimmung des Arbeitnehmers oder Versorgungsempfängers übernommen werden, wenn sichergestellt ist, dass die Überschussanteile ab Rentenbeginn entsprechend § 16 Abs. 3 Nr. 2 verwendet werden. Bei einer Pensionskasse nach § 7 Absatz 1 Satz 2 Nummer 3 muss sichergestellt sein, dass im Zeitpunkt der Übernahme der in der Rechtsverordnung zu § 235 Absatz 1 Nummer 4 des Versicherungsaufsichtsgesetzes in der jeweils geltenden Fassung festgesetzte Höchstzinssatz zur Berechnung der Deckungsrückstellung nicht überschritten wird. § 2 Abs. 2 Satz 4 bis 6 gilt entsprechend.</P><P>(5) Der Übertragungswert entspricht bei einer unmittelbar über den Arbeitgeber oder über eine Unterstützungskasse durchgeführten betrieblichen Altersversorgung dem Barwert der nach § 2 bemessenen künftigen Versorgungsleistung im Zeitpunkt der Übertragung; bei der Berechnung des Barwerts sind die Rechnungsgrundlagen sowie die anerkannten Regeln der Versicherungsmathematik maßgebend. Soweit die betriebliche Altersversorgung über einen Pensionsfonds, eine Pensionskasse oder eine Direktversicherung durchgeführt worden ist, entspricht der Übertragungswert dem gebildeten Kapital im Zeitpunkt der Übertragung.</P><P>(6) Mit der vollständigen Übertragung des Übertragungswerts erlischt die Zusage des ehemaligen Arbeitgebers.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 4 Abs. 3 Satz 1** (Übertragung des Übertragungswerts auf Verlangen des Arbeitnehmers innerhalb eines Jahres nach Beendigung des Arbeitsverhältnisses, mit den Voraussetzungen Nr. 1 und Nr. 2). The rule is the clause `Der Arbeitnehmer kann innerhalb eines Jahres nach Beendigung des Arbeitsverhältnisses von seinem ehemaligen Arbeitgeber verlangen, dass der Übertragungswert … übertragen wird, wenn …`.

Out of scope: Abs. 1 (general restriction), Abs. 2 (transfer by agreement of the parties), Abs. 3 Satz 2 to 5 (liability of the pension institution and obligations of the new employer), Abs. 4 (transfer on liquidation without consent), Abs. 5 (calculation of the transfer value) and Abs. 6 (extinction of the promise). The slice states no amount for the contribution assessment ceiling, so the ceiling enters only as the Boolean `value_within_bbg`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `employee_demands_transfer` (trigger) | BOOL | `Der Arbeitnehmer kann … von seinem ehemaligen Arbeitgeber verlangen, dass der Übertragungswert … übertragen wird` | `employeeDemandsTransfer` |
| `demand_within_one_year` | BOOL | `innerhalb eines Jahres nach Beendigung des Arbeitsverhältnisses` | `demandWithinOneYear` |
| `implemented_via_fund` | BOOL | `die betriebliche Altersversorgung über einen Pensionsfonds, eine Pensionskasse oder eine Direktversicherung durchgeführt worden ist` (Nr. 1) | `implementedViaFund` |
| `value_within_bbg` | BOOL | `der Übertragungswert die Beitragsbemessungsgrenze in der allgemeinen Rentenversicherung nicht übersteigt` (Nr. 2) | `valueWithinBbg` |

No element is an integer. The consequence (`übertragen wird`) and the transferred object are not input elements. `Holds` means that the conditions of Abs. 3 Satz 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds and `demand_within_one_year`, `implemented_via_fund` and `value_within_bbg` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three conditions fails.
- **`Silent`:** the trigger fails. No demand is made, so Abs. 3 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.BetravgS4`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same demand with all conditions met, `Holds`, versus the same demand where the transfer is not implemented via a pension fund, pension fund association or direct insurance, `Negated`. Only `implemented_via_fund` differs.
- `holds_requires_all_elements`: `Holds` forces every element to be true.
- `silent_requires_demand`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/arbeitnehmer.json` (Arbeitnehmer) and `seats/ehemaliger_arbeitgeber.json` (ehemaliger Arbeitgeber). The question for `implemented_via_fund` names all three statutory alternatives (Pensionsfonds, Pensionskasse, Direktversicherung). The question for `employee_demands_transfer` names both transfer targets (neuer Arbeitgeber, Versorgungseinrichtung nach § 22). `tests/mirror_cases.json` holds seven cases: `Holds`, `Silent` (trigger flip and all false), `Negated` (two failures and one isolated flip per condition).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 Satz 1 are met in the input facts. It does not model how the facts are established, the amount of the transfer value, the contribution assessment ceiling in its numeric value, the obligations of the new employer, or the liability of the pension institution.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
