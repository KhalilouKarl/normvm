# IFG § 3 — Schutz von besonderen öffentlichen Belangen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifg, § 3, 3237, 6259, f975c709ef696486d9bab88e62d24436b1ae8b7a93b89f6b2e672ad4a73bc4f5) -->
```xml-slice
<Content><P>Der Anspruch auf Informationszugang besteht nicht, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn das Bekanntwerden der Information nachteilige Auswirkungen haben kann auf<DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">internationale Beziehungen,</LA></DD> <DT>b)</DT><DD Font="normal"><LA Size="normal">militärische und sonstige sicherheitsempfindliche Belange der Bundeswehr,</LA></DD> <DT>c)</DT><DD Font="normal"><LA Size="normal">Belange der inneren oder äußeren Sicherheit,</LA></DD> <DT>d)</DT><DD Font="normal"><LA Size="normal">Kontroll- oder Aufsichtsaufgaben der Finanz-, Wettbewerbs- und Regulierungsbehörden,</LA></DD> <DT>e)</DT><DD Font="normal"><LA Size="normal">Angelegenheiten der externen Finanzkontrolle,</LA></DD> <DT>f)</DT><DD Font="normal"><LA Size="normal">Maßnahmen zum Schutz vor unerlaubtem Außenwirtschaftsverkehr,</LA></DD> <DT>g)</DT><DD Font="normal"><LA Size="normal">die Durchführung eines laufenden Gerichtsverfahrens, den Anspruch einer Person auf ein faires Verfahren oder die Durchführung strafrechtlicher, ordnungswidrigkeitsrechtlicher oder disziplinarischer Ermittlungen,</LA></DD> </DL></LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">wenn das Bekanntwerden der Information die öffentliche Sicherheit gefährden kann,</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">wenn und solange<DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">die notwendige Vertraulichkeit internationaler Verhandlungen oder</LA></DD> <DT>b)</DT><DD Font="normal"><LA Size="normal">die Beratungen von Behörden beeinträchtigt werden,</LA></DD> </DL></LA></DD> <DT>4.</DT><DD Font="normal"><LA Size="normal">wenn die Information einer durch Rechtsvorschrift oder durch die Allgemeine Verwaltungsvorschrift zum materiellen und organisatorischen Schutz von Verschlusssachen geregelten Geheimhaltungs- oder Vertraulichkeitspflicht oder einem Berufs- oder besonderen Amtsgeheimnis unterliegt,</LA></DD> <DT>5.</DT><DD Font="normal"><LA Size="normal">hinsichtlich vorübergehend beigezogener Information einer anderen öffentlichen Stelle, die nicht Bestandteil der eigenen Vorgänge werden soll,</LA></DD> <DT>6.</DT><DD Font="normal"><LA Size="normal">wenn das Bekanntwerden der Information geeignet wäre, fiskalische Interessen des Bundes im Wirtschaftsverkehr oder wirtschaftliche Interessen der Sozialversicherungen zu beeinträchtigen,</LA></DD> <DT>7.</DT><DD Font="normal"><LA Size="normal">bei vertraulich erhobener oder übermittelter Information, soweit das Interesse des Dritten an einer vertraulichen Behandlung im Zeitpunkt des Antrags auf Informationszugang noch fortbesteht,</LA></DD> <DT>8.</DT><DD Font="normal"><LA Size="normal">gegenüber den Nachrichtendiensten sowie den Behörden und sonstigen öffentlichen Stellen des Bundes, soweit sie Aufgaben im Sinne des § 10 Nr. 3 des Sicherheitsüberprüfungsgesetzes wahrnehmen.</LA></DD> </DL></P></Content>
```

## Modelled subsection

Modelled: § 3 Einleitung together with § 3 Nr. 1 (Ausschlussgrund "nachteilige Auswirkungen"). The other grounds in Nr. 2 to Nr. 8 are out of scope and are not modelled in this cluster.

## Tatbestand → elements

| Element id | Statutory words (slice) | Kind |
|---|---|---|
| `access_claim_on_information` (trigger) | "Der Anspruch auf Informationszugang besteht nicht" | BOOL |
| `disclosure_may_have_adverse_effects` | "wenn das Bekanntwerden der Information nachteilige Auswirkungen haben kann auf" | BOOL |
| `affected_interest_listed` | "internationale Beziehungen," / "militärische und sonstige sicherheitsempfindliche Belange der Bundeswehr," / "Belange der inneren oder äußeren Sicherheit," / "Kontroll- oder Aufsichtsaufgaben der Finanz-, Wettbewerbs- und Regulierungsbehörden," / "Angelegenheiten der externen Finanzkontrolle," / "Maßnahmen zum Schutz vor unerlaubtem Außenwirtschaftsverkehr," / "die Durchführung eines laufenden Gerichtsverfahrens, den Anspruch einer Person auf ein faires Verfahren oder die Durchführung strafrechtlicher, ordnungswidrigkeitsrechtlicher oder disziplinarischer Ermittlungen" (Buchst. a bis g) | BOOL |

The element `access_claim_on_information` is the trigger. It is the subject of the sentence. When it is false, the rule is not engaged and the verdict is Silent.

The consequence words "besteht nicht" are not an element. `Holds` means that the exclusion applies.

## Verdict rule

- **`Silent`:** `access_claim_on_information` is false. The rule is not engaged.
- **`Holds`:** all three elements are true (`all`). The exclusion of § 3 Nr. 1 applies.
- **`Negated`:** the trigger is true, but `disclosure_may_have_adverse_effects` or `affected_interest_listed` is false.

Because the three elements are joined by `all`, each single element can be flipped to change the verdict.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds vector with `affected_interest_listed` flipped to false yields Negated, while the Holds vector yields Holds.
- `holds_requires_all_elements` and `silent_requires_no_claim` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/antragsteller.json` (requester) and `seats/behoerde.json` (information-holding authority) map the same three core fields. The seat question for `affected_interest_listed` lists every alternative a) to g) of § 3 Nr. 1.

## Scope limits

- Only § 3 Nr. 1 is modelled. Nr. 2 to Nr. 8 (including Nr. 3 "wenn und solange", Nr. 4 Geheimhaltungspflichten and Nr. 6 fiskalische Interessen) are not part of this cluster.
- The meaning of "kann" (possibility of adverse effects) and of "nachteilige Auswirkungen" is a Boolean input here. It is not decided by this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB.
