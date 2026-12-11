# FStrG § 17 — Erfordernis der Planfeststellung und vorläufige Anordnung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(fstrg, § 17, 72518, 76681, ceee271502d51967b9e4eb2adc2e0b3dc742132842540cbe5f4f3e8895c7378b) -->
```xml-slice
<Content><P>(1) Bundesfernstraßen dürfen nur gebaut oder geändert werden, wenn der Plan vorher festgestellt ist. Eine Änderung liegt vor, wenn eine Bundesfernstraße <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">um einen oder mehrere durchgehende Fahrstreifen für den Kraftfahrzeugverkehr baulich erweitert wird oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">in sonstiger Weise erheblich baulich umgestaltet wird.</LA></DD></DL>Eine Änderung im Sinne des Satzes 2 liegt insbesondere nicht vor, wenn die Änderung der Bundesfernstraße <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">im Zuge des Wiederaufbaus nach einer Naturkatastrophe erforderlich ist, um die Bundesfernstraße vor Naturereignissen zu schützen, und in einem räumlich begrenzten Korridor entlang des Trassenverlaufs erfolgt oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">unselbständiger Teil einer Ausbaumaßnahme ist, deren vorgezogene Durchführung zur unterhaltungsbedingten Erneuerung eines Brückenbauwerks erforderlich ist.</LA></DD></DL>Als unselbständiger Teil einer Ausbaumaßnahme im Sinne des Satzes 3 Nummer 2 gilt eine Änderung der Bundesfernstraße, die im Vorgriff auf den Ausbau einer Strecke durchgeführt werden soll, und keine unmittelbare verkehrliche Kapazitätserweiterung bewirkt. Der Träger des Vorhabens kann die Feststellung des Plans nach Absatz 1 Satz 1 beantragen. Bei der Planfeststellung sind die von dem Vorhaben berührten öffentlichen und privaten Belange einschließlich der Umweltverträglichkeit im Rahmen der Abwägung zu berücksichtigen. Für das Planfeststellungsverfahren gelten die §§ 72 bis 78 des Verwaltungsverfahrensgesetzes nach Maßgabe dieses Gesetzes. Die Maßgaben gelten entsprechend, soweit das Verfahren landesrechtlich durch ein Verwaltungsverfahrensgesetz geregelt ist.</P><P>(2) Ist das Planfeststellungs- oder das Plangenehmigungsverfahren eingeleitet, kann die Planfeststellungsbehörde nach Anhörung der betroffenen Gemeinde eine vorläufige Anordnung erlassen, in der vorbereitende Maßnahmen oder Teilmaßnahmen zum Bau oder zur Änderung festgesetzt werden, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">an dem vorzeitigen Beginn ein öffentliches Interesse besteht und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die nach § 74 Absatz 2 des Verwaltungsverfahrensgesetzes zu berücksichtigenden Interessen gewahrt werden.</LA></DD></DL>In der vorläufigen Anordnung sind die Auflagen zur Sicherung dieser Interessen und der Umfang der vorläufig zulässigen Maßnahmen festzulegen. Die vorläufige Anordnung ersetzt nicht die Planfeststellung oder Plangenehmigung. § 16a bleibt unberührt.</P><P>(3) Die vorläufige Anordnung ist den betroffenen Gemeinden sowie den Beteiligten zuzustellen oder ihr Inhalt ist nach Maßgabe von § 27a des Verwaltungsverfahrensgesetzes öffentlich bekannt zu machen. Im Fall der Bekanntmachung im Internet gilt die vorläufige Anordnung zwei Wochen nach der elektronischen Veröffentlichung als bekannt gegeben; hierauf ist bei der Veröffentlichung hinzuweisen.</P><P>(4) Soweit die vorbereitenden Maßnahmen oder Teilmaßnahmen zum Bau oder zur Änderung durch die Planfeststellung oder Plangenehmigung für unzulässig erklärt sind, ordnet die Planfeststellungsbehörde gegenüber dem Träger des Vorhabens an, dass ein mit dem früheren Zustand im Wesentlichen gleichartiger Zustand herzustellen ist. Dies gilt auch, wenn der Antrag auf Planfeststellung zurückgenommen wurde. Der Betroffene ist durch den Träger der Straßenbaulast zu entschädigen, soweit die Herstellung des mit dem früheren Zustand im Wesentlichen gleichartigen Zustands nicht möglich oder mit unverhältnismäßig hohem Aufwand verbunden oder ein Schaden eingetreten ist, der durch die Herstellung des mit dem früheren Zustand im Wesentlichen gleichartigen Zustands nicht ausgeglichen wird.</P><P>(5) Rechtsbehelfe gegen die vorläufige Anordnung haben keine aufschiebende Wirkung; ein Vorverfahren findet nicht statt. § 17e gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 17 Abs. 2** (vorläufige Anordnung). Abs. 1 (Planfeststellungspflicht und Änderungsbegriff), Abs. 3 (Bekanntgabe), Abs. 4 (Rückbau und Entschädigung) and Abs. 5 (Rechtsbehelfe) are out of scope of this cluster.

| Element id | Kind | Statutory words in § 17 Abs. 2 | Role |
|---|---|---|---|
| `verfahren_eingeleitet` | BOOL | "Ist das Planfeststellungs- oder das Plangenehmigungsverfahren eingeleitet" | trigger (E1) |
| `gemeinde_angehoert` | BOOL | "nach Anhörung der betroffenen Gemeinde" | condition (E2) |
| `oeffentliches_interesse` | BOOL | Nr. 1: "an dem vorzeitigen Beginn ein öffentliches Interesse besteht" | condition (E3) |
| `interessen_gewahrt` | BOOL | Nr. 2: "die nach § 74 Absatz 2 des Verwaltungsverfahrensgesetzes zu berücksichtigenden Interessen gewahrt werden" | condition (E4) |

The slice of Abs. 2 states no number, so all four elements are BOOL. No integer element is modelled.

## Verdict rule

- **`Silent`:** E1 (`verfahren_eingeleitet`) is false. The norm is not engaged.
- **`Holds`:** E1 is true and E2, E3 and E4 are all true (`holds.all`).
- **`Negated`:** E1 is true and at least one of E2 to E4 is false.

The consequence words of Abs. 2 ("kann ... eine vorläufige Anordnung erlassen", "festgesetzt werden") are not elements. `Holds` means that the consequence applies.

## Witnesses

`core.lean`:
- `silent_witness`, `negated_witness`, `holds_witness`.
- `boundary_witness`: 3 of 4 conditions (no hearing of the municipality, `Negated`) versus 4 of 4 (`Holds`), differing in one element.
- `holds_requires_all_elements` and `silent_requires_no_procedure` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

Tests (`tests/mirror_cases.json`): Holds vector; one isolated flip per element from the Holds vector (E2, E3 and E4 give `Negated`, E1 gives `Silent`); a procedure-only vector (`Negated`); an all-false vector (`Silent`).

## Opposing seats

`seats/behoerde.json` (plan-approval authority) and `seats/vorhabentraeger.json` (project sponsor) both map the four element ids. Each question covers every alternative named in the element's statutory words ("Planfeststellungs- oder Plangenehmigungsverfahren").

## Scope limits

Abs. 2 is modelled as a set of conditions only. The text does not state who, beyond the planning authority, may request the order, nor the content of the Auflagen. Abs. 2 Satz 3 ("Die vorläufige Anordnung ersetzt nicht die Planfeststellung oder Plangenehmigung") and "§ 16a bleibt unberührt" are not modelled as elements.

## Verification Notice

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
