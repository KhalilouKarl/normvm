# VwGO § 162 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 162, 213384, 214513, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Kosten sind die Gerichtskosten (Gebühren und Auslagen) und die zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendigen Aufwendungen der Beteiligten einschließlich der Kosten des Vorverfahrens.</P><P>(2) Die Gebühren und Auslagen eines Rechtsanwalts oder eines Rechtsbeistands, in den in § 67 Absatz 2 Satz 2 Nummer 3 und 3a genannten Angelegenheiten auch einer der dort genannten Personen, sind stets erstattungsfähig. Soweit ein Vorverfahren geschwebt hat, sind Gebühren und Auslagen erstattungsfähig, wenn das Gericht die Zuziehung eines Bevollmächtigten für das Vorverfahren für notwendig erklärt. Juristische Personen des öffentlichen Rechts und Behörden können an Stelle ihrer tatsächlichen notwendigen Aufwendungen für Post- und Telekommunikationsdienstleistungen den in Nummer 7002 der Anlage 1 zum Rechtsanwaltsvergütungsgesetz bestimmten Höchstsatz der Pauschale fordern.</P><P>(3) Die außergerichtlichen Kosten des Beigeladenen sind nur erstattungsfähig, wenn sie das Gericht aus Billigkeit der unterliegenden Partei oder der Staatskasse auferlegt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 162 Abs. 2 Satz 2** (the clause on Gebühren und Auslagen during a Vorverfahren). Out of scope in this cluster: Abs. 1 (definition of Kosten), Abs. 2 Satz 1 (Rechtsanwaltsgebühren), Abs. 2 Satz 3 (Pauschale für Post- und Telekommunikationsdienstleistungen), and Abs. 3 (außergerichtliche Kosten des Beigeladenen).

| Element | Statutory words (verbatim slice) | Lean field |
|---|---|---|
| `pre_procedure_held` (E1, trigger) | "Soweit ein Vorverfahren geschwebt hat" | `preProcedureHeld` |
| `court_declared_necessary` (E2) | "wenn das Gericht die Zuziehung eines Bevollmächtigten für das Vorverfahren für notwendig erklärt" | `courtDeclaredNecessary` |

The consequence "sind Gebühren und Auslagen erstattungsfähig" is not an input. It is what `Holds` expresses.

## Three-Valued Verdict

- **`Holds`:** E1 and E2 both hold. The Gebühren und Auslagen are erstattungsfähig under Abs. 2 Satz 2.
- **`Negated`:** E1 holds but E2 fails. The Vorverfahren took place, but the court has not declared the representative necessary.
- **`Silent`:** E1 fails. No Vorverfahren has taken place, so Abs. 2 Satz 2 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: with E1 fixed at true, flipping E2 from false to true moves the verdict from `Negated` to `Holds`.
- `holds_requires_all_elements` and `silent_requires_no_pre_procedure` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing Seats and Mirror Invariance

Two seats project onto the same two core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter, Behörde). Both map `pre_procedure_held` and `court_declared_necessary` under distinct terminology. `tests/mirror_cases.json` holds six fixtures covering Holds, Negated and Silent, including both sides of the boundary on E2.

## Scope Limits

Only the two Abs. 2 Satz 2 conditions are inputs. The amount of any fee, the Pauschale under Satz 3, and the Beigeladenen rule in Abs. 3 are not modelled. No number appears in the modelled sentence, so no integer element is used.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
