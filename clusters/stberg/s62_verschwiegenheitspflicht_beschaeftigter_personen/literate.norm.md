# StBerG § 62 — Verschwiegenheitspflicht beschäftigter Personen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 62, 223400, 224607, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>Steuerberater und Steuerbevollmächtigte haben die von ihnen beschäftigten Personen in Textform zur Verschwiegenheit zu verpflichten und sie dabei über die strafrechtlichen Folgen einer Pflichtverletzung zu belehren. Zudem haben sie bei ihnen in geeigneter Weise auf die Einhaltung der Verschwiegenheitspflicht hinzuwirken. Den von dem Steuerberater oder Steuerbevollmächtigten beschäftigten Personen stehen die Personen gleich, die im Rahmen einer berufsvorbereitenden Tätigkeit oder einer sonstigen Hilfstätigkeit an seiner beruflichen Tätigkeit mitwirken. Satz 1 gilt nicht für angestellte Personen, die im Hinblick auf die Verschwiegenheitspflicht den gleichen Anforderungen wie der Steuerberater oder Steuerbevollmächtigte unterliegen. Hat sich ein Steuerberater oder Steuerbevollmächtigter mit anderen Personen, die im Hinblick auf die Verschwiegenheitspflicht den gleichen Anforderungen unterliegen wie er, zur gemeinschaftlichen Berufsausübung zusammengeschlossen und besteht zu den beschäftigten Personen ein einheitliches Beschäftigungsverhältnis, so genügt auch der Nachweis, dass eine andere dieser Personen die Verpflichtung nach Satz 1 vorgenommen hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 62 Satz 1 with the exception in Satz 2 and the extension in Satz 3** (the duty to bind employed persons to confidentiality, and the exception for employees who are subject to the same requirements). Satz 1 names the persons (`die von ihnen beschäftigten Personen`) and the duty (`zur Verschwiegenheit zu verpflichten`). Satz 3 extends the persons to those who take part in pre-professional or auxiliary activity (`berufsvorbereitende Tätigkeit oder sonstige Hilfstätigkeit`). Satz 2 (`Satz 1 gilt nicht für angestellte Personen, …`) is the exception.

Out of scope: the duty sentences of Satz 1 and the sentence `Zudem haben sie … hinzuwirken` (`in Textform … zu belehren`, `hinzuwirken`), which are duties of the tax adviser and not conditions on the person, and the final sentence (joint practice, `gemeinschaftliche Berufsausübung`, and the proof that another person has given the undertaking). The final sentence modifies what counts as proof and is not modelled. The content of the criminal consequences referred to in the slice is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `in_scope_person` (trigger) | BOOL | `die von ihnen beschäftigten Personen` (Satz 1), or `Den von dem Steuerberater oder Steuerbevollmächtigten beschäftigten Personen stehen die Personen gleich, die im Rahmen einer berufsvorbereitenden Tätigkeit oder einer sonstigen Hilfstätigkeit … mitwirken` (Satz 3) | `inScopePerson` |
| `angestellte_person` | BOOL | `angestellte Personen` (Satz 2) | `angestelltePerson` |
| `same_confidentiality_standard` | BOOL | `die im Hinblick auf die Verschwiegenheitspflicht den gleichen Anforderungen wie der Steuerberater oder Steuerbevollmächtigte unterliegen` (Satz 2) | `sameConfidentialityStandard` |

No element is an integer: the slice states no amount, period or count for this subsection. The duty itself (`zu verpflichten`, `zu belehren`) is not an input element. `Holds` means that the duty of Satz 1 applies to the person.

## Verdict rule

- **`Holds`:** `in_scope_person` holds and the Satz 2 exception does not hold. The exception needs both `angestellte_person` and `same_confidentiality_standard` (`holds` = `all` of the trigger and `not` of `all` of the two exception elements).
- **`Negated`:** `in_scope_person` holds and the exception applies (both `angestellte_person` and `same_confidentiality_standard` hold).
- **`Silent`:** `in_scope_person` fails. The person is neither employed by the tax adviser nor treated as equal under Satz 3, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS62`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: an employee subject to the same standard (`Negated`) versus the same person without that standard (`Holds`). Only `same_confidentiality_standard` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and the absence of the joint exception.
- `silent_requires_no_scope`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/berufstraeger.json` (the tax adviser or tax agent who employs the person) and `seats/berufsaufsicht.json` (the professional supervisory body reviewing the employment). `tests/mirror_cases.json` holds six cases with six distinct input vectors: `Holds` (in-scope person who is neither an employee nor under the same standard), `Negated` (employee under the same standard), `Silent` (trigger absent, with and without the exception elements), and `Holds` with only one of the two exception elements. The isolated flips are: the trigger flipped from the `Holds` vector gives `Silent`; the trigger flipped from the `Negated` vector gives `Silent` with the exception elements still set; for the two exception elements, the flips start from the `Negated` vector, since a single flip from a `Holds` vector of this conjunctive exception does not change the verdict.

## Scope and limits

The verdict only states whether the duty of Satz 1 applies to the person given the input facts. It does not model how the employment or the equal standard is established, the content of the confidentiality duty, the form of the undertaking, or the joint-practice proof rule of the final sentence.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
