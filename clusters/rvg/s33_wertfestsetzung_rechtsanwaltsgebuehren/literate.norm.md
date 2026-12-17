# RVG § 33 — Wertfestsetzung für die Rechtsanwaltsgebühren

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(rvg, § 33, 85126, 89272, be5571d1735031133f154071b08a77ccdb89f3e047330ed057a494dfd128f5d1) -->
```xml-slice
<Content><P>(1) Berechnen sich die Gebühren in einem gerichtlichen Verfahren nicht nach dem für die Gerichtsgebühren maßgebenden Wert oder fehlt es an einem solchen Wert, setzt das Gericht des Rechtszugs den Wert des Gegenstands der anwaltlichen Tätigkeit auf Antrag durch Beschluss selbstständig fest.</P><P>(2) Der Antrag ist erst zulässig, wenn die Vergütung fällig ist. Antragsberechtigt sind der Rechtsanwalt, der Auftraggeber, ein erstattungspflichtiger Gegner und in den Fällen des § 45 die Staatskasse.</P><P>(3) Gegen den Beschluss nach Absatz 1 können die Antragsberechtigten Beschwerde einlegen, wenn der Wert des Beschwerdegegenstands 300 Euro übersteigt. Die Beschwerde ist auch zulässig, wenn sie das Gericht, das die angefochtene Entscheidung erlassen hat, wegen der grundsätzlichen Bedeutung der zur Entscheidung stehenden Frage in dem Beschluss zulässt. Die Beschwerde ist nur zulässig, wenn sie innerhalb von zwei Wochen nach Zustellung der Entscheidung eingelegt wird.</P><P>(4) Soweit das Gericht die Beschwerde für zulässig und begründet hält, hat es ihr abzuhelfen; im Übrigen ist die Beschwerde unverzüglich dem Beschwerdegericht vorzulegen. Beschwerdegericht ist das nächsthöhere Gericht, in Zivilsachen der in § 119 Absatz 1 Nummer 1 des Gerichtsverfassungsgesetzes bezeichneten Art jedoch das Oberlandesgericht. Eine Beschwerde an einen obersten Gerichtshof des Bundes findet nicht statt. Das Beschwerdegericht ist an die Zulassung der Beschwerde gebunden; die Nichtzulassung ist unanfechtbar.</P><P>(5) War der Beschwerdeführer ohne sein Verschulden verhindert, die Frist einzuhalten, ist ihm auf Antrag von dem Gericht, das über die Beschwerde zu entscheiden hat, Wiedereinsetzung in den vorigen Stand zu gewähren, wenn er die Beschwerde binnen zwei Wochen nach der Beseitigung des Hindernisses einlegt und die Tatsachen, welche die Wiedereinsetzung begründen, glaubhaft macht. Ein Fehlen des Verschuldens wird vermutet, wenn eine Rechtsbehelfsbelehrung unterblieben oder fehlerhaft ist. Nach Ablauf eines Jahres, von dem Ende der versäumten Frist an gerechnet, kann die Wiedereinsetzung nicht mehr beantragt werden. Gegen die Ablehnung der Wiedereinsetzung findet die Beschwerde statt. Sie ist nur zulässig, wenn sie innerhalb von zwei Wochen eingelegt wird. Die Frist beginnt mit der Zustellung der Entscheidung. Absatz 4 Satz 1 bis 3 gilt entsprechend.</P><P>(6) Die weitere Beschwerde ist nur zulässig, wenn das Landgericht als Beschwerdegericht entschieden und sie wegen der grundsätzlichen Bedeutung der zur Entscheidung stehenden Frage in dem Beschluss zugelassen hat. Sie kann nur darauf gestützt werden, dass die Entscheidung auf einer Verletzung des Rechts beruht; die §§ 546 und 547 der Zivilprozessordnung gelten entsprechend. Über die weitere Beschwerde entscheidet das Oberlandesgericht. Absatz 3 Satz 3, Absatz 4 Satz 1 und 4 und Absatz 5 gelten entsprechend.</P><P>(7) Anträge und Erklärungen können ohne Mitwirkung eines Bevollmächtigten schriftlich eingereicht oder zu Protokoll der Geschäftsstelle abgegeben werden; § 129a der Zivilprozessordnung gilt entsprechend. Für die Bevollmächtigung gelten die Regelungen der für das zugrunde liegende Verfahren geltenden Verfahrensordnung entsprechend. Die Beschwerde ist bei dem Gericht einzulegen, dessen Entscheidung angefochten wird.</P><P>(8) Das Gericht entscheidet über den Antrag durch eines seiner Mitglieder als Einzelrichter; dies gilt auch für die Beschwerde, wenn die angefochtene Entscheidung von einem Einzelrichter oder einem Rechtspfleger erlassen wurde. Der Einzelrichter überträgt das Verfahren der Kammer oder dem Senat, wenn die Sache besondere Schwierigkeiten tatsächlicher oder rechtlicher Art aufweist oder die Rechtssache grundsätzliche Bedeutung hat. Das Gericht entscheidet jedoch immer ohne Mitwirkung ehrenamtlicher Richter. Auf eine erfolgte oder unterlassene Übertragung kann ein Rechtsmittel nicht gestützt werden.</P><P>(9) Das Verfahren über den Antrag ist gebührenfrei. Kosten werden nicht erstattet; dies gilt auch im Verfahren über die Beschwerde.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 33 Abs. 1** (the value determination by the court of the instance, where the fees are not computed from the value decisive for court fees or such a value is missing). Abs. 2 to 9 are out of scope and are not modelled in this cluster.

| Element id | Statutory words (verbatim, Abs. 1) |
|---|---|
| `in_court_proceeding` | "in einem gerichtlichen Verfahren" |
| `fees_not_court_value_based_or_missing` | "nicht nach dem für die Gerichtsgebühren maßgebenden Wert" (alternative 1) and "fehlt es an einem solchen Wert" (alternative 2) |
| `on_application` | "auf Antrag" |

The element `fees_not_court_value_based_or_missing` is one Boolean that is true when either alternative holds. Both alternatives are covered by the seat questions.

The legal consequence in the slice, "setzt das Gericht des Rechtszugs den Wert des Gegenstands der anwaltlichen Tätigkeit auf Antrag durch Beschluss selbstständig fest", is not an input. `Holds` means that this consequence applies.

## Verdict rule

- **Trigger:** `fees_not_court_value_based_or_missing`. If it is false, the verdict is **Silent** (§ 33 Abs. 1 is not engaged).
- **Holds:** all three elements are true.
- **Negated:** the trigger is true and at least one of `in_court_proceeding` or `on_application` is false.

No integer element is used, because Abs. 1 states no number.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds vector and the same vector with `on_application` flipped (Holds versus Negated).
- `holds_requires_all_elements` and `silent_requires_no_fee_condition` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/antragsteller.json` (applicant side) and `seats/gericht.json` (court of the instance) map the same three core fields. Both seats cover every alternative of `fees_not_court_value_based_or_missing`.

## Scope limits

- Abs. 2: admissibility once the fee is due, and the list of persons entitled to apply. Not modelled.
- Abs. 3 to 6: complaint and further complaint against the decision, including amounts and time limits. Not modelled.
- Abs. 7: form of applications and declarations. Not modelled.
- Abs. 8: single judge and transfer. Not modelled.
- Abs. 9: fee-free procedure and cost rules. Not modelled.

## Doctrinal notes

No doctrinal split was recorded in `registers/forks.json` for this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
