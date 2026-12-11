# StBerG § 8 — Werbung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 8, 90272, 91504, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Auf eigene Dienste oder Dienste Dritter zur geschäftsmäßigen Hilfeleistung in Steuersachen darf hingewiesen werden, soweit über die Tätigkeit in Form und Inhalt sachlich unterrichtet wird.</P><P>(2) Werbung, die auf die Erteilung eines Auftrags zur geschäftsmäßigen Hilfeleistung in Steuersachen im Einzelfall gerichtet ist, ist verboten. Dies gilt nicht für die Durchführung der Tätigkeiten nach § 6 Absatz 1 Nummer 1.</P><P>(3) Die in § 3 Satz 1 bezeichneten Personen und Gesellschaften dürfen auf ihre Befugnis zur Hilfeleistung in Steuersachen nach den für sie geltenden berufsrechtlichen Vorschriften hinweisen.</P><P>(4) Die in § 6 Absatz 1 Nummer 1 bezeichneten Personen dürfen auf ihre Befugnisse zur Hilfeleistung in Steuersachen hinweisen und sich als Buchhalter bezeichnen. Personen, die den anerkannten Abschluss „Geprüfter Bilanzbuchhalter/Geprüfte Bilanzbuchhalterin“, auch in Form des „Bachelor Professional in Bilanzbuchhaltung“, oder den anerkannten Abschluss „Steuerfachwirt/Steuerfachwirtin“ erworben haben, dürfen unter dieser Bezeichnung werben. Die genannten Personen dürfen dabei nicht gegen das Gesetz gegen den unlauteren Wettbewerb verstoßen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 8 Abs. 2** (Verbot der Werbung, die auf die Erteilung eines Auftrags zur geschäftsmäßigen Hilfeleistung in Steuersachen im Einzelfall gerichtet ist). Satz 1 carries the prohibition (`Werbung, die auf die Erteilung eines Auftrags zur geschäftsmäßigen Hilfeleistung in Steuersachen im Einzelfall gerichtet ist, ist verboten.`). Satz 2 carries the exception (`Dies gilt nicht für die Durchführung der Tätigkeiten nach § 6 Absatz 1 Nummer 1.`).

Out of scope: Abs. 1 (permitted Hinweis on services with factual information), Abs. 3 (notice of the Befugnis by the persons and companies named in § 3 Satz 1), Abs. 4 (Buchhalter designation and the named qualifications, including the reference to the Gesetz gegen den unlauteren Wettbewerb). § 6 Abs. 1 Nr. 1 enters only as the Boolean exception `ausnahme_durchfuehrung_6_1_1`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `werbung_steuerhilfe` (trigger) | BOOL | `Werbung` (Abs. 2 Satz 1) | `werbungSteuerhilfe` |
| `werbung_auf_einzelauftrag` | BOOL | `die auf die Erteilung eines Auftrags zur geschäftsmäßigen Hilfeleistung in Steuersachen im Einzelfall gerichtet ist` | `werbungAufEinzelauftrag` |
| `ausnahme_durchfuehrung_6_1_1` | BOOL | `Dies gilt nicht für die Durchführung der Tätigkeiten nach § 6 Absatz 1 Nummer 1` (Satz 2) | `ausnahmeDurchfuehrung` |

No element is an integer: the slice of this subsection states no amount, period or count. The consequence (`ist verboten`) is not an input element. `Holds` means that the prohibition of Abs. 2 Satz 1 applies to the advertising act.

## Verdict rule

- **`Holds`:** the trigger holds, `werbung_auf_einzelauftrag` holds, and `ausnahme_durchfuehrung_6_1_1` does not hold (`holds` = `all` of the trigger and the individual-case aim, plus `not` of the exception).
- **`Negated`:** the trigger holds but the advertising is not aimed at an individual-case order, or the Satz 2 exception applies.
- **`Silent`:** the trigger fails. No advertising for the business-like provision of tax assistance is present, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS8`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same advertising act aimed at an individual-case order, `Holds` without the Satz 2 exception versus `Negated` with it. Only `ausnahme_durchfuehrung_6_1_1` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the individual-case aim, and the absence of the exception.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/werbender.json` (Werbende Person) and `seats/aufsicht.json` (Aufsichtsstelle). Each statutory alternative of each element is covered by one seat question. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (no individual-case aim), `Negated` (exception present), `Silent` (no trigger, two variants), and an isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, the content of the advertising, the legal consequences of a breach, or the rules of Abs. 1, 3 and 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
