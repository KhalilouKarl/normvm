# FamFG § 225 — Zulässigkeit einer Abänderung des Wertausgleichs bei der Scheidung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 225, 395746, 396847, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Eine Abänderung des Wertausgleichs bei der Scheidung ist nur für Anrechte im Sinne des § 32 des Versorgungsausgleichsgesetzes zulässig.</P><P>(2) Bei rechtlichen oder tatsächlichen Veränderungen nach dem Ende der Ehezeit, die auf den Ausgleichswert eines Anrechts zurückwirken und zu einer wesentlichen Wertänderung führen, ändert das Gericht auf Antrag die Entscheidung in Bezug auf dieses Anrecht ab.</P><P>(3) Die Wertänderung nach Absatz 2 ist wesentlich, wenn sie mindestens 5 Prozent des bisherigen Ausgleichswerts des Anrechts beträgt und bei einem Rentenbetrag als maßgeblicher Bezugsgröße 1 Prozent, in allen anderen Fällen als Kapitalwert 120 Prozent der am Ende der Ehezeit maßgeblichen monatlichen Bezugsgröße nach § 18 Abs. 1 des Vierten Buches Sozialgesetzbuch übersteigt.</P><P>(4) Eine Abänderung ist auch dann zulässig, wenn durch sie eine für die Versorgung der ausgleichsberechtigten Person maßgebende Wartezeit erfüllt wird.</P><P>(5) Die Abänderung muss sich zugunsten eines Ehegatten oder seiner Hinterbliebenen auswirken.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 225 Abs. 2** (Abänderung der Entscheidung über den Wertausgleich bei nachträglichen Veränderungen). The operative sentence of Abs. 2 carries the conditions and the consequence (`ändert das Gericht auf Antrag die Entscheidung in Bezug auf dieses Anrecht ab`). The consequence is not an input element; `Holds` means that it applies.

Out of scope: Abs. 1 (restriction to Anrechte under § 32 VersAusglG), Abs. 3 (the numeric thresholds that define `wesentlich`: 5 Prozent of the bisheriger Ausgleichswert and 1 Prozent or 120 Prozent of the monatliche Bezugsgröße), Abs. 4 (Wartezeit) and Abs. 5 (Auswirkung zugunsten eines Ehegatten). Abs. 3 is not modelled as integers here: `material_value_change` is a Boolean fact, and whether its statutory threshold is met is not computed by the verdict.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `change_after_ehezeit` (trigger) | BOOL | `Bei rechtlichen oder tatsächlichen Veränderungen nach dem Ende der Ehezeit` | `changeAfterEhezeit` |
| `affects_ausgleichswert` | BOOL | `die auf den Ausgleichswert eines Anrechts zurückwirken` | `affectsAusgleichswert` |
| `material_value_change` | BOOL | `zu einer wesentlichen Wertänderung führen` | `materialValueChange` |
| `on_application` | BOOL | `auf Antrag` | `onApplication` |

No element is an integer: the operative sentence of Abs. 2 states no amount, period or count.

## Verdict rule

- **`Holds`:** the trigger holds, and `affects_ausgleichswert`, `material_value_change` and `on_application` all hold (`holds` = `all` of the three positive elements).
- **`Negated`:** the trigger holds but at least one of the three other conditions fails.
- **`Silent`:** the trigger fails. Without a legal or factual change after the end of the Ehezeit, Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS225`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same change with all conditions met, `Holds`, versus the same change without an application, `Negated`. Only `on_application` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and the three further conditions.
- `silent_requires_no_change`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). `tests/mirror_cases.json` holds ten cases: `Holds`, `Negated` (several failures), `Silent` (trigger absent, with and without the other conditions), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other three give `Negated`). All ten input vectors are distinct.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not compute the statutory thresholds of Abs. 3, does not model how the facts are established, and does not model the court's reasoning or the effect of the modified decision on the entitlement.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
