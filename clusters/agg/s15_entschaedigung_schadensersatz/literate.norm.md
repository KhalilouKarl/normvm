# AGG § 15 — Entschädigung und Schadensersatz

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(agg, § 15, 21856, 23497, 28f399667634fbf6e99cf0640fc286ef3c3e5d32ab1b57b45c657c7b35e322b1) -->
```xml-slice
<Content><P>(1) Bei einem Verstoß gegen das Benachteiligungsverbot ist der Arbeitgeber verpflichtet, den hierdurch entstandenen Schaden zu ersetzen. Dies gilt nicht, wenn der Arbeitgeber die Pflichtverletzung nicht zu vertreten hat.</P><P>(2) Wegen eines Schadens, der nicht Vermögensschaden ist, kann der oder die Beschäftigte eine angemessene Entschädigung in Geld verlangen. Die Entschädigung darf bei einer Nichteinstellung drei Monatsgehälter nicht übersteigen, wenn der oder die Beschäftigte auch bei benachteiligungsfreier Auswahl nicht eingestellt worden wäre.</P><P>(3) Der Arbeitgeber ist bei der Anwendung kollektivrechtlicher Vereinbarungen nur dann zur Entschädigung verpflichtet, wenn er vorsätzlich oder grob fahrlässig handelt.</P><P>(4) Ein Anspruch nach Absatz 1 oder 2 muss innerhalb einer Frist von zwei Monaten schriftlich geltend gemacht werden, es sei denn, die Tarifvertragsparteien haben etwas anderes vereinbart. Die Frist beginnt im Falle einer Bewerbung oder eines beruflichen Aufstiegs mit dem Zugang der Ablehnung und in den sonstigen Fällen einer Benachteiligung zu dem Zeitpunkt, in dem der oder die Beschäftigte von der Benachteiligung Kenntnis erlangt.</P><P>(5) Im Übrigen bleiben Ansprüche gegen den Arbeitgeber, die sich aus anderen Rechtsvorschriften ergeben, unberührt.</P><P>(6) Ein Verstoß des Arbeitgebers gegen das Benachteiligungsverbot des § 7 Abs. 1 begründet keinen Anspruch auf Begründung eines Beschäftigungsverhältnisses, Berufsausbildungsverhältnisses oder einen beruflichen Aufstieg, es sei denn, ein solcher ergibt sich aus einem anderen Rechtsgrund.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 15 Abs. 1 Satz 1 and Satz 2** (Schadensersatz bei Verstoß gegen das Benachteiligungsverbot). The other subsections are out of scope (see *Scope limits* below).

| Element (`tatbestand.elements[]`) | Kind | Statutory words (Abs. 1, verbatim slice) |
|---|---|---|
| `benachteiligungsverbot_verstossen` (trigger) | BOOL | "Bei einem Verstoß gegen das Benachteiligungsverbot" (Satz 1) |
| `schaden_entstanden` | BOOL | "den hierdurch entstandenen Schaden zu ersetzen" (Satz 1) |
| `pflichtverletzung_nicht_zu_vertreten` | BOOL | "Dies gilt nicht, wenn der Arbeitgeber die Pflichtverletzung nicht zu vertreten hat." (Satz 2, exception) |

The consequence in Satz 1 ("ist der Arbeitgeber verpflichtet … zu ersetzen") is not an input. It is the `Holds` verdict itself.

## Verdict rule

- **`Silent`:** the trigger `benachteiligungsverbot_verstossen` is false. § 15 Abs. 1 is not engaged.
- **`Holds`:** the trigger is true, `schaden_entstanden` is true, and the exception `pflichtverletzung_nicht_zu_vertreten` is false. Holds = `all[trigger, schaden_entstanden, not(pflichtverletzung_nicht_zu_vertreten)]`.
- **`Negated`:** the trigger is true but the damage element is false, or the exception element is true.

The Lean function `NormVM.Clusters.AggS15.Export.evalVerdict` (in `export.lean`) takes the three elements in the order above and returns the same verdict as the kernel rule.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no violation (Silent).
- `negated_witness`: violation without damage (Negated).
- `holds_witness`: violation with damage and no exception (Holds).
- `boundary_witness`: two inputs that differ only in `pflichtverletzung_nicht_zu_vertreten` (false gives Holds, true gives Negated).
- `holds_requires_elements` and `silent_requires_no_violation` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds six fixtures: base cases for Holds, Negated and Silent, and one isolated flip of each element from the Holds vector (damage gives Negated, trigger gives Silent, exception gives Negated).

## Opposing seats

- `seats/beschaeftigte.json` (employee, claimant): asks about the violation, the damage, and whether the employer asserts it is not responsible.
- `seats/arbeitgeber.json` (employer, defendant): asks about the violation, the damage, and whether the employer is not responsible.

Both seats map exactly the three element ids. Each element has one statutory alternative in the slice, so no alternative is dropped.

## Scope limits

Out of scope in this cluster:
- **Abs. 2:** compensation for non-pecuniary damage (`Entschädigung in Geld`), the cap of three monthly salaries for a non-hiring, and the non-hiring alternative.
- **Abs. 3:** the intent or gross negligence standard for collective agreements.
- **Abs. 4:** the two-month written assertion period (`Frist`), its start, and the collective-agreement exception.
- **Abs. 5:** claims under other statutes.
- **Abs. 6:** the exclusion of a claim to establishment of an employment relationship.

The causal link (`hierdurch`) is folded into the single BOOL `schaden_entstanden`. The verdict does not separate damage from causation. No amounts are modelled, because Abs. 1 states no numbers.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
