# SGB 10 § 27 — Wiedereinsetzung in den vorigen Stand

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgb_10, § 27, 91677, 92782, 68417be96d86b3cce1368be87609d89f025e344a879752e129657dfa40e9a5ef) -->
```xml-slice
<Content><P>(1) War jemand ohne Verschulden verhindert, eine gesetzliche Frist einzuhalten, ist ihm auf Antrag Wiedereinsetzung in den vorigen Stand zu gewähren. Das Verschulden eines Vertreters ist dem Vertretenen zuzurechnen.</P><P>(2) Der Antrag ist innerhalb von zwei Wochen nach Wegfall des Hindernisses zu stellen. Die Tatsachen zur Begründung des Antrages sind bei der Antragstellung oder im Verfahren über den Antrag glaubhaft zu machen. Innerhalb der Antragsfrist ist die versäumte Handlung nachzuholen. Ist dies geschehen, kann Wiedereinsetzung auch ohne Antrag gewährt werden.</P><P>(3) Nach einem Jahr seit dem Ende der versäumten Frist kann die Wiedereinsetzung nicht mehr beantragt oder die versäumte Handlung nicht mehr nachgeholt werden, außer wenn dies vor Ablauf der Jahresfrist infolge höherer Gewalt unmöglich war.</P><P>(4) Über den Antrag auf Wiedereinsetzung entscheidet die Behörde, die über die versäumte Handlung zu befinden hat.</P><P>(5) Die Wiedereinsetzung ist unzulässig, wenn sich aus einer Rechtsvorschrift ergibt, dass sie ausgeschlossen ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 27 Abs. 1 Satz 1** (Wiedereinsetzung bei unverschuldeter Fristversäumnis). The conditions are written in that one sentence: `War jemand ohne Verschulden verhindert, eine gesetzliche Frist einzuhalten, ist ihm auf Antrag Wiedereinsetzung in den vorigen Stand zu gewähren.`

Out of scope: Abs. 1 Satz 2 (`Das Verschulden eines Vertreters ist dem Vertretenen zuzurechnen.`, an attribution rule in a separate sentence), Abs. 2 (Antragsfrist, Glaubhaftmachung, Nachholung, Antrag ohne Antrag), Abs. 3 (Jahresfrist), Abs. 4 (Zuständigkeit) and Abs. 5 (Ausschluss durch Rechtsvorschrift).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `prevented_from_deadline` (trigger) | BOOL | `War jemand ... verhindert, eine gesetzliche Frist einzuhalten` | `preventedFromDeadline` |
| `without_fault` | BOOL | `ohne Verschulden` | `withoutFault` |
| `on_application` | BOOL | `ist ihm auf Antrag` | `onApplication` |

No element is an integer: the sentence states no day, amount or count. The consequence (`Wiedereinsetzung in den vorigen Stand zu gewähren`) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met and the consequence applies.

## Verdict rule

- **`Holds`:** `prevented_from_deadline`, `without_fault` and `on_application` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but `without_fault` or `on_application` does not hold.
- **`Silent`:** the trigger fails. The person was not prevented from observing a statutory deadline, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.Sgb10S27`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with all three conditions met, `Holds`, versus the same facts with `on_application` absent, `Negated`. Only `on_application` differs.
- `holds_requires_all_elements`: `Holds` forces all three conditions.
- `silent_requires_no_prevention`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/behoerde.json` (Behörde). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (single and multiple failures), `Silent` (trigger absent, with and without the other conditions), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the others give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, the attribution of a representative's fault under Satz 2, the deadlines of Abs. 2 and 3, or the competent authority under Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
