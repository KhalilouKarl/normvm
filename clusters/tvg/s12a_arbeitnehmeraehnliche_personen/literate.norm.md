# TVG § 12a — Arbeitnehmerähnliche Personen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tvg, § 12a, 19602, 21891, 3fbea7dba027779232f044a844ca78ca427edfbd23a525bc11500fbb36fc9f8f) -->
```xml-slice
<Content><P>(1) Die Vorschriften dieses Gesetzes gelten entsprechend <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">für Personen, die wirtschaftlich abhängig und vergleichbar einem Arbeitnehmer sozial schutzbedürftig sind (arbeitnehmerähnliche Personen), wenn sie auf Grund von Dienst- oder Werkverträgen für andere Personen tätig sind, die geschuldeten Leistungen persönlich und im wesentlichen ohne Mitarbeit von Arbeitnehmern erbringen und<DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">überwiegend für eine Person tätig sind oder</LA></DD> <DT>b)</DT><DD Font="normal"><LA Size="normal">ihnen von einer Person im Durchschnitt mehr als die Hälfte des Entgelts zusteht, das ihnen für ihre Erwerbstätigkeit insgesamt zusteht; ist dies nicht voraussehbar, so sind für die Berechnung, soweit im Tarifvertrag nichts anderes vereinbart ist, jeweils die letzten sechs Monate, bei kürzerer Dauer der Tätigkeit dieser Zeitraum, maßgebend,</LA></DD> </DL></LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">für die in Nummer 1 genannten Personen, für die die arbeitnehmerähnlichen Personen tätig sind, sowie für die zwischen ihnen und den arbeitnehmerähnlichen Personen durch Dienst- oder Werkverträge begründeten Rechtsverhältnisse.</LA></DD> </DL> </P><P>(2) Mehrere Personen, für die arbeitnehmerähnliche Personen tätig sind, gelten als eine Person, wenn diese mehreren Personen nach der Art eines Konzerns (§ 18 des Aktiengesetzes) zusammengefaßt sind oder zu einer zwischen ihnen bestehenden Organisationsgemeinschaft oder nicht nur vorübergehenden Arbeitsgemeinschaft gehören.</P><P>(3) Die Absätze 1 und 2 finden auf Personen, die künstlerische, schriftstellerische oder journalistische Leistungen erbringen, sowie auf Personen, die an der Erbringung, insbesondere der technischen Gestaltung solcher Leistungen unmittelbar mitwirken, auch dann Anwendung, wenn ihnen abweichend von Absatz 1 Nr. 1 Buchstabe b erster Halbsatz von einer Person im Durchschnitt mindestens ein Drittel des Entgelts zusteht, das ihnen für ihre Erwerbstätigkeit insgesamt zusteht.</P><P>(4) Die Vorschrift findet keine Anwendung auf Handelsvertreter im Sinne des § 84 des Handelsgesetzbuchs.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 12a Abs. 1 Nr. 1** (Geltung der Vorschriften entsprechend für arbeitnehmerähnliche Personen). The sentence `für Personen, die wirtschaftlich abhängig und vergleichbar einem Arbeitnehmer sozial schutzbedürftig sind (arbeitnehmerähnliche Personen), wenn sie auf Grund von Dienst- oder Werkverträgen für andere Personen tätig sind, die geschuldeten Leistungen persönlich und im wesentlichen ohne Mitarbeit von Arbeitnehmern erbringen und` carries the conditions; the Buchstaben a and b are the alternatives of the last condition.

Out of scope: Abs. 1 Nr. 2 (persons for whom the arbeitnehmerähnlichen Personen work and the contracts between them), Abs. 2 (Konzern and Organisationsgemeinschaft grouping), Abs. 3 (artistic, literary and journalistic services with the one-third threshold), Abs. 4 (Handelsvertreter under § 84 HGB). The calculation rule in Abs. 1 Nr. 1 Buchstabe b (the last six months, or the shorter period, unless a collective agreement provides otherwise) is not modelled: the element is a Boolean fact that is supplied as an input.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `contract_work_for_others` (trigger) | BOOL | `wenn sie auf Grund von Dienst- oder Werkverträgen für andere Personen tätig sind` | `contractWorkForOthers` |
| `economically_dependent_socially_needy` | BOOL | `Personen, die wirtschaftlich abhängig und vergleichbar einem Arbeitnehmer sozial schutzbedürftig sind` | `economicallyDependentSociallyNeedy` |
| `services_personal_no_employees` | BOOL | `die geschuldeten Leistungen persönlich und im wesentlichen ohne Mitarbeit von Arbeitnehmern erbringen` | `servicesPersonalNoEmployees` |
| `dependent_on_one_person` | BOOL | `überwiegend für eine Person tätig sind oder` (Buchstabe a) and `ihnen von einer Person im Durchschnitt mehr als die Hälfte des Entgelts zusteht` (Buchstabe b) | `dependentOnOnePerson` |

The last element combines the two alternatives of Buchstabe a and Buchstabe b into one Boolean input: it is `true` when at least one of the two alternatives applies. The alternatives are kept separate in the seat questions. No element is an integer: the slice states no amount, count or day period that the verdict uses directly. The consequence (`gelten entsprechend`) is not an input element. `Holds` means that the conditions of Abs. 1 Nr. 1 are met.

## Verdict rule

- **`Holds`:** `contract_work_for_others`, `economically_dependent_socially_needy`, `services_personal_no_employees` and `dependent_on_one_person` all hold.
- **`Negated`:** the trigger holds but at least one of the three conditions fails.
- **`Silent`:** the trigger fails. No work on Dienst- or Werkverträgen for other persons, so Abs. 1 Nr. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.TvgS12a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same person with all conditions met, `Holds`, versus the same person without the dependence on one person, `Negated`. Only `dependent_on_one_person` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_contract_work`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/auftragnehmer.json` (the person who performs the services) and `seats/auftraggeber.json` (the person for whom the services are performed). Each seat question covers both alternatives of `dependent_on_one_person`. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (several failures), two `Silent` cases (no contract work, and trigger absent with other conditions true), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other three give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Nr. 1 are met in the input facts. It does not establish the facts, does not model the six-month calculation of Buchstabe b, the one-third threshold of Abs. 3, or the Nr. 2 extension to the contracting persons, and does not decide whether the protective provisions of the Tarifvertragsgesetz apply to a particular contract.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
