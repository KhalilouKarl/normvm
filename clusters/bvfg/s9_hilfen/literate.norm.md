# BVFG § 9 — Hilfen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bvfg, § 9, 20286, 23948, a85b27087d32cd86f2551399430405dc1247cb2441c0d5c0eac1187d9652f238) -->
```xml-slice
<Content><P>(1) Spätaussiedler gemäß § 4 Abs. 1 oder 2 sowie deren Ehegatten oder Abkömmlinge, welche die Voraussetzungen des § 7 Abs. 2 Satz 1 erfüllen, haben Anspruch auf kostenlose Teilnahme an einem Integrationskurs, der einen Basis- und einen Aufbausprachkurs von gleicher Dauer zur Erlangung ausreichender Sprachkenntnisse sowie einen Orientierungskurs zur Vermittlung von Kenntnissen der Rechtsordnung, der Kultur und der Geschichte in Deutschland umfasst. Ausgenommen sind Kinder, Jugendliche und junge Erwachsene, die eine schulische Ausbildung aufnehmen oder ihre bisherige Schullaufbahn in der Bundesrepublik Deutschland fortsetzen. Der Sprachkurs dauert bei ganztägigem Unterricht (Regelfall) längstens sechs Monate. Soweit erforderlich soll der Integrationskurs durch eine sozialpädagogische Betreuung sowie durch Kinderbetreuungsangebote ergänzt werden. Spätaussiedlern sowie deren Ehegatten oder Abkömmlingen im Sinne des § 7 Abs. 2 Satz 1, denen nach § 2 Abs. 1 des Gesetzes über die Festlegung eines vorläufigen Wohnortes für Spätaussiedler ein Wohnort zugewiesen wurde, wird, solange die Entscheidung über die Zuweisung eines vorläufigen Wohnortes nicht nach § 2 Abs. 4 des Gesetzes über die Festlegung eines vorläufigen Wohnortes für Spätaussiedler gegenstandslos geworden ist, ein Fahrkostenzuschuss zur Teilnahme an einem Integrationskurs gewährt, wenn ein Kursangebot nicht zumutbar erreichbar ist. Das Bundesministerium des Innern, für Bau und Heimat wird ermächtigt, nähere Einzelheiten des Integrationskurses, insbesondere die Grundstruktur, die Dauer, die Lerninhalte und die Durchführung der Kurse, die Vorgaben bezüglich der Auswahl und Zulassung der Kursträger sowie die Rahmenbedingungen für die Teilnahme durch Rechtsverordnung, die nicht der Zustimmung des Bundesrates bedarf, zu regeln.</P><P>(2) Spätaussiedler können erhalten <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">eine einmalige Überbrückungshilfe des Bundes und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">einen Ausgleich für Kosten der Aussiedlung.</LA></DD></DL>Das Nähere bestimmt der Bundesminister des Innern, für Bau und Heimat durch Richtlinien.</P><P>(3) Spätaussiedlern aus der ehemaligen UdSSR, Estland, Lettland oder Litauen, die vor dem 1. April 1956 geboren sind, gewährt das Bundesverwaltungsamt zum Ausgleich für den erlittenen Gewahrsam auf Antrag eine pauschale Eingliederungshilfe in Höhe von 2 046 Euro. Sie beträgt bei Personen im Sinne des Satzes 1, die vor dem 1. Januar 1946 geboren sind, 3 068 Euro. Der Antrag auf pauschale Eingliederungshilfe kann nur bis zum Ablauf von drei Jahren nach Ablauf des Monats, in dem die Bescheinigung nach § 15 Abs. 1 ausgestellt wurde, gestellt werden. Die Frist endet frühestens am 31. Dezember 2009.</P><P>(4) Weitere Integrationshilfen wie Ergänzungsförderung für Jugendliche und ergänzende Sprach- und sozialpädagogische Förderung können gewährt werden. Weitere Integrationshilfen im Sinne von Satz 1 können Personen gemäß Absatz 1 und weiteren Familienangehörigen des Spätaussiedlers gewährt werden, die gemäß § 8 Absatz 2 gemeinsam mit diesem eintreffen.</P><P>(5) Das Bundesamt für Migration und Flüchtlinge ist zuständig für <DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">die Entwicklung von Grundstruktur und Lerninhalten des Basissprachkurses, des Aufbaukurses und des Orientierungskurses nach Absatz 1 und</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">die Durchführung der Maßnahmen nach den Absätzen 1 und 4.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

## Tatbestand → elements

Modelled subsection: **§ 9 Abs. 3 Satz 1** (pauschale Eingliederungshilfe für Spätaussiedler aus der ehemaligen UdSSR, Estland, Lettland oder Litauen, die vor dem 1. April 1956 geboren sind, auf Antrag). The other subsections are out of scope: Abs. 1 (Integrationskurs entitlement), Abs. 2 (Überbrückungshilfe and Ausgleich, discretionary by Richtlinien), Abs. 3 Satz 2 (amount for persons born before 1 January 1946), Abs. 3 Satz 3 and 4 (filing deadline and its end date), Abs. 4 and Abs. 5. Satz 2 of Abs. 3 is not modelled because it sets an amount, which is a consequence and not an input.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `origin_listed_states` (trigger) | BOOL | `Spätaussiedlern aus der ehemaligen UdSSR, Estland, Lettland oder Litauen` | `originListedStates` |
| `birth_date_ymd` | ISO_DATE (YYYYMMDD, range 19000101 to 20991231) | `die vor dem 1. April 1956 geboren sind`, modelled as `birth_date_ymd < 19560401` | `birthDateYmd` |
| `application_filed` | BOOL | `auf Antrag` | `applicationFiled` |

The threshold 19560401 is the date written in the slice (1. April 1956). The birth-date element is an integer date (ISO_DATE), so the boundary is 19560331 (Holds) versus 19560401 (Negated).

The status as Spätaussiedler (§ 4) and the authority (`das Bundesverwaltungsamt`) are presupposed by the rule and are not separate elements. The consequence (`gewährt ... eine pauschale Eingliederungshilfe in Höhe von 2 046 Euro`) is not an input element; `Holds` means that the consequence applies. The amount is therefore not modelled.

## Verdict rule

- **`Holds`:** the trigger holds, the birth date is before 19560401 and `application_filed` holds (`holds` = `all` of the trigger, `lt(birth_date_ymd, 19560401)` and `application_filed`).
- **`Negated`:** the trigger holds but the birth date is not before 1 April 1956, or no application is filed.
- **`Silent`:** the trigger fails. The applicant is not from one of the listed states, so § 9 Abs. 3 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.BvfgS9`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same applicant with birth date 19560331 gives `Holds`, and with birth date 19560401 gives `Negated`. Only `birth_date_ymd` differs.
- `holds_requires_all_elements`: `Holds` forces the listed origin, a birth date before 1 April 1956 and a filed application (proved via `holds_only_if_all`).

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/bundesverwaltungsamt.json` (Bundesverwaltungsamt). The origin question lists all four statutory alternatives (former UdSSR, Estland, Lettland, Litauen). `tests/mirror_cases.json` holds seven cases: `Holds` (base vector), a `Holds` at the boundary 19560331, `Negated` at the boundary 19560401, `Negated` with no application, `Silent` with the origin absent, `Negated` with several failures, and `Silent` with all conditions failing. The single-element flips of the base vector are the cases with no application (Negated), the origin absent (Silent) and the birth date 19560401 (Negated).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 Satz 1 are met in the input facts. It does not model how the facts are established, the Spätaussiedler status under § 4, the filing deadline of Satz 3, the amount under Satz 2, or the payment decision of the Bundesverwaltungsamt.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
