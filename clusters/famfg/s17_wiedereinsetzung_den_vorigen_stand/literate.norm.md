# FamFG § 17 — Wiedereinsetzung in den vorigen Stand

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 17, 141108, 141409, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) War jemand ohne sein Verschulden verhindert, eine gesetzliche Frist einzuhalten, ist ihm auf Antrag Wiedereinsetzung in den vorigen Stand zu gewähren.</P><P>(2) Ein Fehlen des Verschuldens wird vermutet, wenn eine Rechtsbehelfsbelehrung unterblieben oder fehlerhaft ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 17 Abs. 1** (Wiedereinsetzung in den vorigen Stand bei unverschuldeter Fristversäumnis). Sentence: `War jemand ohne sein Verschulden verhindert, eine gesetzliche Frist einzuhalten, ist ihm auf Antrag Wiedereinsetzung in den vorigen Stand zu gewähren.` Abs. 2 (presumption of the absence of fault where a Rechtsbehelfsbelehrung is omitted or incorrect) is out of scope and is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `frist_verhindert` (trigger) | BOOL | `War jemand ... verhindert, eine gesetzliche Frist einzuhalten` | `fristVerhindert` |
| `ohne_verschulden` | BOOL | `ohne sein Verschulden` | `ohneVerschulden` |
| `auf_antrag` | BOOL | `ist ihm auf Antrag` | `aufAntrag` |

No element is an integer: Abs. 1 states no amount, period in days or count. The consequence (`Wiedereinsetzung in den vorigen Stand zu gewähren`) is not an input element. `Holds` means that the conditions of Abs. 1 are met and the consequence applies.

## Verdict rule

- **`Holds`:** `frist_verhindert` holds, `ohne_verschulden` holds and `auf_antrag` holds (`holds` = `all` of the three elements).
- **`Negated`:** `frist_verhindert` holds but `ohne_verschulden` or `auf_antrag` does not hold. Example: `Negated` with the impediment attributable to fault (`factsFault`).
- **`Silent`:** `frist_verhindert` does not hold. No person was prevented from observing a statutory deadline, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS17`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same impediment with all conditions met, `Holds`, versus the same impediment attributable to fault, `Negated`. Only `ohne_verschulden` differs.
- `holds_requires_all_elements`: `Holds` forces every condition of Abs. 1.
- `silent_requires_no_prevention`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller, seeking restoration) and `seats/gegenseite.json` (Gegenseite, opposing procedural party). `tests/mirror_cases.json` holds seven cases: `Holds`, `Silent` (trigger flip from the `Holds` vector), `Negated` (fault flip and application flip from the `Holds` vector), `Negated` (both failing), `Silent` (all false) and `Silent` (application only).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts establishing the impediment or the fault are proven, the time limit for filing the application, the presumption in Abs. 2, or the procedural consequences of a grant.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
