# VwGO § 60 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 60, 85270, 86370, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Wenn jemand ohne Verschulden verhindert war, eine gesetzliche Frist einzuhalten, so ist ihm auf Antrag Wiedereinsetzung in den vorigen Stand zu gewähren.</P><P>(2) Der Antrag ist binnen zwei Wochen nach Wegfall des Hindernisses zu stellen; bei Versäumung der Frist zur Begründung der Berufung, des Antrags auf Zulassung der Berufung, der Revision, der Nichtzulassungsbeschwerde oder der Beschwerde beträgt die Frist einen Monat. Die Tatsachen zur Begründung des Antrags sind bei der Antragstellung oder im Verfahren über den Antrag glaubhaft zu machen. Innerhalb der Antragsfrist ist die versäumte Rechtshandlung nachzuholen. Ist dies geschehen, so kann die Wiedereinsetzung auch ohne Antrag gewährt werden.</P><P>(3) Nach einem Jahr seit dem Ende der versäumten Frist ist der Antrag unzulässig, außer wenn der Antrag vor Ablauf der Jahresfrist infolge höherer Gewalt unmöglich war.</P><P>(4) Über den Wiedereinsetzungsantrag entscheidet das Gericht, das über die versäumte Rechtshandlung zu befinden hat.</P><P>(5) Die Wiedereinsetzung ist unanfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 60 Abs. 1 Satz 1** (Wiedereinsetzung in den vorigen Stand bei unverschuldeter Verhinderung an der Einhaltung einer gesetzlichen Frist, auf Antrag). The rule's conditions are the Wenn-clause (`Wenn jemand ohne Verschulden verhindert war, eine gesetzliche Frist einzuhalten`) and the application requirement (`auf Antrag`). The consequence (`ist ihm ... Wiedereinsetzung ... zu gewähren`) is not an input element; `Holds` means that the conditions of Abs. 1 Satz 1 are met.

Out of scope: Abs. 2 (two-week and one-month application periods, the procedure for the application and the grant without application after completion of the omitted act), Abs. 3 (one-year limit), Abs. 4 (competent court), Abs. 5 (unappealability).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `prevented_from_deadline` (trigger) | BOOL | `verhindert war, eine gesetzliche Frist einzuhalten` | `preventedFromDeadline` |
| `without_fault` | BOOL | `ohne Verschulden` | `withoutFault` |
| `on_application` | BOOL | `auf Antrag` | `onApplication` |

No element is an integer: the Abs. 1 conditions state no period, amount or count. The two-week and one-month periods belong to Abs. 2 and are out of scope.

## Verdict rule

- **`Holds`:** `prevented_from_deadline`, `without_fault` and `on_application` all hold (`holds` = `all` of the three elements).
- **`Negated`:** `prevented_from_deadline` holds but `without_fault` or `on_application` does not.
- **`Silent`:** `prevented_from_deadline` does not hold. No obstacle to a statutory deadline is present, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS60`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same obstacle without fault, with application, `Holds`, versus the same obstacle without fault and without application, `Negated`. Only `on_application` differs.
- `holds_requires_all_elements`: `Holds` forces all three conditions.
- `silent_requires_no_obstacle`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/beklagter.json` (Beklagter). The seat questions cover the one statutory alternative of each element. `tests/mirror_cases.json` holds six cases with pairwise distinct input vectors: `Holds` (C1), `Negated` with multiple failures (C2), `Silent` with no obstacle (C3), an isolated trigger flip from the `Holds` vector giving `Silent` (C4), and isolated flips of `without_fault` (C5) and `on_application` (C6) giving `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts establishing the obstacle are proven (the `Glaubhaftmachung` of Abs. 2), the periods of Abs. 2, the one-year limit of Abs. 3, or the consequences of a grant or refusal.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
