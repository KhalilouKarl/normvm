# FamGKG § 57 — Erinnerung gegen den Kostenansatz, Beschwerde

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famgkg, § 57, 75640, 78004, 2e8974b9acf3e4e385f40006eedf66e534651a482eab424d85894f6d456c9cd3) -->
```xml-slice
<Content><P>(1) Über Erinnerungen des Kostenschuldners und der Staatskasse gegen den Kostenansatz entscheidet das Gericht, bei dem die Kosten angesetzt sind. War das Verfahren im ersten Rechtszug bei mehreren Gerichten anhängig, ist das Gericht, bei dem es zuletzt anhängig war, auch insoweit zuständig, als Kosten bei den anderen Gerichten angesetzt worden sind.</P><P>(2) Gegen die Entscheidung des Familiengerichts über die Erinnerung findet die Beschwerde statt, wenn der Wert des Beschwerdegegenstands 300 Euro übersteigt. Die Beschwerde ist auch zulässig, wenn sie das Familiengericht, das die angefochtene Entscheidung erlassen hat, wegen der grundsätzlichen Bedeutung der zur Entscheidung stehenden Frage in dem Beschluss zulässt.</P><P>(3) Soweit das Familiengericht die Beschwerde für zulässig und begründet hält, hat es ihr abzuhelfen; im Übrigen ist die Beschwerde unverzüglich dem Oberlandesgericht vorzulegen. Das Oberlandesgericht ist an die Zulassung der Beschwerde gebunden; die Nichtzulassung ist unanfechtbar.</P><P>(4) Anträge und Erklärungen können ohne Mitwirkung eines Rechtsanwalts schriftlich eingereicht oder zu Protokoll der Geschäftsstelle abgegeben werden; § 129a der Zivilprozessordnung gilt entsprechend. Für die Bevollmächtigung gelten die Regelungen des Gesetzes über das Verfahren in Familiensachen und in den Angelegenheiten der freiwilligen Gerichtsbarkeit entsprechend. Die Erinnerung ist bei dem Gericht einzulegen, das für die Entscheidung über die Erinnerung zuständig ist. Die Beschwerde ist bei dem Familiengericht einzulegen.</P><P>(5) Das Gericht entscheidet über die Erinnerung und die Beschwerde durch eines seiner Mitglieder als Einzelrichter. Der Einzelrichter überträgt das Verfahren dem Senat, wenn die Sache besondere Schwierigkeiten tatsächlicher oder rechtlicher Art aufweist oder die Rechtssache grundsätzliche Bedeutung hat.</P><P>(6) Erinnerung und Beschwerde haben keine aufschiebende Wirkung. Das Gericht oder das Beschwerdegericht kann auf Antrag oder von Amts wegen die aufschiebende Wirkung ganz oder teilweise anordnen; ist nicht der Einzelrichter zur Entscheidung berufen, entscheidet der Vorsitzende des Gerichts.</P><P>(7) Entscheidungen des Oberlandesgerichts sind unanfechtbar.</P><P>(8) Die Verfahren sind gebührenfrei. Kosten werden nicht erstattet.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 57 Abs. 2 Satz 1 and Satz 2** (Statthaftigkeit der Beschwerde gegen die Entscheidung des Familiengerichts über die Erinnerung, bei einem Wert des Beschwerdegegenstands von mehr als 300 Euro oder bei Zulassung durch das Familiengericht). Out of scope: Abs. 1 (Zuständigkeit für die Erinnerung), Abs. 3 (Abhilfe und Vorlage an das Oberlandesgericht), Abs. 4 (Form und Bevollmächtigung), Abs. 5 (Einzelrichter und Senat), Abs. 6 (aufschiebende Wirkung), Abs. 7 (Unanfechtbarkeit der Entscheidungen des Oberlandesgerichts) and Abs. 8 (Gebührenfreiheit). The legal consequence of Satz 1 („findet die Beschwerde statt“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 2) | Kind | Role |
|---|---|---|---|
| `entscheidung_familiengericht_erinnerung` | „Gegen die Entscheidung des Familiengerichts über die Erinnerung“ | BOOL | `trigger` |
| `beschwerdewert_cents` | „wenn der Wert des Beschwerdegegenstands 300 Euro übersteigt“ | EUR_CENTS (0 to 100000000) | condition in `holds`, threshold 30000 cents with `gt` |
| `zulassung_durch_familiengericht` | „wegen der grundsätzlichen Bedeutung der zur Entscheidung stehenden Frage in dem Beschluss zulässt“ | BOOL | alternative condition in `holds` |

The amount is stated in the slice as 300 Euro and is stored in euro cents, so the threshold is 30000 cents. The threshold is strict („übersteigt“): exactly 30000 cents does not satisfy the element. The admission by the family court is a separate alternative in Satz 2 and is modelled as its own Boolean element. The Holds rule is `trigger AND (beschwerdewert_cents > 30000 OR zulassung_durch_familiengericht)`.

## Verdict rule

- **`Silent`:** `entscheidung_familiengericht_erinnerung` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and either `beschwerdewert_cents` is greater than 30000 or `zulassung_durch_familiengericht` is true.
- **`Negated`:** the trigger is true, but the amount is at most 30000 cents and the family court has not admitted the appeal.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: two Holds vectors (by amount and by admission), two Negated vectors (the threshold boundary and the admission flip), two Silent vectors, and one Holds vector with both alternatives true. The isolated flips are: the trigger flip from the amount Holds vector (C5), the threshold flip 30001 to 30000 (C4), and the admission flip from the admission Holds vector (C3).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness`, `holds_by_admission_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the amount 30001 cents gives Holds, and the same case with 30000 cents gives Negated.
- `holds_requires_trigger` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/beschwerdefuehrer.json` (beschwerdeführende Person) and `seats/familiengericht.json` (Familiengericht) map the same three core fields. The trigger question on each seat names the decision on the Erinnerung. The amount question names the threshold of 300 Euro. The admission question names the Beschluss and the grundsätzliche Bedeutung alternative.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
