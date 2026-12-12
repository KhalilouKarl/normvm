# FamFG § 147 — Erweiterte Aufhebung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 147, 296707, 297370, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>Wird eine Entscheidung auf Rechtsbeschwerde teilweise aufgehoben, kann das Rechtsbeschwerdegericht auf Antrag eines Beteiligten die Entscheidung auch insoweit aufheben und die Sache zur anderweitigen Verhandlung und Entscheidung an das Beschwerdegericht zurückverweisen, als dies wegen des Zusammenhangs mit der aufgehobenen Entscheidung geboten erscheint. Eine Aufhebung des Scheidungsausspruchs kann nur innerhalb eines Monats nach Zustellung der Rechtsmittelbegründung oder des Beschlusses über die Zulassung der Rechtsbeschwerde, bei mehreren Zustellungen bis zum Ablauf eines Monats nach der letzten Zustellung, beantragt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 147 Satz 1** (teilweise Aufhebung auf Rechtsbeschwerde und erweiterte Aufhebung durch das Rechtsbeschwerdegericht). The norm has no Absatz numbering, so the first sentence of the slice is modelled. Its conditions are: `Wird eine Entscheidung auf Rechtsbeschwerde teilweise aufgehoben` (the trigger), `auf Antrag eines Beteiligten` and `als dies wegen des Zusammenhangs mit der aufgehobenen Entscheidung geboten erscheint`. The power itself (`kann … die Entscheidung auch insoweit aufheben und die Sache … zurückverweisen`) is the consequence and is not an input element.

Out of scope: Satz 2 (the one-month deadline for an application to set aside the Scheidungsausspruch, including the service rules). It states a separate time condition and is not modelled here.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `rechtsbeschwerde_teilweise_aufgehoben` (trigger) | BOOL | `Wird eine Entscheidung auf Rechtsbeschwerde teilweise aufgehoben` | `rechtsbeschwerdeTeilweiseAufgehoben` |
| `antrag_eines_beteiligten` | BOOL | `auf Antrag eines Beteiligten` | `antragEinesBeteiligten` |
| `zusammenhang_geboten` | BOOL | `als dies wegen des Zusammenhangs mit der aufgehobenen Entscheidung geboten erscheint` | `zusammenhangGeboten` |

No element is an integer: the sentence states no amount, day count or rate.

## Verdict rule

- **`Holds`:** the trigger holds, `antrag_eines_beteiligten` holds and `zusammenhang_geboten` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the application or the connection condition fails.
- **`Silent`:** the trigger fails. The partial set-aside on a Rechtsbeschwerde did not occur, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS147`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same partial set-aside with an application, `Holds`, versus the same case without the connection finding, `Negated`. Only `zusammenhang_geboten` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the application and the connection condition.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/gegner.json` (Gegner, the other Beteiligte). `tests/mirror_cases.json` holds six cases: `Holds`, `Silent` (trigger absent, all other facts absent), `Negated` (no application), `Negated` (no connection finding), `Negated` (both absent), and one isolated flip of the trigger from the `Holds` vector (`Silent`).

## Scope and limits

The verdict only states whether the conditions of Satz 1 are met in the input facts. It does not model how the facts are established, the content of the decision on the Rechtsbeschwerde, the Satz 2 deadline, or the procedural consequences of a set-aside.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
