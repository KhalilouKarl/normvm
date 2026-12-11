# SGG § 86a — Aufschiebende Wirkung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 86a, 124047, 126860, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Widerspruch und Anfechtungsklage haben aufschiebende Wirkung. Das gilt auch bei rechtsgestaltenden und feststellenden Verwaltungsakten sowie bei Verwaltungsakten mit Drittwirkung.</P><P>(2) Die aufschiebende Wirkung entfällt <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei der Entscheidung über Versicherungs-, Beitrags- und Umlagepflichten sowie der Anforderung von Beiträgen, Umlagen und sonstigen öffentlichen Abgaben einschließlich der darauf entfallenden Nebenkosten,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">in Angelegenheiten des Sozialen Entschädigungsrechts, des Soldatenentschädigungsrechts und der Bundesagentur für Arbeit bei Verwaltungsakten, die eine laufende Leistung entziehen oder herabsetzen,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">für die Anfechtungsklage in Angelegenheiten der Sozialversicherung bei Verwaltungsakten, die eine laufende Leistung herabsetzen oder entziehen,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">in anderen durch Bundesgesetz vorgeschriebenen Fällen,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">in Fällen, in denen die sofortige Vollziehung im öffentlichen Interesse oder im überwiegenden Interesse eines Beteiligten ist und die Stelle, die den Verwaltungsakt erlassen oder über den Widerspruch zu entscheiden hat, die sofortige Vollziehung mit schriftlicher Begründung des besonderen Interesses an der sofortigen Vollziehung anordnet.</LA></DD></DL></P><P>(3) In den Fällen des Absatzes 2 kann die Stelle, die den Verwaltungsakt erlassen oder die über den Widerspruch zu entscheiden hat, die sofortige Vollziehung ganz oder teilweise aussetzen. In den Fällen des Absatzes 2 Nr. 1 soll die Aussetzung der Vollziehung erfolgen, wenn ernstliche Zweifel an der Rechtmäßigkeit des angegriffenen Verwaltungsaktes bestehen oder wenn die Vollziehung für den Abgaben- oder Kostenpflichtigen eine unbillige, nicht durch überwiegende öffentliche Interessen gebotene Härte zur Folge hätte. In den Fällen des Absatzes 2 Nr. 2 ist in Angelegenheiten des Sozialen Entschädigungsrechts und des Soldatenentschädigungsrechts die nächsthöhere Behörde zuständig, es sei denn, diese ist eine oberste Bundes- oder eine oberste Landesbehörde. Die Entscheidung kann mit Auflagen versehen oder befristet werden. Die Stelle kann die Entscheidung jederzeit ändern oder aufheben.</P><P>(4) Die aufschiebende Wirkung entfällt, wenn eine Erlaubnis nach Artikel 1 § 1 des Arbeitnehmerüberlassungsgesetzes in der Fassung der Bekanntmachung vom 3. Februar 1995 (BGBl. I S. 158), das zuletzt durch Artikel 2 des Gesetzes vom 23. Juli 2001 (BGBl. I S. 1852) geändert worden ist, aufgehoben oder nicht verlängert wird. Absatz 3 gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 86a Abs. 2 Nr. 5** (Entfall der aufschiebenden Wirkung in Fällen, in denen die sofortige Vollziehung angeordnet wird). The other parts are out of scope: § 86a Abs. 1 (Grundsatz der aufschiebenden Wirkung), § 86a Abs. 2 Nr. 1 bis 4 (Abgaben, Sozialleistungen, andere Bundesgesetze), § 86a Abs. 3 (Aussetzung der Vollziehung durch die Stelle) and § 86a Abs. 4 (Erlaubnis nach dem Arbeitnehmerüberlassungsgesetz). The legal consequence of Nr. 5 (die aufschiebende Wirkung entfällt) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 2 Nr. 5) | Kind | Role |
|---|---|---|---|
| `sofortvollzug_interesse` | „in Fällen, in denen die sofortige Vollziehung im öffentlichen Interesse oder im überwiegenden Interesse eines Beteiligten ist“ | BOOL | `trigger` and condition in `holds` |
| `anordnung_zustaendige_stelle` | „die Stelle, die den Verwaltungsakt erlassen oder über den Widerspruch zu entscheiden hat, die sofortige Vollziehung … anordnet“ | BOOL | condition in `holds` |
| `schriftliche_begruendung` | „mit schriftlicher Begründung des besonderen Interesses an der sofortigen Vollziehung“ | BOOL | condition in `holds` |

The slice states no number in Abs. 2 Nr. 5, so no integer element is used. The words „öffentlichen Interesse“ and „überwiegenden Interesse eines Beteiligten“ are two alternatives of one condition and are kept in one element. The competent body („die Stelle, die den Verwaltungsakt erlassen oder über den Widerspruch zu entscheiden hat“) is kept together with the order („anordnet“) in one element; this is a modelling choice, see the notes below.

## Verdict rule

- **`Silent`:** `sofortvollzug_interesse` is false. The immediate-enforcement case of Nr. 5 is not engaged.
- **`Holds`:** the trigger is true, and `anordnung_zustaendige_stelle` and `schriftliche_begruendung` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, one Silent without any element, one Negated without order, and one isolated flip per element from the Holds vector (trigger flip gives Silent, the other two give Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `schriftliche_begruendung` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/behoerde.json` (erlassende Behörde bzw. über den Widerspruch entscheidende Stelle) and `seats/betroffene_person.json` (Betroffene Person bzw. Beteiligte, Widerspruchsführer, Kläger) map the same three core fields. The trigger question on each seat names both alternatives („im öffentlichen Interesse“ and „im überwiegenden Interesse eines Beteiligten“). The competence question on each seat names both alternatives („den Verwaltungsakt erlassen“ and „über den Widerspruch zu entscheiden“).

## Notes on modelling choices

- The element `anordnung_zustaendige_stelle` combines the competent body and the act of ordering. The reviewer may prefer to split these into two elements; this was not done here.
- The element `schriftliche_begruendung` is kept separate from the order itself because the text attaches a separate written-form requirement to it. This is a judgement call.
- Three Boolean elements were chosen because the Nr. 5 wording yields no integer threshold, and two elements would not give six distinct test vectors.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
