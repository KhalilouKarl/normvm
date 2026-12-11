# EStG § 77 — Erstattung von Kosten im Vorverfahren

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 77, 1354283, 1355518, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Soweit der Einspruch gegen die Kindergeldfestsetzung erfolgreich ist, hat die Familienkasse demjenigen, der den Einspruch erhoben hat, die zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendigen Aufwendungen zu erstatten. <SUP class="Rec">2</SUP>Dies gilt auch, wenn der Einspruch nur deshalb keinen Erfolg hat, weil die Verletzung einer Verfahrens- oder Formvorschrift nach § 126 der Abgabenordnung unbeachtlich ist. <SUP class="Rec">3</SUP>Aufwendungen, die durch das Verschulden eines Erstattungsberechtigten entstanden sind, hat dieser selbst zu tragen; das Verschulden eines Vertreters ist dem Vertretenen zuzurechnen.</P><P>(2) Die Gebühren und Auslagen eines Bevollmächtigten oder Beistandes, der nach den Vorschriften des Steuerberatungsgesetzes zur geschäftsmäßigen Hilfeleistung in Steuersachen befugt ist, sind erstattungsfähig, wenn dessen Zuziehung notwendig war.</P><P>(3) <SUP class="Rec">1</SUP>Die Familienkasse setzt auf Antrag den Betrag der zu erstattenden Aufwendungen fest. <SUP class="Rec">2</SUP>Die Kostenentscheidung bestimmt auch, ob die Zuziehung eines Bevollmächtigten oder Beistandes im Sinne des Absatzes 2 notwendig war.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 77 Abs. 1** (Erstattung der notwendigen Aufwendungen bei einem erfolgreichen Einspruch gegen die Kindergeldfestsetzung). Sentence 1 carries the rule and its trigger. Sentence 2 extends the trigger to the case in which the objection fails only because a procedural or formal error under § 126 AO is immaterial, so it is part of the same trigger element. Sentence 3 supplies the fault exclusion as a condition of the rule.

Out of scope: Abs. 2 (fees of a Bevollmächtigter or Beistand under the Steuerberatungsgesetz), Abs. 3 (fixing of the amount on application and the cost decision). The consequence named in Satz 1 (`hat die Familienkasse ... zu erstatten`) and in Satz 3 (`hat dieser selbst zu tragen`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `einspruch_erfolg_oder_unbeachtlicher_verfahrensfehler` (trigger) | BOOL | `Soweit der Einspruch gegen die Kindergeldfestsetzung erfolgreich ist` (Satz 1); `Dies gilt auch, wenn der Einspruch nur deshalb keinen Erfolg hat, weil die Verletzung einer Verfahrens- oder Formvorschrift nach § 126 der Abgabenordnung unbeachtlich ist` (Satz 2) | `einspruchErfolgOderUnbeachtlicherVerfahrensfehler` |
| `aufwendungen_notwendig` | BOOL | `die zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendigen Aufwendungen` (Satz 1) | `aufwendungenNotwendig` |
| `durch_verschulden_entstanden` | BOOL | `Aufwendungen, die durch das Verschulden eines Erstattungsberechtigten entstanden sind` and `das Verschulden eines Vertreters ist dem Vertretenen zuzurechnen` (Satz 3) | `durchVerschuldenEntstanden` |

No element is an integer: the slice states no amount, period or count for Abs. 1. The amount of the reimbursement is fixed under Abs. 3 and is not modelled.

## Verdict rule

- **`Holds`:** the trigger holds, `aufwendungen_notwendig` holds and `durch_verschulden_entstanden` does not hold (`holds` = `all` of the trigger, the necessity element and `not` of the fault element).
- **`Negated`:** the trigger holds but the expenses were not necessary, or they arose through fault.
- **`Silent`:** the trigger fails. Neither a successful objection nor an immaterial procedural error under § 126 AO is present, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS77`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same objection with necessary expenses, `Holds`, versus the same objection with expenses that were not necessary, `Negated`. Only `aufwendungen_notwendig` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the necessity of the expenses and the absence of fault.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/einspruchsfuehrer.json` (Einspruchsführer) and `seats/familienkasse.json` (Familienkasse). Each seat question covers both alternatives of the trigger (successful objection; immaterial error under § 126 AO) and both fault alternatives of Satz 3 (own fault; fault of a representative). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (all false), a second `Silent` with the trigger absent and fault present, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; the necessity flip and the fault flip give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not decide whether an objection is successful, whether a procedural error is immaterial under § 126 AO, whether an expense was necessary in a particular case, or the amount to be reimbursed under Abs. 3. It does not model the fees under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
