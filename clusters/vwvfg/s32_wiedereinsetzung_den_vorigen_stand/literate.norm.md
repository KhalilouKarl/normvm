# VwVfG § 32 — Wiedereinsetzung in den vorigen Stand

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 32, 95092, 96202, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) War jemand ohne Verschulden verhindert, eine gesetzliche Frist einzuhalten, so ist ihm auf Antrag Wiedereinsetzung in den vorigen Stand zu gewähren. Das Verschulden eines Vertreters ist dem Vertretenen zuzurechnen.</P><P>(2) Der Antrag ist innerhalb von zwei Wochen nach Wegfall des Hindernisses zu stellen. Die Tatsachen zur Begründung des Antrags sind bei der Antragstellung oder im Verfahren über den Antrag glaubhaft zu machen. Innerhalb der Antragsfrist ist die versäumte Handlung nachzuholen. Ist dies geschehen, so kann Wiedereinsetzung auch ohne Antrag gewährt werden.</P><P>(3) Nach einem Jahr seit dem Ende der versäumten Frist kann die Wiedereinsetzung nicht mehr beantragt oder die versäumte Handlung nicht mehr nachgeholt werden, außer wenn dies vor Ablauf der Jahresfrist infolge höherer Gewalt unmöglich war.</P><P>(4) Über den Antrag auf Wiedereinsetzung entscheidet die Behörde, die über die versäumte Handlung zu befinden hat.</P><P>(5) Die Wiedereinsetzung ist unzulässig, wenn sich aus einer Rechtsvorschrift ergibt, dass sie ausgeschlossen ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 32 Abs. 1 Satz 1** (Wiedereinsetzung in den vorigen Stand auf Antrag, wenn jemand ohne Verschulden verhindert war, eine gesetzliche Frist einzuhalten). Satz 1 is the operative rule of Abs. 1 and carries the three conditions below. Abs. 1 Satz 2 (`Das Verschulden eines Vertreters ist dem Vertretenen zuzurechnen.`) is a rule of attribution and is not modelled; `without_fault` is taken as the fact already established.

Out of scope: Abs. 2 (two-week application period, Glaubhaftmachung, Nachholung of the act), Abs. 3 (one-year limit), Abs. 4 (competence of the authority), Abs. 5 (exclusion by Rechtsvorschrift).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `prevented_from_deadline` (trigger) | BOOL | `War jemand … verhindert, eine gesetzliche Frist einzuhalten` | `preventedFromDeadline` |
| `without_fault` | BOOL | `ohne Verschulden` | `withoutFault` |
| `on_application` | BOOL | `auf Antrag` | `onApplication` |

No element is an integer: the slice states no period or amount for Abs. 1 Satz 1. The consequence (`ist ihm … Wiedereinsetzung in den vorigen Stand zu gewähren`) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met.

## Verdict rule

- **`Holds`:** `prevented_from_deadline`, `without_fault` and `on_application` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but `without_fault` or `on_application` does not hold.
- **`Silent`:** the trigger does not hold. The person was not prevented from meeting a statutory deadline, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS32`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same prevention with fault absent and application present, `Holds`, versus the same prevention with application absent, `Negated`. Only `onApplication` differs.
- `holds_requires_all_elements`: `Holds` forces each of the three conditions.
- `silent_requires_no_prevention`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller/in) and `seats/behoerde.json` (Behörde). Each element has one statutory alternative, so each seat carries one question per element. `tests/mirror_cases.json` holds six cases with six distinct input vectors: `Holds`; `Negated` with two failures; `Silent` with all conditions absent; and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the other two flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the absence of fault is established, the attribution of a representative's fault under Satz 2, the application period under Abs. 2, the one-year limit under Abs. 3, or the procedural consequences of a grant.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
