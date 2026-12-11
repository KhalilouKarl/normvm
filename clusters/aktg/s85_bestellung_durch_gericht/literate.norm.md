# AktG § 85 — Bestellung durch das Gericht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 85, 168993, 169897, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Fehlt ein erforderliches Vorstandsmitglied, so hat in dringenden Fällen das Gericht auf Antrag eines Beteiligten das Mitglied zu bestellen. Gegen die Entscheidung ist die Beschwerde zulässig.</P><P>(1a) § 76 Absatz 3a gilt auch für die gerichtliche Bestellung.</P><P>(2) Das Amt des gerichtlich bestellten Vorstandsmitglieds erlischt in jedem Fall, sobald der Mangel behoben ist.</P><P>(3) Das gerichtlich bestellte Vorstandsmitglied hat Anspruch auf Ersatz angemessener barer Auslagen und auf Vergütung für seine Tätigkeit. Einigen sich das gerichtlich bestellte Vorstandsmitglied und die Gesellschaft nicht, so setzt das Gericht die Auslagen und die Vergütung fest. Gegen die Entscheidung ist die Beschwerde zulässig; die Rechtsbeschwerde ist ausgeschlossen. Aus der rechtskräftigen Entscheidung findet die Zwangsvollstreckung nach der Zivilprozeßordnung statt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 85 Abs. 1 Satz 1** (gerichtliche Bestellung eines fehlenden Vorstandsmitglieds). The conditions of the rule are in the words `Fehlt ein erforderliches Vorstandsmitglied, so hat in dringenden Fällen das Gericht auf Antrag eines Beteiligten das Mitglied zu bestellen.` Out of scope: Abs. 1 Satz 2 (Beschwerde), Abs. 1a (cross-reference to § 76 Abs. 3a), Abs. 2 (Erlöschen des Amts) and Abs. 3 (Auslagen und Vergütung).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `vorstandsmitglied_fehlt` (trigger) | BOOL | `Fehlt ein erforderliches Vorstandsmitglied` | `vorstandsmitgliedFehlt` |
| `dringender_fall` | BOOL | `in dringenden Fällen` | `dringenderFall` |
| `antrag_eines_beteiligten` | BOOL | `auf Antrag eines Beteiligten` | `antragEinesBeteiligten` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence `das Mitglied zu bestellen` is not an input element. The actor `das Gericht` is presupposed and not modelled. `Holds` means that the conditions of Abs. 1 Satz 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `dringender_fall` holds and `antrag_eines_beteiligten` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but `dringender_fall` or `antrag_eines_beteiligten` fails.
- **`Silent`:** the trigger fails. No required board member is missing, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS85`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same missing board member with application of a party, `Holds` (urgent) versus `Negated` (not urgent). Only `dringender_fall` differs.
- `holds_requires_all_elements`: `Holds` forces all three conditions.
- `silent_requires_no_missing_member`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller, as a party) and `seats/gesellschaft.json` (Gesellschaft). `tests/mirror_cases.json` holds six cases: `Holds`, `Silent` (trigger flip, and no member missing), and `Negated` (urgency flip, application flip, and both failing). The trigger flip and the two other single flips from the `Holds` vector are covered by separate cases.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model whether a member is in fact required, how the facts are established, the court's decision on the application, the Beschwerde, or the position of a member appointed under Abs. 1 (Abs. 2 and Abs. 3).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
