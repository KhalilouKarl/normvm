# IfSG § 8 — Zur Meldung verpflichtete Personen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 8, 80361, 83952, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>(1) Zur Meldung sind verpflichtet: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">im Fall des § 6 der feststellende Arzt sowie bei der berufs- oder gewerbsmäßigen Anwendung von In-vitro-Diagnostika, die für patientennahe Schnelltests bei Dritten verwendet werden, die feststellende Person, wenn ihr nach § 24 Absatz 1 Satz 2 oder aufgrund einer Rechtsverordnung nach § 24 Absatz 2 Satz 1 Nummer 1 die Anwendung der In-vitro-Diagnostika gestattet ist; in Einrichtungen nach § 23 Absatz 5 Satz 1 ist für die Einhaltung der Meldepflicht neben dem feststellenden Arzt auch der leitende Arzt, in Krankenhäusern mit mehreren selbständigen Abteilungen der leitende Abteilungsarzt, in Einrichtungen ohne leitenden Arzt der behandelnde Arzt verantwortlich,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">im Fall des § 7 die Leiter von Medizinaluntersuchungsämtern und sonstigen privaten oder öffentlichen Untersuchungsstellen einschließlich der Leiter von Arztpraxen mit Infektionserregerdiagnostik und Krankenhauslaboratorien sowie Zahnärzte und Tierärzte, wenn sie aufgrund einer Rechtsverordnung nach § 24 Absatz 2 Satz 1 Nummer 2 befugt sind, im Rahmen einer Labordiagnostik den direkten oder indirekten Nachweis eines Krankheitserregers zu führen,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">im Falle der §§ 6 und 7 auch die Leiter von Einrichtungen der pathologisch-anatomischen Diagnostik,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">im Falle des § 6 Absatz 1 Satz 1 Nr. 4 und im Falle des § 7 Absatz 1 Satz 1 Nummer 38 bei Tieren, mit denen Menschen Kontakt gehabt haben, auch der Tierarzt,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">im Falle des § 6 Absatz 1 Satz 1 Nr. 1, 2 und 5 und Absatz 3 auch Angehörige eines anderen Heil- oder Pflegeberufs, der für die Berufsausübung oder die Führung der Berufsbezeichnung eine staatlich geregelte Ausbildung oder Anerkennung erfordert,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">im Falle des § 6 Absatz 1 Satz 1 Nummer 3 auch die für die Durchführung der Schutzimpfung verantwortliche Person; bei Schutzimpfungen, die durch Apotheker für öffentliche Apotheken durchgeführt werden, anstelle der für die Schutzimpfung verantwortlichen Person der Leiter der öffentlichen Apotheke,</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">im Fall des § 6 Absatz 1 Satz 1 Nummer 1, 2 und 5 auch die Leiter von den in § 35 Absatz 1 Satz 1 und § 36 Absatz 1 genannten Einrichtungen und Unternehmen,</LA></DD><DT>8.</DT><DD Font="normal"><LA Size="normal">im Falle des § 6 Absatz 1 Satz 1 auch der Heilpraktiker.</LA></DD></DL></P><P>(2) Die Meldepflicht besteht nicht für Personen des Not- und Rettungsdienstes, wenn der Patient unverzüglich in eine ärztlich geleitete Einrichtung gebracht wurde. Die Meldepflicht besteht für die in Absatz 1 Nr. 5 bis 7 bezeichneten Personen nur, wenn ein Arzt nicht hinzugezogen wurde.</P><P>(3) Die Meldepflicht besteht nicht, wenn dem Meldepflichtigen ein Nachweis vorliegt, dass die Meldung bereits erfolgte und andere als die bereits gemeldeten Angaben nicht erhoben wurden. Eine Meldepflicht besteht ebenfalls nicht für Erkrankungen, bei denen der Verdacht bereits gemeldet wurde und andere als die bereits gemeldeten Angaben nicht erhoben wurden.</P><P>(4) Absatz 1 Nr. 2 gilt entsprechend für Personen, die die Untersuchung zum Nachweis von Krankheitserregern außerhalb des Geltungsbereichs dieses Gesetzes durchführen lassen.</P><P>(5) (weggefallen)</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 8 Abs. 3 Satz 1** (Entfallen der Meldepflicht bei Nachweis). The sentence `Die Meldepflicht besteht nicht, wenn dem Meldepflichtigen ein Nachweis vorliegt, dass die Meldung bereits erfolgte und andere als die bereits gemeldeten Angaben nicht erhoben wurden.` carries the conditions of the rule.

Out of scope: Abs. 1 (the list of reporting persons), Abs. 2 (Not- und Rettungsdienst and the Arzt-hinzugezogen condition), Abs. 3 Satz 2 (the parallel exemption for a reported suspicion of disease), Abs. 4 (extension to examinations outside the Gesetz) and Abs. 5.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `nachweis_vorliegt` (trigger) | BOOL | `wenn dem Meldepflichtigen ein Nachweis vorliegt` | `nachweisVorliegt` |
| `meldung_bereits_erfolgt` | BOOL | `dass die Meldung bereits erfolgte` | `meldungBereitsErfolgt` |
| `andere_angaben_nicht_erhoben` | BOOL | `andere als die bereits gemeldeten Angaben nicht erhoben wurden` | `andereAngabenNichtErhoben` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`Die Meldepflicht besteht nicht`) is not an input element. `Holds` means that the exemption conditions of Abs. 3 Satz 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, and `meldung_bereits_erfolgt` and `andere_angaben_nicht_erhoben` both hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two covered facts fails. Example: `Negated` with the report not yet made (`factsReportNotMade`).
- **`Silent`:** the trigger fails. No proof is held by the reporting person, so Abs. 3 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.IfsgS8`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same proof with both covered facts present, `Holds`, versus the same proof with `meldung_bereits_erfolgt` absent, `Negated`. Only that element differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both covered facts.
- `silent_requires_no_proof`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/party_a.json` (Meldepflichtige Person) and `seats/party_b.json` (Gesundheitsbehörde). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (both covered facts fail), `Silent` (no proof, all false), one isolated flip of the trigger from the `Holds` vector (`Silent`), and one isolated flip of each covered fact (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 Satz 1 are met in the input facts. It does not model how the proof is assessed, what information was actually collected, or the reporting procedure itself.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
