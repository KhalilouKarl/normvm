# KHEntgG § 17 — Wahlleistungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(khentgg, § 17, 232672, 237027, 3c2f0b08e0cd8553e59c2125a2cfcd7319f8cbea62977148da4e0f5fd53802ab) -->
```xml-slice
<Content><P>(1) Neben den Entgelten für die voll- und teilstationäre Behandlung dürfen andere als die allgemeinen Krankenhausleistungen als Wahlleistungen gesondert berechnet werden, wenn die allgemeinen Krankenhausleistungen durch die Wahlleistungen nicht beeinträchtigt werden und die gesonderte Berechnung mit dem Krankenhaus vereinbart ist. Diagnostische und therapeutische Leistungen dürfen als Wahlleistungen nur gesondert berechnet werden, wenn die Voraussetzungen des Satzes 1 vorliegen und die Leistungen von einem Arzt oder bei psychotherapeutischen Leistungen von einer Psychotherapeutin oder einem Psychotherapeuten, von einer Psychologischen Psychotherapeutin oder einem Psychologischen Psychotherapeuten oder von einer Kinder- und Jugendlichenpsychotherapeutin oder einem Kinder- und Jugendlichenpsychotherapeuten erbracht werden. Die Entgelte für Wahlleistungen dürfen in keinem unangemessenen Verhältnis zu den Leistungen stehen. Die Deutsche Krankenhausgesellschaft und der Verband der privaten Krankenversicherung können Empfehlungen zur Bemessung der Entgelte für nichtärztliche Wahlleistungen abgeben. Verlangt ein Krankenhaus ein unangemessen hohes Entgelt für nichtärztliche Wahlleistungen, kann der Verband der privaten Krankenversicherung die Herabsetzung auf eine angemessene Höhe verlangen; gegen die Ablehnung einer Herabsetzung ist der Zivilrechtsweg gegeben.</P><P>(2) Wahlleistungen sind vor der Erbringung schriftlich zu vereinbaren; der Patient ist vor Abschluss der Vereinbarung schriftlich über die Entgelte der Wahlleistungen und deren Inhalt im Einzelnen zu unterrichten. Abweichend von Satz 1 können Wahlleistungen vor der Erbringung auch in Textform vereinbart werden, wenn der Patient zuvor in geeigneter Weise in Textform über die Entgelte der Wahlleistung und deren Inhalt im Einzelnen informiert wird. Die Art der Wahlleistungen ist der zuständigen Landesbehörde zusammen mit dem Genehmigungsantrag nach § 14 mitzuteilen.</P><P>(3) Eine Vereinbarung über wahlärztliche Leistungen erstreckt sich auf alle an der Behandlung des Patienten beteiligten angestellten oder beamteten Ärzte des Krankenhauses, soweit diese zur gesonderten Berechnung ihrer Leistungen im Rahmen der vollstationären, stationsäquivalenten, tagesstationären und teilstationären sowie einer vor- und nachstationären Behandlung (§ 115a des Fünften Buches Sozialgesetzbuch) berechtigt sind, einschließlich der von diesen Ärzten veranlassten Leistungen von Ärzten und ärztlich geleiteten Einrichtungen außerhalb des Krankenhauses; darauf ist in der Vereinbarung hinzuweisen. Ein zur gesonderten Berechnung wahlärztlicher Leistungen berechtigter Arzt des Krankenhauses kann eine Abrechnungsstelle mit der Abrechnung der Vergütung für die wahlärztlichen Leistungen beauftragen oder die Abrechnung dem Krankenhausträger überlassen. Der Arzt oder eine von ihm beauftragte Abrechnungsstelle ist verpflichtet, dem Krankenhaus umgehend die zur Ermittlung der nach § 19 Abs. 2 zu erstattenden Kosten jeweils erforderlichen Unterlagen einschließlich einer Auflistung aller erbrachten Leistungen vollständig zur Verfügung zu stellen. Der Arzt ist verpflichtet, dem Krankenhaus die Möglichkeit einzuräumen, die Rechnungslegung zu überprüfen. Wird die Abrechnung vom Krankenhaus durchgeführt, leitet dieses die Vergütung nach Abzug der anteiligen Verwaltungskosten und der nach § 19 Abs. 2 zu erstattenden Kosten an den berechtigten Arzt weiter. Personenbezogene Daten dürfen an eine beauftragte Abrechnungsstelle außerhalb des Krankenhauses nur mit Einwilligung der betroffenen Person übermittelt werden. Für die Berechnung wahlärztlicher Leistungen finden die Vorschriften der Gebührenordnung für Ärzte oder der Gebührenordnung für Zahnärzte entsprechende Anwendung, soweit sich die Anwendung nicht bereits aus diesen Gebührenordnungen ergibt.</P><P>(4) Eine Vereinbarung über gesondert berechenbare Unterkunft darf nicht von einer Vereinbarung über sonstige Wahlleistungen abhängig gemacht werden.</P><P>(5) Bei Krankenhäusern, für die die Bundespflegesatzverordnung gilt, müssen die Wahlleistungsentgelte mindestens die dafür nach § 7 Abs. 2 Satz 2 Nr. 4, 5 und 7 der Bundespflegesatzverordnung in der am 31. Dezember 2012 geltenden Fassung abzuziehenden Kosten decken.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 17 Abs. 1 Satz 1** (gesonderte Berechnung anderer als der allgemeinen Krankenhausleistungen als Wahlleistungen). The other parts are out of scope: § 17 Abs. 1 Satz 2 to 5 (Satz 2 for diagnostic and therapeutic services performed by a physician or psychotherapist, Satz 3 for the Angemessenheit of the Entgelte and the recommendation and Herabsetzung rules, Abs. 2 for the written form and the Mitteilung to the Landesbehörde, Abs. 3 for wahlärztliche Leistungen, Abs. 4 for Unterkunft, Abs. 5 for Bundespflegesatzverordnung). The legal consequence of Satz 1 (die Entgelte „dürfen … gesondert berechnet werden“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1 Satz 1) | Kind | Role |
|---|---|---|---|
| `andere_als_allgemeine_leistung` | „andere als die allgemeinen Krankenhausleistungen“ | BOOL | `trigger` |
| `allgemeine_leistungen_unbeeintraechtigt` | „wenn die allgemeinen Krankenhausleistungen durch die Wahlleistungen nicht beeinträchtigt werden“ | BOOL | condition in `holds` |
| `gesonderte_berechnung_vereinbart` | „die gesonderte Berechnung mit dem Krankenhaus vereinbart ist“ | BOOL | condition in `holds` |

The slice states no number in Abs. 1 Satz 1, so no integer element is used.

## Verdict rule

- **`Silent`:** `andere_als_allgemeine_leistung` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `allgemeine_leistungen_unbeeintraechtigt` and `gesonderte_berechnung_vereinbart` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, three Negated (two of them isolated flips of one condition each, one with both conditions false), and two Silent (one isolated flip of the trigger, one with all elements false).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `gesonderte_berechnung_vereinbart` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/krankenhaus.json` (berechnende Stelle) and `seats/patient.json` (Patientin oder Patient) map the same three core fields. The seat questions restate the three elements in their own words; the Satz 1 wording „neben den Entgelten für die voll- und teilstationäre Behandlung“ is kept in the hospital question as scope.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
