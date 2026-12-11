# ZPO § 113 — Fristbestimmung für Prozesskostensicherheit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 113, 239837, 240240, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Das Gericht hat dem Kläger bei Anordnung der Sicherheitsleistung eine Frist zu bestimmen, binnen der die Sicherheit zu leisten ist. Nach Ablauf der Frist ist auf Antrag des Beklagten, wenn die Sicherheit bis zur Entscheidung nicht geleistet ist, die Klage für zurückgenommen zu erklären oder, wenn über ein Rechtsmittel des Klägers zu verhandeln ist, dieses zu verwerfen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 113 Satz 2** (Rechtsfolge bei Nichtleistung der Prozesskostensicherheit nach Fristablauf). The rule reads: `Nach Ablauf der Frist ist auf Antrag des Beklagten, wenn die Sicherheit bis zur Entscheidung nicht geleistet ist, die Klage für zurückgenommen zu erklären`. The alternative `oder, wenn über ein Rechtsmittel des Klägers zu verhandeln ist, dieses zu verwerfen` is a second consequence of the same conditions and is not modelled as a separate rule.

Out of scope: **Satz 1** (`Das Gericht hat dem Kläger bei Anordnung der Sicherheitsleistung eine Frist zu bestimmen`). It is a duty of the court that presupposes the deadline and is not an input element. The Rechtsmittel alternative of Satz 2 (verwerfen) is out of scope as a consequence, and the consequence itself (`zurückgenommen zu erklären`) is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `frist_abgelaufen` (trigger) | BOOL | `Nach Ablauf der Frist` | `fristAbgelaufen` |
| `antrag_beklagter` | BOOL | `auf Antrag des Beklagten` | `antragBeklagter` |
| `sicherheit_nicht_geleistet` | BOOL | `wenn die Sicherheit bis zur Entscheidung nicht geleistet ist` | `sicherheitNichtGeleistet` |

No element is an integer: the slice states no period in days, no amount and no count. The length of the deadline is not stated in § 113 and is therefore not modelled. `Holds` means that the conditions of Satz 2 are met and the consequence applies.

## Verdict rule

- **`Holds`:** `frist_abgelaufen`, `antrag_beklagter` and `sicherheit_nicht_geleistet` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the deadline has expired but the defendant has not applied, or the security has been provided before the decision, or both.
- **`Silent`:** the trigger fails. The deadline has not expired, so Satz 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS113`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same deadline situation with the defendant's application present (`Holds`) versus absent (`Negated`). Only `antrag_beklagter` differs.
- `holds_requires_all_elements`: `Holds` forces all three conditions.
- `silent_requires_no_deadline`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (multiple failures), `Silent` (no condition met), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Satz 2 are met in the input facts. It does not model how the deadline was set, whether the security order was lawful, how the amount of the security was determined, or which decision follows the consequence.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
