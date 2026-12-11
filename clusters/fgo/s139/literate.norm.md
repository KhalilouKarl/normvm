# FGO § 139 — Erstattungsfähige Kosten eines Bevollmächtigten oder Beistands (Formal Specification)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(fgo, § 139, 158714, 160058, 0ca08cc0abd790da04ce3d8f7707950c8e837234a28a50669a02118729abcafe) -->
```xml-slice
<Content><P>(1) Kosten sind die Gerichtskosten (Gebühren und Auslagen) und die zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendigen Aufwendungen der Beteiligten einschließlich der Kosten des Vorverfahrens.</P><P>(2) Die Aufwendungen der Finanzbehörden sind nicht zu erstatten.</P><P>(3) Gesetzlich vorgesehene Gebühren und Auslagen eines Bevollmächtigten oder Beistands, der nach den Vorschriften des Steuerberatungsgesetzes zur geschäftsmäßigen Hilfeleistung in Steuersachen befugt ist, sind stets erstattungsfähig. Aufwendungen für einen Bevollmächtigten oder Beistand, für den Gebühren und Auslagen gesetzlich nicht vorgesehen sind, können bis zur Höhe der gesetzlichen Gebühren und Auslagen der Rechtsanwälte erstattet werden. Soweit ein Vorverfahren geschwebt hat, sind die Gebühren und Auslagen erstattungsfähig, wenn das Gericht die Zuziehung eines Bevollmächtigten oder Beistands für das Vorverfahren für notwendig erklärt. Steht der Bevollmächtigte oder Beistand in einem Angestelltenverhältnis zu einem Beteiligten, so werden die durch seine Zuziehung entstandenen Gebühren nicht erstattet.</P><P>(4) Die außergerichtlichen Kosten des Beigeladenen sind nur erstattungsfähig, wenn das Gericht sie aus Billigkeit der unterliegenden Partei oder der Staatskasse auferlegt.</P></Content>
```

## Modelled subsection

Modelled: **§ 139 Abs. 3 Satz 1** (erste Alternative: gesetzlich vorgesehene Gebühren und Auslagen eines nach dem Steuerberatungsgesetz befugten Bevollmächtigten oder Beistands). Out of scope: Abs. 1 (Kostenbegriff), Abs. 2 (Aufwendungen der Finanzbehörden), Abs. 3 Satz 2 bis 4 (Aufwendungen ohne gesetzliche Gebühren, Vorverfahren, Angestelltenverhältnis) and Abs. 4 (außergerichtliche Kosten des Beigeladenen).

## Tatbestand → elements

| Element id | Statutory words (Abs. 3 Satz 1) | Role |
|---|---|---|
| `kosten_bevollmaechtigter` | „Gesetzlich vorgesehene Gebühren und Auslagen eines Bevollmächtigten oder Beistands“ (the cost position of a Bevollmächtigter or Beistand) | trigger |
| `gesetzlich_vorgesehen` | „Gesetzlich vorgesehene Gebühren und Auslagen“ | condition |
| `stb_befugt` | „der nach den Vorschriften des Steuerberatungsgesetzes zur geschäftsmäßigen Hilfeleistung in Steuersachen befugt ist“ | condition |

All three elements are BOOL. The slice states no number, so no integer element is used.

## Verdict rule

- **`Silent`:** `kosten_bevollmaechtigter` is false. No cost position of a Bevollmächtigter or Beistand is present, and § 139 Abs. 3 Satz 1 is not engaged.
- **`Holds`:** `kosten_bevollmaechtigter` is true, and `gesetzlich_vorgesehen` and `stb_befugt` are both true. The consequence of Satz 1 („sind stets erstattungsfähig“) applies.
- **`Negated`:** `kosten_bevollmaechtigter` is true, and at least one of `gesetzlich_vorgesehen` or `stb_befugt` is false.

## Verified Witnesses

`core.lean` (namespace `NormVM.Clusters.FgoS139`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds vector and the Negated vector differ only in `gesetzlich_vorgesehen`, and the verdict changes from Holds to Negated.
- `holds_requires_all_elements`: Holds forces all three elements.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing Seats

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger, Steuerpflichtiger) and `seats/beklagter.json` (Beklagter, Finanzbehörde). Seat question for `kosten_bevollmaechtigter` covers both statutory alternatives, Bevollmächtigter and Beistand. `tests/mirror_cases.json` holds six pairwise distinct input vectors: one Holds, one Silent per trigger flip, two Negated per single flip of a condition, one further Negated and one Silent.

## Scope Limits

- Only the three conditions of Abs. 3 Satz 1 are inputs. The amount of any fee or expense is not modelled.
- The Gebührenrecht of the Rechtsanwälte, the Vorverfahren clause and the Angestelltenverhältnis clause of Satz 3 and 4 are not modelled.
- The verdict states whether the consequence of Satz 1 applies under the stated conditions. It does not decide whether a particular cost is reasonable or whether a particular representative is authorized.

## Contested Doctrine (*Streitstand*)

No contested doctrine is recorded for Abs. 3 Satz 1 in this cluster. Each condition is taken as a Boolean input.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
