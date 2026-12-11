# VwGO § 67a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 67a, 100608, 101789, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Sind an einem Rechtsstreit mehr als zwanzig Personen im gleichen Interesse beteiligt, ohne durch einen Prozeßbevollmächtigten vertreten zu sein, kann das Gericht ihnen durch Beschluß aufgeben, innerhalb einer angemessenen Frist einen gemeinsamen Bevollmächtigten zu bestellen, wenn sonst die ordnungsgemäße Durchführung des Rechtsstreits beeinträchtigt wäre. Bestellen die Beteiligten einen gemeinsamen Bevollmächtigten nicht innerhalb der ihnen gesetzten Frist, kann das Gericht einen Rechtsanwalt als gemeinsamen Vertreter durch Beschluß bestellen. Die Beteiligten können Verfahrenshandlungen nur durch den gemeinsamen Bevollmächtigten oder Vertreter vornehmen. Beschlüsse nach den Sätzen 1 und 2 sind unanfechtbar.</P><P>(2) Die Vertretungsmacht erlischt, sobald der Vertreter oder der Vertretene dies dem Gericht schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle erklärt; der Vertreter kann die Erklärung nur hinsichtlich aller Vertretenen abgeben. Gibt der Vertretene eine solche Erklärung ab, so erlischt die Vertretungsmacht nur, wenn zugleich die Bestellung eines anderen Bevollmächtigten angezeigt wird.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 67a Abs. 1 Satz 1** (Bestellung eines gemeinsamen Bevollmächtigten durch Beschluss des Gerichts). The rule of Satz 1 carries three conditions: the number of persons, the absence of a Prozessbevollmächtigter, and the impairment clause (`wenn sonst die ordnungsgemäße Durchführung des Rechtsstreits beeinträchtigt wäre`). The consequence (`kann das Gericht ihnen durch Beschluß aufgeben`) is not an input element.

Out of scope: Abs. 1 Satz 2 to 4 (Bestellung durch das Gericht, Verfahrenshandlungen nur durch den gemeinsamen Vertreter, Unanfechtbarkeit) and Abs. 2 (Erlöschen der Vertretungsmacht).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `more_than_twenty_in_same_interest` (trigger) | BOOL | `mehr als zwanzig Personen im gleichen Interesse beteiligt` | `moreThanTwentyInSameInterest` |
| `not_represented_by_counsel` | BOOL | `ohne durch einen Prozeßbevollmächtigten vertreten zu sein` | `notRepresentedByCounsel` |
| `proper_conduct_impaired` | BOOL | `wenn sonst die ordnungsgemäße Durchführung des Rechtsstreits beeinträchtigt wäre` | `properConductImpaired` |

The count of persons is stated in words (`mehr als zwanzig`) and is modelled as a single Boolean fact (more than twenty persons with the same interest are party to the litigation). No integer element is used, because the registered integer kinds (EUR_CENTS, BPS, DAYS, ISO_DATE, ENUM) do not cover a count of persons.

## Verdict rule

- **`Holds`:** the trigger holds, the persons are not represented by a Prozessbevollmächtigter, and the proper conduct of the litigation would otherwise be impaired (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two conditions fails. Example: `Negated` with the impairment clause absent (`factsNotImpaired`).
- **`Silent`:** the trigger fails (twenty or fewer persons with the same interest). § 67a Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS67a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same litigation with all conditions met, `Holds`, versus the same litigation without the impairment, `Negated`. Only `properConductImpaired` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/beteiligte_gruppe.json` (the group of persons with the same interest) and `seats/gegenpartei.json` (the opposing party). `tests/mirror_cases.json` holds six cases with six distinct input vectors out of the eight possible ones: `Holds`, one isolated flip of each element from the `Holds` vector (trigger flip gives `Silent`, each condition flip gives `Negated`), `Negated` with both conditions failing, and `Silent` with all elements false.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the number of persons or the impairment of the proceedings is established, the order of the court, the appointment of a common representative, or the consequences of Abs. 1 Satz 2 to 4 and Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
