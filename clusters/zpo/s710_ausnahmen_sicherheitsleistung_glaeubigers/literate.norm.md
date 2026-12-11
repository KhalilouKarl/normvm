# ZPO § 710 — Ausnahmen von der Sicherheitsleistung des Gläubigers

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 710, 760849, 761387, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Kann der Gläubiger die Sicherheit nach § 709 nicht oder nur unter erheblichen Schwierigkeiten leisten, so ist das Urteil auf Antrag auch ohne Sicherheitsleistung für vorläufig vollstreckbar zu erklären, wenn die Aussetzung der Vollstreckung dem Gläubiger einen schwer zu ersetzenden oder schwer abzusehenden Nachteil bringen würde oder aus einem sonstigen Grund für den Gläubiger unbillig wäre, insbesondere weil er die Leistung für seine Lebenshaltung oder seine Erwerbstätigkeit dringend benötigt.</P></Content>
```

## Tatbestand → elements

Modelled sentence: **§ 710** (the whole provision; the pinned slice is one `<P>`, so there is no subsection to choose). Out of scope: the cross-reference `nach § 709` enters only through the element label and is not itself modelled, and the example clause `insbesondere weil er die Leistung für seine Lebenshaltung oder seine Erwerbstätigkeit dringend benötigt` is not a separate element, because the text presents it as an example (`insbesondere`) of the sonstige Grund in the second alternative. The consequence (`ist das Urteil ... für vorläufig vollstreckbar zu erklären`) is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `creditor_cannot_furnish_security` (trigger) | BOOL | `Kann der Gläubiger die Sicherheit nach § 709 nicht oder nur unter erheblichen Schwierigkeiten leisten` | `creditorCannotFurnishSecurity` |
| `suspension_harm_or_unfair` | BOOL | `wenn die Aussetzung der Vollstreckung dem Gläubiger einen schwer zu ersetzenden oder schwer abzusehenden Nachteil bringen würde oder aus einem sonstigen Grund für den Gläubiger unbillig wäre` | `suspensionHarmOrUnfair` |
| `on_application` | BOOL | `auf Antrag` | `onApplication` |

The element `suspension_harm_or_unfair` carries one condition with two alternatives joined by `oder` (Nachteil or sonstiger unbilliger Grund). It is kept as one Boolean, so that the seats ask about both alternatives in one question. No element is an integer: the slice states no amount, period or count.

## Verdict rule

- **`Holds`:** the trigger holds, `suspension_harm_or_unfair` holds and `on_application` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two further conditions fails.
- **`Silent`:** the trigger fails. The creditor can furnish the security, so § 710 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS710`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with all conditions met, `Holds`, versus the same facts without an application, `Negated`. Only `on_application` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_trigger_absent`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger.json` (Gläubiger) and `seats/schuldner.json` (Schuldner). `tests/mirror_cases.json` holds six cases: `Holds` (all conditions), `Negated` (multiple failures), `Silent` (trigger absent), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the two other flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 710 are met in the input facts. It does not model how the facts are established, the amount or the form of a Sicherheitsleistung, the procedure for the application, or the content of § 709.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
