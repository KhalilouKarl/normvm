# ZVG § 30a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zvg, § 30a, 27517, 29549, 110d2037c571f5ce3fe1fde1b1328e3ed4c809d89cb3967b09a18acc0fe2f167) -->
```xml-slice
<Content><P>(1) Das Verfahren ist auf Antrag des Schuldners einstweilen auf die Dauer von höchstens sechs Monaten einzustellen, wenn Aussicht besteht, daß durch die Einstellung die Versteigerung vermieden wird, und wenn die Einstellung nach den persönlichen und wirtschaftlichen Verhältnissen des Schuldners sowie nach der Art der Schuld der Billigkeit entspricht.</P><P>(2) Der Antrag ist abzulehnen, wenn die einstweilige Einstellung dem betreibenden Gläubiger unter Berücksichtigung seiner wirtschaftlichen Verhältnisse nicht zuzumuten ist, insbesondere ihm einen unverhältnismäßigen Nachteil bringen würde, oder wenn mit Rücksicht auf die Beschaffenheit oder die sonstigen Verhältnisse des Grundstücks anzunehmen ist, daß die Versteigerung zu einem späteren Zeitpunkt einen wesentlich geringeren Erlös bringen würde.</P><P>(3) Die einstweilige Einstellung kann auch mit der Maßgabe angeordnet werden, daß sie außer Kraft tritt, wenn der Schuldner die während der Einstellung fällig werdenden wiederkehrenden Leistungen nicht binnen zwei Wochen nach Eintritt der Fälligkeit bewirkt. Wird die Zwangsversteigerung von einem Gläubiger betrieben, dessen Hypothek oder Grundschuld innerhalb der ersten sieben Zehntel des Grundstückswertes steht, so darf das Gericht von einer solchen Anordnung nur insoweit absehen, als dies nach den besonderen Umständen des Falles zur Wiederherstellung einer geordneten wirtschaftlichen Lage des Schuldners geboten und dem Gläubiger unter Berücksichtigung seiner gesamten wirtschaftlichen Verhältnisse, insbesondere seiner eigenen Zinsverpflichtungen, zuzumuten ist.</P><P>(4) Das Gericht kann ferner anordnen, daß der Schuldner Zahlungen auf Rückstände wiederkehrender Leistungen zu bestimmten Terminen zu bewirken hat.</P><P>(5) Das Gericht kann schließlich die einstweilige Einstellung von sonstigen Auflagen mit der Maßgabe abhängig machen, daß die einstweilige Einstellung des Verfahrens bei Nichterfüllung dieser Auflagen außer Kraft tritt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 30a Abs. 1** (einstweilige Einstellung auf Antrag des Schuldners). Abs. 1 Satz 1 carries all conditions of the rule in one sentence (`Das Verfahren ist auf Antrag des Schuldners einstweilen auf die Dauer von höchstens sechs Monaten einzustellen, wenn Aussicht besteht, daß durch die Einstellung die Versteigerung vermieden wird, und wenn die Einstellung nach den persönlichen und wirtschaftlichen Verhältnissen des Schuldners sowie nach der Art der Schuld der Billigkeit entspricht.`).

Out of scope: Abs. 2 (grounds for rejecting the application), Abs. 3 (conditions under which the stay lapses, including the two-week rule and the seven-tenths rule), Abs. 4 (payments on arrears) and Abs. 5 (other conditions attached to the stay).

The duration `auf die Dauer von höchstens sechs Monaten` is part of the consequence (the content of the stay), not a condition. It is a period in months and is therefore not modelled as an integer element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `debtor_application` (trigger) | BOOL | `auf Antrag des Schuldners` | `debtorApplication` |
| `auction_avoidance_prospect` | BOOL | `wenn Aussicht besteht, daß durch die Einstellung die Versteigerung vermieden wird` | `auctionAvoidanceProspect` |
| `equitable_stay` | BOOL | `wenn die Einstellung nach den persönlichen und wirtschaftlichen Verhältnissen des Schuldners sowie nach der Art der Schuld der Billigkeit entspricht` | `equitableStay` |

No element is an integer: the slice states no amount or day count for this subsection. The consequence (`einzustellen`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** `debtor_application`, `auction_avoidance_prospect` and `equitable_stay` all hold.
- **`Negated`:** the debtor application is filed but at least one of the two substantive conditions fails.
- **`Silent`:** no debtor application is filed, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZvgS30a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application with all conditions met, `Holds`, versus the same application without the prospect of avoiding the auction, `Negated`. Only `auction_avoidance_prospect` differs.
- `holds_requires_all_elements`: `Holds` forces every condition of Abs. 1 Satz 1.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/schuldner.json` (Schuldner) and `seats/glaeubiger.json` (betreibender Gläubiger). `tests/mirror_cases.json` holds six cases: `Holds`, two `Negated` cases (one isolated failure, one with both substantive conditions failing), two `Silent` cases, and an isolated flip of the trigger from the `Holds` vector (`ZVG30A-C4`). The flips of the two substantive elements are covered by `ZVG30A-C2` and `ZVG30A-C3`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, the reasons for the Billigkeit assessment, or the procedural consequences of a stay under Abs. 1.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
