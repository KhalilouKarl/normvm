# SGG § 193 — Kostenbegriff (Abs. 2)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 193, 230328, 231048, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Das Gericht hat im Urteil zu entscheiden, ob und in welchem Umfang die Beteiligten einander Kosten zu erstatten haben. Ist ein Mahnverfahren vorausgegangen (§ 182a), entscheidet das Gericht auch, welcher Beteiligte die Gerichtskosten zu tragen hat. Das Gericht entscheidet auf Antrag durch Beschluß, wenn das Verfahren anders beendet wird.</P><P>(2) Kosten sind die zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendigen Aufwendungen der Beteiligten.</P><P>(3) Die gesetzliche Vergütung eines Rechtsanwalts oder Rechtsbeistands ist stets erstattungsfähig.</P><P>(4) Nicht erstattungsfähig sind die Aufwendungen der in § 184 Abs. 1 genannten Gebührenpflichtigen.</P></Content>
```

## Modelled subsection

The model covers **§ 193 Abs. 2** only (Kosten sind die zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendigen Aufwendungen der Beteiligten). Abs. 1 (Kostenentscheidung im Urteil, Mahnverfahren, Beschluss), Abs. 3 (gesetzliche Vergütung eines Rechtsanwalts oder Rechtsbeistands) and Abs. 4 (Aufwendungen der in § 184 Abs. 1 genannten Gebührenpflichtigen) are out of scope and are not modelled.

## Tatbestand → elements

| Element id | Kind | Statutory words in the slice (Abs. 2) | Role |
|---|---|---|---|
| `expenditure_incurred` | BOOL | "Kosten sind die ... Aufwendungen" | trigger: Silent when false |
| `incurred_by_party` | BOOL | "Aufwendungen der Beteiligten" | condition |
| `necessary_for_pursuit` | BOOL | "zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendigen" | condition |

The model has no integer element. The slice of § 193 states no number, amount, period or percentage that bears on Abs. 2.

## Verdict rule

- **`Silent`:** `expenditure_incurred` is false. No expenditure is present, so the Abs. 2 definition is not engaged.
- **`Holds`:** `expenditure_incurred`, `incurred_by_party` and `necessary_for_pursuit` all hold. The expenditure falls under the Abs. 2 definition of Kosten.
- **`Negated`:** `expenditure_incurred` holds but `incurred_by_party` or `necessary_for_pursuit` fails.

The verdict states only whether an expenditure meets the Abs. 2 definition of Kosten. It does not decide whether Kosten are erstattungsfähig, which depends on Abs. 1, Abs. 3 and Abs. 4 and on the court's decision. The legal consequence is not an input element.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.SggS193`, imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: two inputs that differ only in `necessary_for_pursuit` (false gives Negated, true gives Holds).
- `holds_requires_all_elements` and `silent_requires_no_expenditure` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Mirror seats

`seats/klaeger.json` and `seats/beklagter.json` project the same three core fields under the same meaning, with different wording for the two parties. `tests/mirror_cases.json` holds seven fixtures covering Holds, Negated, Silent and each single-element boundary.

## Scope and open points

- Only the three Abs. 2 conditions are inputs. Abs. 1 and Abs. 3 and 4 are not modelled.
- "Aufwendungen der Beteiligten" and "notwendig" leave room for interpretation in case law. This cluster takes them as Boolean inputs and does not decide them.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
