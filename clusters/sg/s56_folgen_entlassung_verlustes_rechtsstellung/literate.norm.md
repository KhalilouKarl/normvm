# SG § 56 — Folgen der Entlassung und des Verlustes der Rechtsstellung eines Soldaten auf Zeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sg, § 56, 179155, 181527, 756c1a50bd1021b51f5e3e072ed724a05ae7df8f5a909fd8142fc7330d885341) -->
```xml-slice
<Content><P>(1) Mit der Beendigung seines Dienstverhältnisses durch Zeitablauf nach § 54 Abs. 1, durch Entlassung nach § 55 oder durch Verlust seiner Rechtsstellung als Soldat auf Zeit nach § 54 Abs. 2 Nr. 2 endet die Zugehörigkeit des Soldaten auf Zeit zur Bundeswehr.</P><P>(2) Mit der Entlassung entsprechend dem § 46 Abs. 1 und 2 Satz 1 Nr. 1 bis 4, 7, 8 und Absatz 2a und nach § 55 Abs. 5 sowie mit dem Verlust seiner Rechtsstellung als Soldat auf Zeit verliert der Soldat seinen Dienstgrad.</P><P>(3) Nach dem Verlust seiner Rechtsstellung als Soldat auf Zeit und, soweit gesetzlich nichts anderes bestimmt ist, nach der Entlassung hat der frühere Soldat auf Zeit keinen Anspruch auf Dienstbezüge und Versorgung mit Ausnahme der Beschädigtenversorgung.</P><P>(4) Ein früherer Soldat auf Zeit, dessen militärische Ausbildung mit einem Studium oder einer Fachausbildung verbunden war, muss die Kosten des Studiums oder der Fachausbildung erstatten, wenn er <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">auf seinen Antrag entlassen worden ist oder als auf eigenen Antrag entlassen gilt,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">nach § 46 Absatz 2a entlassen worden ist,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">seine Entlassung nach § 55 Absatz 4 vorsätzlich oder grob fahrlässig herbeigeführt hat,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">nach § 55 Absatz 5 entlassen worden ist,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">seine Rechtsstellung verloren hat oder</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">durch Urteil in einem gerichtlichen Disziplinarverfahren aus dem Dienstverhältnis entfernt worden ist.</LA></DD></DL>Unter den gleichen Voraussetzungen muss ein früherer Soldat auf Zeit in der Laufbahn der Offiziere des Sanitätsdienstes das ihm als Sanitätsoffizieranwärter gewährte Ausbildungsgeld erstatten. Auf die Erstattung kann ganz oder teilweise verzichtet werden, wenn sie für den früheren Soldaten eine besondere Härte bedeuten würde. Gestundete Erstattungsbeträge sind nach Ablauf eines Monats nach der Bekanntgabe des Rückforderungsbescheids bis zum Ablauf des Kalendermonats vor der Zahlung mit 5 Prozentpunkten über dem jeweiligen Basiszinssatz nach § 247 des Bürgerlichen Gesetzbuchs zu verzinsen.</P></Content>
```

## Modelled subsection and scope

Modelled: § 56 Abs. 4 Satz 1 (the first sentence of paragraph 4). Out of scope: Abs. 1 (end of membership), Abs. 2 (loss of rank), Abs. 3 (no entitlement to pay and pension), Abs. 4 Satz 2 (Ausbildungsgeld for the Sanitätsdienst), Abs. 4 Satz 3 (waiver for particular hardship) and Abs. 4 Satz 4 (interest on deferred amounts). The reference to § 55 and § 46 inside the grounds is taken only as stated in the slice; the cited provisions are not modelled.

The consequence (the duty to reimburse the costs of the study or specialist training) is not an element. `Holds` means that the consequence applies.

## Tatbestand → elements

| Element id | Statutory words in the slice | Kind | Role |
|---|---|---|---|
| `ausbildung_mit_studium` | "dessen militärische Ausbildung mit einem Studium oder einer Fachausbildung verbunden war" | BOOL | trigger |
| `frueherer_soldat_auf_zeit` | "Ein früherer Soldat auf Zeit" | BOOL | condition |
| `erstattungsgrund_nr_1_bis_6` | "wenn er 1. ... 2. ... 3. ... 4. ... 5. ... oder 6. ..." (six grounds, read as one disjunctive condition) | BOOL | condition |

No element is numeric. The slice states no amount, day count or rate inside Abs. 4 Satz 1, so no integer kind is used.

The six grounds of Nr. 1 to 6 are kept as one disjunctive BOOL. Each alternative is spelled out in the seat questions of both seats.

## Verdict rule

- `Silent`: `ausbildung_mit_studium` is false (trigger). The norm is not engaged.
- `Holds`: `ausbildung_mit_studium`, `frueherer_soldat_auf_zeit` and `erstattungsgrund_nr_1_bis_6` are all true.
- `Negated`: the trigger holds, but at least one of the other two conditions is false.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `holds_witness`, `negated_witness`, `silent_witness` (decided by kernel evaluation).
- `boundary_witness`: two inputs that differ only in `erstattungsgrund_nr_1_bis_6` give `Holds` and `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_training` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and test vectors

Two seats project onto the same `eval_tatbestand_v1` record: `seats/dienstherr.json` (employer) and `seats/frueherer_soldat.json` (former career soldier). Both map the three core fields. `tests/mirror_cases.json` holds seven cases: `Holds`, two isolated flips of the non-trigger elements (`Negated`), one isolated flip of the trigger (`Silent`), and three further distinct vectors covering the remaining combinations.

## Open points

The slice does not say how the Nr. 1 to 6 grounds relate to each other beyond the word "oder" before Nr. 5 and Nr. 6. The model treats them as one disjunctive condition. Whether the trigger for Abs. 4 is the same as the trigger for the Ausbildungsgeld sentence is not decided here, because that sentence is out of scope.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
