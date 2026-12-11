# ZPO § 494a — Frist zur Klageerhebung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 494a, 608222, 608705, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Ist ein Rechtsstreit nicht anhängig, hat das Gericht nach Beendigung der Beweiserhebung auf Antrag ohne mündliche Verhandlung anzuordnen, dass der Antragsteller binnen einer zu bestimmenden Frist Klage zu erheben hat.</P><P>(2) Kommt der Antragsteller dieser Anordnung nicht nach, hat das Gericht auf Antrag durch Beschluss auszusprechen, dass er die dem Gegner entstandenen Kosten zu tragen hat. Die Entscheidung unterliegt der sofortigen Beschwerde.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 494a Abs. 1** (Anordnung der Klageerhebung durch das Gericht, wenn ein Rechtsstreit nicht anhängig ist). Satz 1 of the slice carries the conditions of the rule: `Ist ein Rechtsstreit nicht anhängig,`, `nach Beendigung der Beweiserhebung` and `auf Antrag`. The consequence (`hat das Gericht ... anzuordnen`) is not an input element. `Holds` means that the consequence applies.

Out of scope: **Abs. 2** (the decision on costs after non-compliance with the order, and its sofortige Beschwerde). The phrase `ohne mündliche Verhandlung` describes the procedural form of the decision and is not modelled as a condition. The time limit `binnen einer zu bestimmenden Frist` is set by the court and is not a numeric input.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `rechtsstreit_nicht_anhaengig` (trigger) | BOOL | `Ist ein Rechtsstreit nicht anhängig,` | `rechtsstreitNichtAnhaengig` |
| `beweiserhebung_beendet` | BOOL | `nach Beendigung der Beweiserhebung` | `beweiserhebungBeendet` |
| `auf_antrag` | BOOL | `auf Antrag` | `aufAntrag` |

`auf_antrag` is the application of the Antragsgegner (respondent) of the selbständiges Beweisverfahren: the order is directed against the Antragsteller, who must then file suit, so the request comes from the opposing party.

No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** the trigger holds, `beweiserhebung_beendet` holds and `auf_antrag` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the taking of evidence has not ended or the Antragsgegner has made no application.
- **`Silent`:** the trigger fails. A legal dispute is pending, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS494a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same proceeding with all conditions met, `Holds`, versus the same proceeding without an application, `Negated`. Only `auf_antrag` differs.
- `holds_requires_all_elements`: `Holds` forces every condition of Satz 1.
- `silent_requires_pending_dispute`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (one open element, one missing application, and both together), and `Silent` (pending dispute, and all elements false). The isolated flips from the `Holds` vector are: trigger flip gives `Silent`, `beweiserhebung_beendet` flip gives `Negated`, `auf_antrag` flip gives `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, the content of the court's order, the time limit it sets, or the consequences under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
