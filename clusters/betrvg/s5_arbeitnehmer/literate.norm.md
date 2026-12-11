# BetrVG § 5 — Arbeitnehmer

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 5, 15854, 20097, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>(1) Arbeitnehmer (Arbeitnehmerinnen und Arbeitnehmer) im Sinne dieses Gesetzes sind Arbeiter und Angestellte einschließlich der zu ihrer Berufsausbildung Beschäftigten, unabhängig davon, ob sie im Betrieb, im Außendienst oder mit Telearbeit beschäftigt werden. Als Arbeitnehmer gelten auch die in Heimarbeit Beschäftigten, die in der Hauptsache für den Betrieb arbeiten. Als Arbeitnehmer gelten ferner Beamte (Beamtinnen und Beamte), Soldaten (Soldatinnen und Soldaten) sowie Arbeitnehmer des öffentlichen Dienstes einschließlich der zu ihrer Berufsausbildung Beschäftigten, die in Betrieben privatrechtlich organisierter Unternehmen tätig sind.</P><P>(2) Als Arbeitnehmer im Sinne dieses Gesetzes gelten nicht <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">in Betrieben einer juristischen Person die Mitglieder des Organs, das zur gesetzlichen Vertretung der juristischen Person berufen ist;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Gesellschafter einer offenen Handelsgesellschaft oder die Mitglieder einer anderen Personengesamtheit, soweit sie durch Gesetz, Satzung oder Gesellschaftsvertrag zur Vertretung der Personengesamtheit oder zur Geschäftsführung berufen sind, in deren Betrieben;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Personen, deren Beschäftigung nicht in erster Linie ihrem Erwerb dient, sondern vorwiegend durch Beweggründe karitativer oder religiöser Art bestimmt ist;</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Personen, deren Beschäftigung nicht in erster Linie ihrem Erwerb dient und die vorwiegend zu ihrer Heilung, Wiedereingewöhnung, sittlichen Besserung oder Erziehung beschäftigt werden;</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">der Ehegatte, der Lebenspartner, Verwandte und Verschwägerte ersten Grades, die in häuslicher Gemeinschaft mit dem Arbeitgeber leben.</LA></DD></DL></P><P>(3) Dieses Gesetz findet, soweit in ihm nicht ausdrücklich etwas anderes bestimmt ist, keine Anwendung auf leitende Angestellte. Leitender Angestellter ist, wer nach Arbeitsvertrag und Stellung im Unternehmen oder im Betrieb <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">zur selbständigen Einstellung und Entlassung von im Betrieb oder in der Betriebsabteilung beschäftigten Arbeitnehmern berechtigt ist oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Generalvollmacht oder Prokura hat und die Prokura auch im Verhältnis zum Arbeitgeber nicht unbedeutend ist oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">regelmäßig sonstige Aufgaben wahrnimmt, die für den Bestand und die Entwicklung des Unternehmens oder eines Betriebs von Bedeutung sind und deren Erfüllung besondere Erfahrungen und Kenntnisse voraussetzt, wenn er dabei entweder die Entscheidungen im Wesentlichen frei von Weisungen trifft oder sie maßgeblich beeinflusst; dies kann auch bei Vorgaben insbesondere aufgrund von Rechtsvorschriften, Plänen oder Richtlinien sowie bei Zusammenarbeit mit anderen leitenden Angestellten gegeben sein.</LA></DD></DL> Für die in Absatz 1 Satz 3 genannten Beamten und Soldaten gelten die Sätze 1 und 2 entsprechend.</P><P>(4) Leitender Angestellter nach Absatz 3 Nr. 3 ist im Zweifel, wer <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">aus Anlass der letzten Wahl des Betriebsrats, des Sprecherausschusses oder von Aufsichtsratsmitgliedern der Arbeitnehmer oder durch rechtskräftige gerichtliche Entscheidung den leitenden Angestellten zugeordnet worden ist oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">einer Leitungsebene angehört, auf der in dem Unternehmen überwiegend leitende Angestellte vertreten sind, oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">ein regelmäßiges Jahresarbeitsentgelt erhält, das für leitende Angestellte in dem Unternehmen üblich ist, oder,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">falls auch bei der Anwendung der Nummer 3 noch Zweifel bleiben, ein regelmäßiges Jahresarbeitsentgelt erhält, das das Dreifache der Bezugsgröße nach § 18 des Vierten Buches Sozialgesetzbuch überschreitet.</LA></DD></DL></P></Content>
```

## Modelled subsection

This cluster models **§ 5 Abs. 3 Satz 2** (Definition des leitenden Angestellten), the sentence that sets out when a person is a *leitender Angestellter*. Abs. 3 Satz 1 (exclusion of leitende Angestellte from the Act) is the consequence and is represented by `Holds`, not by an input. Abs. 1, Abs. 2, Abs. 3 Satz 3 (Beamte and Soldaten), and Abs. 4 are out of scope and are not modelled. Abs. 1 is a pure definition and Abs. 2 is an exclusion list; neither is part of this verdict.

## Tatbestand → elements

| Element id | Statutory words (Abs. 3 Satz 2) | Kind |
|---|---|---|
| `stellung_nach_vertrag` (trigger) | „nach Arbeitsvertrag und Stellung im Unternehmen oder im Betrieb“ | BOOL |
| `einstellung_entlassung` | Nr. 1: „zur selbständigen Einstellung und Entlassung von im Betrieb oder in der Betriebsabteilung beschäftigten Arbeitnehmern berechtigt ist“ | BOOL |
| `generalvollmacht_oder_prokura` | Nr. 2: „Generalvollmacht oder Prokura hat und die Prokura auch im Verhältnis zum Arbeitgeber nicht unbedeutend ist“ | BOOL |
| `regelmaessige_bedeutende_aufgaben` | Nr. 3, first part: „regelmäßig sonstige Aufgaben wahrnimmt, die für den Bestand und die Entwicklung des Unternehmens oder eines Betriebs von Bedeutung sind und deren Erfüllung besondere Erfahrungen und Kenntnisse voraussetzt“ | BOOL |
| `entscheidung_frei_oder_bestimmend` | Nr. 3, second part: „wenn er dabei entweder die Entscheidungen im Wesentlichen frei von Weisungen trifft oder sie maßgeblich beeinflusst“ | BOOL |

Notes on the mapping:
- `generalvollmacht_oder_prokura` joins the two alternatives „Generalvollmacht“ and „Prokura“ and the qualifier „nicht unbedeutend“, which the text attaches to Prokura. Both alternatives are kept in the seat questions.
- The Nr. 3 sentence is split into two elements. Its second part is itself an alternative („entweder ... trifft oder ... beeinflusst“). Both alternatives are kept in the seat question.
- The sentence after the Nr. 3 clause („dies kann auch bei Vorgaben ... gegeben sein“) is a non-exhaustive clarification (`kann`). It is not an element.
- No element states a number. Every element is BOOL, so no integer threshold appears in this cluster.

## Verdict rule

- `Silent`: `stellung_nach_vertrag` is false. The definition is not engaged.
- `Holds`: `stellung_nach_vertrag` is true and at least one of the following holds: `einstellung_entlassung`, `generalvollmacht_oder_prokura`, or (`regelmaessige_bedeutende_aufgaben` and `entscheidung_frei_oder_bestimmend`). The person is a *leitender Angestellter* in the sense of Abs. 3 Satz 2.
- `Negated`: otherwise.

The Holds condition is `all [stellung_nach_vertrag, any [einstellung_entlassung, generalvollmacht_oder_prokura, all [regelmaessige_bedeutende_aufgaben, entscheidung_frei_oder_bestimmend]]]`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: trigger false, Silent.
- `negated_witness`: trigger true, Nr. 1 to 3 all false, Negated.
- `holds_witness`: Nr. 1 holds, Holds.
- `boundary_witness`: the same person with and without Nr. 1, Holds versus Negated.
- `nr3_conjunction_witness`: Nr. 3 first part alone is Negated.
- `holds_requires_trigger` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and test vectors

Two seats map the same five core fields: `seats/arbeitgeber.json` (employer) and `seats/beschaeftigte.json` (the employed person). `tests/mirror_cases.json` holds eight fixtures covering Holds, Negated and Silent. The isolated flips are taken from the Holds vector that relies on the flipped element. The flip of Nr. 2 gives the same input as the flip of Nr. 1, so it is covered once.

## Scope and limits

- Only the Abs. 3 Satz 2 definition is modelled. The Abs. 3 Satz 1 exclusion is represented only by the verdict, not by a separate input.
- The reference to Beamte and Soldaten in Abs. 3 Satz 2 (`Für die in Absatz 1 Satz 3 genannten Beamten und Soldaten gelten die Sätze 1 und 2 entsprechend`) is not modelled.
- The presumption in Abs. 4 (`im Zweifel`) is not modelled.
- The doctrinal questions about how to weigh Nr. 3 (for example the scope of „maßgeblich beeinflusst“) are not decided here. They are left as Boolean inputs.

## Official Statutory Text (`BetrVG § 5`)

Verbatim source above. The @ref slice is the pinned bytes and is not changed.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
