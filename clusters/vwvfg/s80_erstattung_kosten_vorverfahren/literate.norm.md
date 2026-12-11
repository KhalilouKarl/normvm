# VwVfG § 80 — Erstattung von Kosten im Vorverfahren

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 80, 198571, 200752, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Soweit der Widerspruch erfolgreich ist, hat der Rechtsträger, dessen Behörde den angefochtenen Verwaltungsakt erlassen hat, demjenigen, der Widerspruch erhoben hat, die zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendigen Aufwendungen zu erstatten. Dies gilt auch, wenn der Widerspruch nur deshalb keinen Erfolg hat, weil die Verletzung einer Verfahrens- oder Formvorschrift nach § 45 unbeachtlich ist. Soweit der Widerspruch erfolglos geblieben ist, hat derjenige, der den Widerspruch eingelegt hat, die zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendigen Aufwendungen der Behörde, die den angefochtenen Verwaltungsakt erlassen hat, zu erstatten; dies gilt nicht, wenn der Widerspruch gegen einen Verwaltungsakt eingelegt wird, der im Rahmen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">eines bestehenden oder früheren öffentlich-rechtlichen Dienst- oder Amtsverhältnisses oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">einer bestehenden oder früheren gesetzlichen Dienstpflicht oder einer Tätigkeit, die an Stelle der gesetzlichen Dienstpflicht geleistet werden kann,</LA></DD> </DL>erlassen wurde. Aufwendungen, die durch das Verschulden eines Erstattungsberechtigten entstanden sind, hat dieser selbst zu tragen; das Verschulden eines Vertreters ist dem Vertretenen zuzurechnen.</P><P>(2) Die Gebühren und Auslagen eines Rechtsanwalts oder eines sonstigen Bevollmächtigten im Vorverfahren sind erstattungsfähig, wenn die Zuziehung eines Bevollmächtigten notwendig war.</P><P>(3) Die Behörde, die die Kostenentscheidung getroffen hat, setzt auf Antrag den Betrag der zu erstattenden Aufwendungen fest; hat ein Ausschuss oder Beirat (§ 73 Abs. 2 der Verwaltungsgerichtsordnung) die Kostenentscheidung getroffen, so obliegt die Kostenfestsetzung der Behörde, bei der der Ausschuss oder Beirat gebildet ist. Die Kostenentscheidung bestimmt auch, ob die Zuziehung eines Rechtsanwalts oder eines sonstigen Bevollmächtigten notwendig war.</P><P>(4) Die Absätze 1 bis 3 gelten auch für Vorverfahren bei Maßnahmen des Richterdienstrechts.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 80 Abs. 1 Satz 1** (Kostenerstattung durch den Rechtsträger, soweit der Widerspruch erfolgreich ist). Satz 1 carries the conditions of the rule (`Soweit der Widerspruch erfolgreich ist, hat der Rechtsträger, dessen Behörde den angefochtenen Verwaltungsakt erlassen hat, demjenigen, der Widerspruch erhoben hat, die zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendigen Aufwendungen zu erstatten.`). The Verschulden sentence (`Aufwendungen, die durch das Verschulden eines Erstattungsberechtigten entstanden sind, hat dieser selbst zu tragen; das Verschulden eines Vertreters ist dem Vertretenen zuzurechnen.`) is modelled as the exclusion element `durch_verschulden_entstanden`.

Out of scope: Abs. 1 Satz 2 (extension to a `Verfahrens- oder Formvorschrift nach § 45`), Abs. 1 Satz 3 and 4 (reimbursement by the Widerspruchsführer when the objection fails, and the exception for Dienst- und Amtsverhältnisse and Dienstpflichten), Abs. 2 (fees of a Bevollmächtigter), Abs. 3 (Kostenfestsetzung), Abs. 4 (Richterdienstrecht). Amounts are not modelled: the slice states no euro amount, period or count, so every element is BOOL. `Silent` therefore means that Satz 1 is not engaged; it does not state that no reimbursement is due under another sentence.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `widerspruch_erfolgreich` (trigger) | BOOL | `Soweit der Widerspruch erfolgreich ist` | `widerspruchErfolgreich` |
| `aufwendungen_notwendig` | BOOL | `die zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendigen Aufwendungen` | `aufwendungenNotwendig` |
| `durch_verschulden_entstanden` | BOOL | `Aufwendungen, die durch das Verschulden eines Erstattungsberechtigten entstanden sind` | `durchVerschuldenEntstanden` |

The consequence (`hat der Rechtsträger ... zu erstatten`) is not an input element. `Holds` means that the conditions of Satz 1 are met and the reimbursement applies. The Verschulden element is the only negated condition: `holds` requires `not durch_verschulden_entstanden`. The attribution of a representative's fault (`das Verschulden eines Vertreters ist dem Vertretenen zuzurechnen`) is part of the same element and is not split into a separate one.

## Verdict rule

- **`Holds`:** `widerspruch_erfolgreich` and `aufwendungen_notwendig` hold, and `durch_verschulden_entstanden` does not hold (`holds` = `all` of the two positive elements and `not` of the Verschulden element).
- **`Negated`:** the trigger holds, but the expenses are not necessary or they arose through fault.
- **`Silent`:** the trigger fails. The objection is not successful, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS80`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same objection with necessary expenses and no fault, `Holds`, versus the same objection where the expenses arose through fault, `Negated`. Only `durch_verschulden_entstanden` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, `aufwendungen_notwendig`, and the absence of the Verschulden element.
- `silent_requires_no_objection`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/widerspruchsfuehrer.json` (Widerspruchsführer) and `seats/behoerde.json` (Behörde). The seat questions cover both alternatives of the necessity element (`Rechtsverfolgung` and `Rechtsverteidigung`) and both alternatives of the fault element (fault of the claimant and fault of a representative).

`tests/mirror_cases.json` holds seven cases with distinct input vectors: `Holds` (all conditions met), one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`), `Negated` (both negative conditions fail), `Silent` (all false), and `Silent` (trigger absent, other conditions present).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model the amount of the expenses, the partial success of an objection (`Soweit`), the reimbursement where an objection fails, the fees of a Bevollmächtigter, or the procedure for fixing the amount under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
