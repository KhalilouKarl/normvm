# VwVfG § 27 — Versicherung an Eides statt

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 27, 82026, 84393, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Die Behörde darf bei der Ermittlung des Sachverhalts eine Versicherung an Eides statt nur verlangen und abnehmen, wenn die Abnahme der Versicherung über den betreffenden Gegenstand und in dem betreffenden Verfahren durch Gesetz oder Rechtsverordnung vorgesehen und die Behörde durch Rechtsvorschrift für zuständig erklärt worden ist. Eine Versicherung an Eides statt soll nur gefordert werden, wenn andere Mittel zur Erforschung der Wahrheit nicht vorhanden sind, zu keinem Ergebnis geführt haben oder einen unverhältnismäßigen Aufwand erfordern. Von eidesunfähigen Personen im Sinne des § 393 der Zivilprozessordnung darf eine eidesstattliche Versicherung nicht verlangt werden.</P><P>(2) Wird die Versicherung an Eides statt von einer Behörde zur Niederschrift aufgenommen, so sind zur Aufnahme nur der Behördenleiter, sein allgemeiner Vertreter sowie Angehörige des öffentlichen Dienstes befugt, welche die Befähigung zum Richteramt haben. Andere Angehörige des öffentlichen Dienstes kann der Behördenleiter oder sein allgemeiner Vertreter hierzu allgemein oder im Einzelfall schriftlich ermächtigen.</P><P>(3) Die Versicherung besteht darin, dass der Versichernde die Richtigkeit seiner Erklärung über den betreffenden Gegenstand bestätigt und erklärt: &quot;Ich versichere an Eides statt, dass ich nach bestem Wissen die reine Wahrheit gesagt und nichts verschwiegen habe.&quot; Bevollmächtigte und Beistände sind berechtigt, an der Aufnahme der Versicherung an Eides statt teilzunehmen.</P><P>(4) Vor der Aufnahme der Versicherung an Eides statt ist der Versichernde über die Bedeutung der eidesstattlichen Versicherung und die strafrechtlichen Folgen einer unrichtigen oder unvollständigen eidesstattlichen Versicherung zu belehren. Die Belehrung ist in der Niederschrift zu vermerken.</P><P>(5) Die Niederschrift hat ferner die Namen der anwesenden Personen sowie den Ort und den Tag der Niederschrift zu enthalten. Die Niederschrift ist demjenigen, der die eidesstattliche Versicherung abgibt, zur Genehmigung vorzulesen oder auf Verlangen zur Durchsicht vorzulegen. Die erteilte Genehmigung ist zu vermerken und von dem Versichernden zu unterschreiben. Die Niederschrift ist sodann von demjenigen, der die Versicherung an Eides statt aufgenommen hat, sowie von dem Schriftführer zu unterschreiben.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 27 Abs. 1 Satz 1 and Satz 3** (Zulässigkeit der Anforderung oder Abnahme einer Versicherung an Eides statt zur Ermittlung des Sachverhalts). Satz 1 carries the positive conditions (`nur verlangen und abnehmen, wenn …`). Satz 3 (`Von eidesunfähigen Personen … darf eine eidesstattliche Versicherung nicht verlangt werden.`) is modelled as one further Boolean condition.

Out of scope: Abs. 1 Satz 2 (`soll nur gefordert werden, wenn andere Mittel … nicht vorhanden sind, zu keinem Ergebnis geführt haben oder einen unverhältnismäßigen Aufwand erfordern`), because it is a soft `soll` rule and not a strict condition of the permission. Also out of scope: Abs. 2 (persons authorised to take the affirmation), Abs. 3 (wording of the affirmation), Abs. 4 (instruction before the affirmation) and Abs. 5 (content and signing of the record).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `affirmation_requested` (trigger) | BOOL | `Die Behörde darf bei der Ermittlung des Sachverhalts eine Versicherung an Eides statt … verlangen und abnehmen` | `affirmationRequested` |
| `provided_by_law` | BOOL | `die Abnahme der Versicherung über den betreffenden Gegenstand und in dem betreffenden Verfahren durch Gesetz oder Rechtsverordnung vorgesehen` | `providedByLaw` |
| `authority_competent_by_law` | BOOL | `die Behörde durch Rechtsvorschrift für zuständig erklärt worden ist` | `authorityCompetentByLaw` |
| `person_eidesunfaehig` | BOOL | `Von eidesunfähigen Personen im Sinne des § 393 der Zivilprozessordnung` (Satz 3) | `personEidesunfaehig` |

No element is an integer: the slice states no amount, day count or period for this subsection. The permission itself (`darf … verlangen und abnehmen`) is not an input element. `Holds` means that the conditions for the permission are met.

## Verdict rule

- **`Holds`:** the trigger holds, `provided_by_law` and `authority_competent_by_law` hold, and `person_eidesunfaehig` does not hold (`holds` = `all` of the three positive elements and `not` of the Satz 3 bar).
- **`Negated`:** the trigger holds but at least one of the Satz 1 conditions fails, or the person is eidesunfähig. Example: `Negated` with the Satz 3 bar present (`factsEidesunfaehig`).
- **`Silent`:** the trigger fails. No affirmation is requested, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS27`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same request with all conditions met, `Holds`, versus the same request for an eidesunfähige Person, `Negated`. Only `person_eidesunfaehig` differs.
- `holds_requires_all_elements`: `Holds` forces every Satz 1 condition and the absence of the Satz 3 bar.
- `silent_requires_no_request`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/behoerde.json` (Behörde) and `seats/buerger.json` (Bürger). Each seat question covers both statutory alternatives of its element (`durch Gesetz oder durch Rechtsverordnung`, and `verlangen oder abnehmen` for the trigger). `tests/mirror_cases.json` holds seven cases: `Holds`, `Silent` (no request, all false), `Silent` (trigger absent with the other conditions met), `Negated` (multiple failures), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other three flips give `Negated`).

## Scope and limits

The verdict only states whether the Satz 1 and Satz 3 conditions of Abs. 1 are met in the input facts. It does not model the subsidiarity `soll` rule of Satz 2, the way the facts are established, the content of the affirmation, or the formalities of the record under Abs. 2 to 5.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
