# ZPO § 91a — Kosten bei Erledigung der Hauptsache

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 91a, 216530, 217374, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Haben die Parteien in der mündlichen Verhandlung oder durch Einreichung eines Schriftsatzes oder zu Protokoll der Geschäftsstelle den Rechtsstreit in der Hauptsache für erledigt erklärt, so entscheidet das Gericht über die Kosten unter Berücksichtigung des bisherigen Sach- und Streitstandes nach billigem Ermessen durch Beschluss. Dasselbe gilt, wenn der Beklagte der Erledigungserklärung des Klägers nicht innerhalb einer Notfrist von zwei Wochen seit der Zustellung des Schriftsatzes widerspricht, wenn der Beklagte zuvor auf diese Folge hingewiesen worden ist.</P><P>(2) Gegen die Entscheidung findet die sofortige Beschwerde statt. Dies gilt nicht, wenn der Streitwert der Hauptsache den in § 511 genannten Betrag nicht übersteigt. Vor der Entscheidung über die Beschwerde ist der Gegner zu hören.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 91a Abs. 1** (Kostenentscheidung durch Beschluss nach Erledigung der Hauptsache). Satz 1 carries the declaration of settlement by the parties and its permitted forms. Satz 2 (`Dasselbe gilt, wenn …`) carries the alternative in which only the plaintiff declares and the defendant does not object in time after prior notice. Abs. 2 (sofortige Beschwerde) is out of scope.

The consequence (`entscheidet das Gericht über die Kosten … nach billigem Ermessen durch Beschluss`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `erledigung_erklaert` (trigger) | BOOL | `den Rechtsstreit in der Hauptsache für erledigt erklärt` (Satz 1); `Dasselbe gilt` refers back to this declaration | `erledigungErklaert` |
| `beide_parteien_erklaeren` | BOOL | `Haben die Parteien` (Satz 1) | `beideParteienErklaeren` |
| `erklaerung_form_zulaessig` | BOOL | `in der mündlichen Verhandlung oder durch Einreichung eines Schriftsatzes oder zu Protokoll der Geschäftsstelle` (Satz 1) | `erklaerungFormZulaessig` |
| `kein_fristgerechter_widerspruch` | BOOL | `wenn der Beklagte der Erledigungserklärung des Klägers nicht innerhalb einer Notfrist von zwei Wochen seit der Zustellung des Schriftsatzes widerspricht` (Satz 2) | `keinFristgerechterWiderspruch` |
| `beklagter_zuvor_hingewiesen` | BOOL | `wenn der Beklagte zuvor auf diese Folge hingewiesen worden ist` (Satz 2) | `beklagterZuvorHingewiesen` |

The two-week period (`zwei Wochen`) is stated in weeks, not days, and is therefore not an integer element. It enters only as the Boolean `kein_fristgerechter_widerspruch` (objection not made within the period). No element is an integer: the slice states no amount.

## Verdict rule

- **`Holds`:** `erledigung_erklaert` holds, and either the Satz 1 alternative (`beide_parteien_erklaeren` and `erklaerung_form_zulaessig`) or the Satz 2 alternative (`kein_fristgerechter_widerspruch` and `beklagter_zuvor_hingewiesen`) holds.
- **`Negated`:** the declaration is present but neither alternative is complete.
- **`Silent`:** `erledigung_erklaert` fails. No declaration of settlement, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS91a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Satz 1 vector with the form element permitted (`Holds`) versus the same vector with the form element not permitted (`Negated`). Only `erklaerung_form_zulaessig` differs.
- `holds_requires_trigger`: `Holds` forces the declaration of settlement.
- `holds_requires_path`: `Holds` forces one complete alternative, Satz 1 or Satz 2.
- `silent_requires_no_declaration`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). The form element's seat questions name all three permitted forms (mündliche Verhandlung, Schriftsatz, Protokoll der Geschäftsstelle). The objection element's seat questions name the two-week Notfrist.

`tests/mirror_cases.json` holds ten cases: three `Holds` (both alternatives, and Satz 2 with a failed Satz 1 form), one `Silent` without declaration, and isolated flips for each element. The trigger flip gives `Silent`. The flips of `beide_parteien_erklaeren`, `erklaerung_form_zulaessig`, `kein_fristgerechter_widerspruch` and `beklagter_zuvor_hingewiesen` give `Negated`. Because the rule is a disjunction, the Satz 2 elements are flipped from the Satz 2 `Holds` vector, and the Satz 1 elements from the Satz 1 vector. Flipping an element of the inactive alternative would leave the verdict at `Holds`.

## Scope and limits

The verdict states only whether the conditions of § 91a Abs. 1 are met in the input facts. It does not model how the parties' declarations are established or interpreted, the court's discretion under `billigem Ermessen`, the content of the cost decision, or the appeal under Abs. 2. Whether a declaration of settlement was made in fact is an input, not something the model determines.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
