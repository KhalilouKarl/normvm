# FGO § 100 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(fgo, § 100, 115519, 118492, 0ca08cc0abd790da04ce3d8f7707950c8e837234a28a50669a02118729abcafe) -->
```xml-slice
<Content><P>(1) Soweit ein angefochtener Verwaltungsakt rechtswidrig und der Kläger dadurch in seinen Rechten verletzt ist, hebt das Gericht den Verwaltungsakt und die etwaige Entscheidung über den außergerichtlichen Rechtsbehelf auf; die Finanzbehörde ist an die rechtliche Beurteilung gebunden, die der Aufhebung zugrunde liegt, an die tatsächliche so weit, als nicht neu bekannt werdende Tatsachen und Beweismittel eine andere Beurteilung rechtfertigen. Ist der Verwaltungsakt schon vollzogen, so kann das Gericht auf Antrag auch aussprechen, dass und wie die Finanzbehörde die Vollziehung rückgängig zu machen hat. Dieser Ausspruch ist nur zulässig, wenn die Behörde dazu in der Lage und diese Frage spruchreif ist. Hat sich der Verwaltungsakt vorher durch Zurücknahme oder anders erledigt, so spricht das Gericht auf Antrag durch Urteil aus, dass der Verwaltungsakt rechtswidrig gewesen ist, wenn der Kläger ein berechtigtes Interesse an dieser Feststellung hat.</P><P>(2) Begehrt der Kläger die Änderung eines Verwaltungsakts, der einen Geldbetrag festsetzt oder eine darauf bezogene Feststellung trifft, kann das Gericht den Betrag in anderer Höhe festsetzen oder die Feststellung durch eine andere ersetzen. Erfordert die Ermittlung des festzusetzenden oder festzustellenden Betrags einen nicht unerheblichen Aufwand, kann das Gericht die Änderung des Verwaltungsakts durch Angabe der zu Unrecht berücksichtigten oder nicht berücksichtigten tatsächlichen oder rechtlichen Verhältnisse so bestimmen, dass die Behörde den Betrag auf Grund der Entscheidung errechnen kann. Die Behörde teilt den Beteiligten das Ergebnis der Neuberechnung unverzüglich formlos mit; nach Rechtskraft der Entscheidung ist der Verwaltungsakt mit dem geänderten Inhalt neu bekannt zu geben.</P><P>(3) Hält das Gericht eine weitere Sachaufklärung für erforderlich, kann es, ohne in der Sache selbst zu entscheiden, den Verwaltungsakt und die Entscheidung über den außergerichtlichen Rechtsbehelf aufheben, soweit nach Art oder Umfang die noch erforderlichen Ermittlungen erheblich sind und die Aufhebung auch unter Berücksichtigung der Belange der Beteiligten sachdienlich ist. Satz 1 gilt nicht, soweit der Steuerpflichtige seiner Erklärungspflicht nicht nachgekommen ist und deshalb die Besteuerungsgrundlagen geschätzt worden sind. Auf Antrag kann das Gericht bis zum Erlass des neuen Verwaltungsakts eine einstweilige Regelung treffen, insbesondere bestimmen, dass Sicherheiten geleistet werden oder ganz oder zum Teil bestehen bleiben und Leistungen zunächst nicht zurückgewährt werden müssen. Der Beschluss kann jederzeit geändert oder aufgehoben werden. Eine Entscheidung nach Satz 1 kann nur binnen sechs Monaten seit Eingang der Akten der Behörde bei Gericht ergehen.</P><P>(4) Kann neben der Aufhebung eines Verwaltungsakts eine Leistung verlangt werden, so ist im gleichen Verfahren auch die Verurteilung zur Leistung zulässig.</P></Content>
```

## Tatbestand → elements

Modelled subsection: § 100 Abs. 1 Satz 1 (the first sentence of Abs. 1). The other subsections are out of scope: Abs. 1 Satz 2 to 4 (Vollziehung, Erledigung), Abs. 2 (Änderung eines Geldbetrags), Abs. 3 (Zurückverweisung, einstweilige Regelung) and Abs. 4 (Leistungsverurteilung).

The condition clause of the modelled sentence is "Soweit ein angefochtener Verwaltungsakt rechtswidrig und der Kläger dadurch in seinen Rechten verletzt ist". The consequence clause "hebt das Gericht den Verwaltungsakt ... auf" is not an element. `Holds` means that the consequence applies.

| Element id | Statutory words (slice) | Kind |
|---|---|---|
| `challenged_act_exists` (trigger) | "Soweit ein angefochtener Verwaltungsakt" | BOOL |
| `act_unlawful` | "rechtswidrig" | BOOL |
| `plaintiff_rights_violated` | "der Kläger dadurch in seinen Rechten verletzt ist" | BOOL |

The element `plaintiff_rights_violated` carries the causal word "dadurch": the violation is taken to result from the unlawfulness. The formalization does not model that causal link as a separate element. The three elements contain no "oder" alternatives, so the seat questions cover each element once.

## Verdict rule

- **Silent:** `challenged_act_exists` is false. § 100 is not engaged.
- **Holds:** `challenged_act_exists`, `act_unlawful` and `plaintiff_rights_violated` are all true.
- **Negated:** `challenged_act_exists` is true and at least one of `act_unlawful`, `plaintiff_rights_violated` is false.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no challenged act.
- `negated_witness`: a lawful challenged act.
- `holds_witness`: an unlawful act that violates the plaintiff's rights.
- `boundary_witness`: `plaintiff_rights_violated` alone flips the verdict from Negated to Holds, with the other two elements unchanged.
- `holds_requires_all_elements` and `silent_requires_no_act` as general lemmas.

`export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` contains six cases: the Holds vector, the Negated and Silent vectors, and one isolated flip per element of the Holds vector.

## Scope limits

- Only the Abs. 1 Satz 1 condition clause is formalized. The verdict does not decide whether the court annuls the act, changes it, or only states unlawfulness.
- The seat questions ask about facts and legal assessments as the question text states them. They do not model the outcome of a dispute.
- Whether an act is "rechtswidrig" is an input. The cluster does not formalize the grounds of unlawfulness.
- Doctrinal splits (*Streitstand*) are not recorded in `registers/forks.json` in this unit.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
