# ZPO § 149 — Aussetzung bei Verdacht einer Straftat

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 149, 300283, 300763, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Das Gericht kann, wenn sich im Laufe eines Rechtsstreits der Verdacht einer Straftat ergibt, deren Ermittlung auf die Entscheidung von Einfluss ist, die Aussetzung der Verhandlung bis zur Erledigung des Strafverfahrens anordnen.</P><P>(2) Das Gericht hat die Verhandlung auf Antrag einer Partei fortzusetzen, wenn seit der Aussetzung ein Jahr vergangen ist. Dies gilt nicht, wenn gewichtige Gründe für die Aufrechterhaltung der Aussetzung sprechen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 149 Abs. 2** (Fortsetzung der ausgesetzten Verhandlung auf Antrag einer Partei). Sentence 1 carries the trigger and the time condition (`Das Gericht hat die Verhandlung auf Antrag einer Partei fortzusetzen, wenn seit der Aussetzung ein Jahr vergangen ist.`). Sentence 2 carries the exception (`Dies gilt nicht, wenn gewichtige Gründe für die Aufrechterhaltung der Aussetzung sprechen.`).

Out of scope: Abs. 1 (the discretionary order of the suspension, including the element `Ermittlung ... auf die Entscheidung von Einfluss`, the reference to the Strafverfahren and the suspension period). The suspension referred to by `seit der Aussetzung` is presupposed and not modelled as an element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `antrag_einer_partei` (trigger) | BOOL | `auf Antrag einer Partei` (Abs. 2 Satz 1) | `antragEinerPartei` |
| `ein_jahr_seit_aussetzung_vergangen` | BOOL | `wenn seit der Aussetzung ein Jahr vergangen ist` (Abs. 2 Satz 1) | `einJahrVergangen` |
| `gewichtige_gruende_fuer_aufrechterhaltung` | BOOL | `Dies gilt nicht, wenn gewichtige Gründe für die Aufrechterhaltung der Aussetzung sprechen.` (Abs. 2 Satz 2, exception) | `gewichtigeGruende` |

No element is an integer: the period is stated in years and is therefore modelled as the Boolean `ein_jahr_seit_aussetzung_vergangen`. The consequence (`hat die Verhandlung fortzusetzen`) is not an input element. `Holds` means that the consequence of Abs. 2 applies.

## Verdict rule

- **`Holds`:** the trigger holds, `ein_jahr_seit_aussetzung_vergangen` holds, and `gewichtige_gruende_fuer_aufrechterhaltung` does not hold (`holds` = `all` of the trigger and the year element, and `not` of the exception).
- **`Negated`:** the trigger holds but the one-year period has not passed or the exception applies. Example: `Negated` with the exception present (`factsExcepted`).
- **`Silent`:** the trigger fails. No party has applied, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS149`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same suspended hearing with all conditions met, `Holds`, versus the same hearing with the one-year period not yet passed, `Negated`. Only `ein_jahr_seit_aussetzung_vergangen` differs.
- `holds_requires_all_elements`: `Holds` forces the application, the passing of one year and the absence of the exception.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/gegenpartei.json` (Gegenpartei). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no application, all false), an isolated trigger flip (`Silent`), an isolated year flip (`Negated`), an isolated exception flip (`Negated`), and one further `Silent` vector with the trigger absent.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, the discretionary order under Abs. 1, the reasons weighed under the exception, or the procedural consequences of a resumption.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
