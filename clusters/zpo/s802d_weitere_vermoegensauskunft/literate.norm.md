# ZPO § 802d — Weitere Vermögensauskunft

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 802d, 883733, 884879, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Der Schuldner ist innerhalb von zwei Jahren nach Abgabe der Vermögensauskunft nach § 802c oder nach § 284 der Abgabenordnung nicht verpflichtet, eine weitere Vermögensauskunft abzugeben, es sei denn, ein Gläubiger macht Tatsachen glaubhaft, die auf eine wesentliche Veränderung der Vermögensverhältnisse des Schuldners schließen lassen. Besteht keine Pflicht zur Abgabe einer Vermögensauskunft nach Satz 1, leitet der Gerichtsvollzieher dem Gläubiger einen Ausdruck des letzten abgegebenen Vermögensverzeichnisses zu; ein Verzicht des Gläubigers auf die Zuleitung ist unbeachtlich. Der Gläubiger darf die erlangten Daten nur zu Vollstreckungszwecken verarbeiten und hat die Daten nach Zweckerreichung zu löschen; hierauf ist er vom Gerichtsvollzieher hinzuweisen. Von der Zuleitung eines Ausdrucks nach Satz 2 setzt der Gerichtsvollzieher den Schuldner in Kenntnis und belehrt ihn über die Möglichkeit der Eintragung in das Schuldnerverzeichnis (§ 882c).</P><P>(2) Anstelle der Zuleitung eines Ausdrucks kann dem Gläubiger das Vermögensverzeichnis als elektronisches Dokument übermittelt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 802d Abs. 1 Satz 1** (Nichtverpflichtung des Schuldners zur weiteren Vermögensauskunft innerhalb von zwei Jahren, vorbehaltlich der Glaubhaftmachung einer wesentlichen Veränderung durch einen Gläubiger). Abs. 1 Satz 2 to 4 (Zuleitung eines Ausdrucks, Verarbeitungsbindung des Gläubigers, Belehrung über das Schuldnerverzeichnis) and Abs. 2 (elektronische Übermittlung) are out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `prior_disclosure_made` (trigger) | BOOL | `nach Abgabe der Vermögensauskunft nach § 802c oder nach § 284 der Abgabenordnung` | `priorDisclosureMade` |
| `within_two_years_of_disclosure` | BOOL | `innerhalb von zwei Jahren nach Abgabe` | `withinTwoYears` |
| `creditor_shows_material_change` | BOOL | `ein Gläubiger macht Tatsachen glaubhaft, die auf eine wesentliche Veränderung der Vermögensverhältnisse des Schuldners schließen lassen` | `creditorShowsMaterialChange` |

No element is an integer: the slice states the period as two years and no amount or count, so the period is modelled as the Boolean `within_two_years_of_disclosure`. The consequence (`ist ... nicht verpflichtet`) is not an input element. `Holds` means that the Schuldner is not obliged to give a further Vermögensauskunft under Abs. 1 Satz 1.

## Verdict rule

- **`Holds`:** `prior_disclosure_made` holds, `within_two_years_of_disclosure` holds, and `creditor_shows_material_change` does not hold (`holds` = `all` of the two positive elements and `not` of the creditor showing).
- **`Negated`:** the trigger holds but the request falls outside the two-year window, or a creditor makes credible facts indicating a material change. Example: `Negated` with the material-change showing present (`factsMaterialChange`).
- **`Silent`:** the trigger fails. No prior Vermögensauskunft under § 802c or § 284 AO exists, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS802d`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same disclosure within the window, `Holds`, versus the same disclosure with a creditor showing of a material change, `Negated`. Only `creditor_shows_material_change` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the two-year window and the absence of a material-change showing.
- `silent_requires_no_prior_disclosure`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger.json` (Gläubiger) and `seats/schuldner.json` (Schuldner). The trigger seat question names both alternatives of the trigger (§ 802c ZPO and § 284 AO). `tests/mirror_cases.json` holds eight cases, which cover all eight distinct input vectors: `Holds`, `Negated` (material change, outside window, both), `Silent` (no prior disclosure, with and without the other conditions), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, how a creditor's showing is assessed, the Zuleitung of a Ausdruck under Satz 2, the use and deletion duties under Satz 3 and 4, or the electronic transmission under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
