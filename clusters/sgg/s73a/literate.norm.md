# SGG § 73a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 73a, 107586, 110560, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Die Vorschriften der Zivilprozeßordnung über die Prozeßkostenhilfe mit Ausnahme des § 118 Absatz 1 Satz 6 und des § 127 Absatz 2 Satz 2 der Zivilprozessordnung gelten entsprechend. Macht der Beteiligte, dem Prozeßkostenhilfe bewilligt ist, von seinem Recht, einen Rechtsanwalt zu wählen, nicht Gebrauch, wird auf Antrag des Beteiligten der beizuordnende Rechtsanwalt vom Gericht ausgewählt. Einem Beteiligten, dem Prozesskostenhilfe bewilligt worden ist, kann auch ein Steuerberater, Steuerbevollmächtigter, Wirtschaftsprüfer, vereidigter Buchprüfer oder Rentenberater beigeordnet werden. Die Vergütung richtet sich nach den für den beigeordneten Rechtsanwalt geltenden Vorschriften des Rechtsanwaltsvergütungsgesetzes.</P><P>(2) Prozeßkostenhilfe wird nicht bewilligt, wenn der Beteiligte durch einen Bevollmächtigten im Sinne des § 73 Abs. 2 Satz 2 Nr. 5 bis 9 vertreten ist.</P><P>(3) § 109 Abs. 1 Satz 2 bleibt unberührt.</P><P>(4) Die Prüfung der persönlichen und wirtschaftlichen Verhältnisse nach den §§ 114 bis 116 der Zivilprozessordnung einschließlich der in § 118 Absatz 2 der Zivilprozessordnung bezeichneten Maßnahmen, der Beurkundung von Vergleichen nach § 118 Absatz 1 Satz 3 der Zivilprozessordnung und der Entscheidungen nach § 118 Absatz 2 Satz 4 der Zivilprozessordnung obliegt dem Urkundsbeamten der Geschäftsstelle des jeweiligen Rechtszugs, wenn der Vorsitzende ihm das Verfahren insoweit überträgt. Liegen die Voraussetzungen für die Bewilligung der Prozesskostenhilfe hiernach nicht vor, erlässt der Urkundsbeamte die den Antrag ablehnende Entscheidung; anderenfalls vermerkt der Urkundsbeamte in den Prozessakten, dass dem Antragsteller nach seinen persönlichen und wirtschaftlichen Verhältnissen Prozesskostenhilfe gewährt werden kann und in welcher Höhe gegebenenfalls Monatsraten oder Beträge aus dem Vermögen zu zahlen sind.</P><P>(5) Dem Urkundsbeamten obliegen im Verfahren über die Prozesskostenhilfe ferner die Bestimmung des Zeitpunkts für die Einstellung und eine Wiederaufnahme der Zahlungen nach § 120 Absatz 3 der Zivilprozessordnung sowie die Änderung und die Aufhebung der Bewilligung der Prozesskostenhilfe nach den §§ 120a und 124 Absatz 1 Nummer 2 bis 5 der Zivilprozessordnung.</P><P>(6) Der Vorsitzende kann Aufgaben nach den Absätzen 4 und 5 zu jedem Zeitpunkt an sich ziehen. § 5 Absatz 1 Nummer 1, die §§ 6, 7, 8 Absatz 1 bis 4 und § 9 des Rechtspflegergesetzes gelten entsprechend mit der Maßgabe, dass an die Stelle des Rechtspflegers der Urkundsbeamte der Geschäftsstelle tritt.</P><P>(7) § 155 Absatz 4 gilt entsprechend.</P><P>(8) Gegen Entscheidungen des Urkundsbeamten nach den Absätzen 4 und 5 kann binnen eines Monats nach Bekanntgabe das Gericht angerufen werden, das endgültig entscheidet.</P><P>(9) Durch Landesgesetz kann bestimmt werden, dass die Absätze 4 bis 8 für die Gerichte des jeweiligen Landes nicht anzuwenden sind.</P></Content>
```

## Modelled subsection

This cluster models **§ 73a Abs. 2** only ("Prozeßkostenhilfe wird nicht bewilligt, wenn der Beteiligte durch einen Bevollmächtigten im Sinne des § 73 Abs. 2 Satz 2 Nr. 5 bis 9 vertreten ist."). It is the subsection with the clearest conditions and one consequence. Abs. 1 (Anwendung der ZPO-Vorschriften), Abs. 3 (§ 109 Abs. 1 Satz 2), Abs. 4 to 8 (Urkundsbeamter, Vorsitzender, Fristen) and Abs. 9 (Landesgesetz) are out of scope and are not modelled.

## Tatbestand → elements

Words are taken from the verbatim slice above (Abs. 2, Satz 1).

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `pkh_bewilligung_offen` | BOOL | "Prozeßkostenhilfe wird nicht bewilligt" (the grant decision the sentence addresses) | `trigger` |
| `vertreten_durch_bevollmaechtigten` | BOOL | "wenn der Beteiligte durch einen Bevollmächtigten … vertreten ist" | holds (E2) |
| `bevollmaechtigter_nr5_bis_9` | BOOL | "im Sinne des § 73 Abs. 2 Satz 2 Nr. 5 bis 9" | holds (E3) |

The consequence "wird nicht bewilligt" is not an input. `Holds` means that the consequence applies.

The `pkh_bewilligung_offen` element is an inference from the phrase "wird nicht bewilligt". The slice presupposes a grant decision but does not state a trigger in those words.

The representative's category is split from the representation itself so that the boundary can be tested with one flip per element. The slice states the category as "im Sinne des § 73 Abs. 2 Satz 2 Nr. 5 bis 9". The statutory list behind that reference is not part of the pinned slice and is not reproduced here.

No element is an integer. The slice contains no threshold, amount, period or count for Abs. 2. The numbers "5 bis 9" are paragraph references to § 73 and not a quantity of the case.

## Verdict rule

- **`Silent`:** `pkh_bewilligung_offen` is false. § 73a Abs. 2 is not engaged.
- **`Holds`:** `pkh_bewilligung_offen`, `vertreten_durch_bevollmaechtigten` and `bevollmaechtigter_nr5_bis_9` all hold. The grant is barred by Abs. 2.
- **`Negated`:** the decision is pending but at least one of E2 or E3 fails. Abs. 2 does not bar the grant.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.SggS73a`):
- `silent_witness`, `negated_witness`, `holds_witness`.
- `boundary_witness`: flipping only E3 (`bevollmaechtigter_nr5_bis_9`) between `factsBarred` (Holds) and `factsOtherRepresentative` (Negated).
- `holds_requires_all_elements` and `silent_requires_no_decision` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

`seats/beteiligter.json` (participant) and `seats/gericht.json` (court). Each maps the three core fields to its own questions. Every statutory alternative in the element text is covered: the representative is asked about the category "Nr. 5 bis 9" as the slice states it.

## Scope and limits

- Only Abs. 2 is modelled. Abs. 1, 3 to 9 are out of scope.
- The category list of § 73 Abs. 2 Satz 2 is referenced by the slice and not reproduced. The element `bevollmaechtigter_nr5_bis_9` takes the category as a Boolean input and does not check which persons belong to it.
- The Abs. 2 rule does not say whether a representative in Nr. 5 to 9 is required for the bar. The Boolean reading is the one the slice states.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
