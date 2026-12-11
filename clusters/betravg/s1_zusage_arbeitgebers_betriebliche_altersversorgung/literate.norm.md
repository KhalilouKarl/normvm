# BetrAVG § 1 — Zusage des Arbeitgebers auf betriebliche Altersversorgung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betravg, § 1, 2599, 5426, d9fb83aae0b3890ebf65389e93256b9632363e9ef0a57dfec8b838f6d3078df5) -->
```xml-slice
<Content><P>(1) Werden einem Arbeitnehmer Leistungen der Alters-, Invaliditäts- oder Hinterbliebenenversorgung aus Anlass seines Arbeitsverhältnisses vom Arbeitgeber zugesagt (betriebliche Altersversorgung), gelten die Vorschriften dieses Gesetzes. Die Durchführung der betrieblichen Altersversorgung kann unmittelbar über den Arbeitgeber oder über einen der in § 1b Abs. 2 bis 4 genannten Versorgungsträger erfolgen. Der Arbeitgeber steht für die Erfüllung der von ihm zugesagten Leistungen auch dann ein, wenn die Durchführung nicht unmittelbar über ihn erfolgt.</P><P>(2) Betriebliche Altersversorgung liegt auch vor, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Arbeitgeber sich verpflichtet, bestimmte Beiträge in eine Anwartschaft auf Alters-, Invaliditäts- oder Hinterbliebenenversorgung umzuwandeln (beitragsorientierte Leistungszusage),</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Arbeitgeber sich verpflichtet, Beiträge zur Finanzierung von Leistungen der betrieblichen Altersversorgung an einen Pensionsfonds, eine Pensionskasse oder eine Direktversicherung zu zahlen und für Leistungen zur Altersversorgung das planmäßig zuzurechnende Versorgungskapital auf der Grundlage der gezahlten Beiträge (Beiträge und die daraus erzielten Erträge), mindestens die Summe der zugesagten Beiträge, soweit sie nicht rechnungsmäßig für einen biometrischen Risikoausgleich verbraucht wurden, hierfür zur Verfügung zu stellen (Beitragszusage mit Mindestleistung),</LA></DD><DT>2a.</DT><DD Font="normal"><LA>der Arbeitgeber durch Tarifvertrag oder auf Grund eines Tarifvertrages in einer Betriebs- oder Dienstvereinbarung verpflichtet wird, Beiträge zur Finanzierung von Leistungen der betrieblichen Altersversorgung an einen Pensionsfonds, eine Pensionskasse oder eine Direktversicherung nach § 22 zu zahlen; die Pflichten des Arbeitgebers nach Absatz 1 Satz 3, § 1a Absatz 4 Satz 2, den §§ 1b bis 6 und 16 sowie die Insolvenzsicherungspflicht nach dem Vierten Abschnitt bestehen nicht (reine Beitragszusage),</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">künftige Entgeltansprüche in eine wertgleiche Anwartschaft auf Versorgungsleistungen umgewandelt werden (Entgeltumwandlung) oder</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">der Arbeitnehmer Beiträge aus seinem Arbeitsentgelt zur Finanzierung von Leistungen der betrieblichen Altersversorgung an einen Pensionsfonds, eine Pensionskasse oder eine Direktversicherung leistet und die Zusage des Arbeitgebers auch die Leistungen aus diesen Beiträgen umfasst; die Regelungen für Entgeltumwandlung sind hierbei entsprechend anzuwenden, soweit die zugesagten Leistungen aus diesen Beiträgen im Wege der Kapitaldeckung finanziert werden.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

This cluster models **§ 1 Abs. 1 Satz 1** only. The operative condition sentence of that subsection is the promise of old-age, disability or survivor benefits by the employer to an employee in connection with the employment relationship. The remaining sentences of Abs. 1, and Abs. 2 to 4, are out of scope.

### Element-by-element mapping

| Element id | Kind | Words of the slice | Statutory condition |
|---|---|---|---|
| `benefit_type_old_age_disability_survivor` (E1) | BOOL | „Leistungen der Alters-, Invaliditäts- oder Hinterbliebenenversorgung" | the benefit is an old-age, disability or survivor benefit (all three alternatives) |
| `employment_related` (E2) | BOOL | „aus Anlass seines Arbeitsverhältnisses" | the benefit is granted because of the employment relationship |
| `recipient_is_employee` (E3) | BOOL | „einem Arbeitnehmer" | the benefit is promised to an employee |
| `promised_by_employer` (E4) | BOOL | „vom Arbeitgeber zugesagt" | the employer is the promisor; this is the trigger |

The consequence words of the sentence (`gelten die Vorschriften dieses Gesetzes`) are not an element. A `Holds` verdict means that the consequence applies to the modelled condition set.

### Verdict rule

- **`Silent`:** E4 is false (trigger). No employer promise is present, so § 1 Abs. 1 is not engaged.
- **`Holds`:** E4 is true and E1, E2 and E3 are all true.
- **`Negated`:** E4 is true and at least one of E1, E2, E3 is false.

### Witnesses

`core.lean` proves non-empty `silent_witness`, `negated_witness` and `holds_witness`, a `boundary_witness` (3 of 4 versus 4 of 4 satisfied elements, differing only in E2), and the structural lemmas `holds_requires_all_elements` and `silent_requires_no_promise`.

`export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

### Opposing seats

`seats/arbeitgeber.json` (promisor) and `seats/arbeitnehmer.json` (beneficiary) both map the four core fields under distinct wording. `tests/mirror_cases.json` holds seven cases: the Holds vector, one isolated flip per element (three Negated, one Silent for the trigger), an all-false Silent vector, and a second Negated vector with two elements false.

### Scope limits

- No integer element is modelled. The slice of Abs. 1 states no number, so no threshold is invented.
- Abs. 1 Satz 2 and 3, Abs. 2 (alternatives 1, 2, 2a, 3, 4), Abs. 3 and Abs. 4 are not modelled.
- The verdict describes the condition set above only. It does not decide whether a particular commitment is an occupational pension under other provisions of the Act.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
