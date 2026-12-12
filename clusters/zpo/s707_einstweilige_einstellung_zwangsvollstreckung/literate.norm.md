# ZPO § 707 — Einstweilige Einstellung der Zwangsvollstreckung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 707, 755846, 756712, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Wird die Wiedereinsetzung in den vorigen Stand oder eine Wiederaufnahme des Verfahrens beantragt oder die Rüge nach § 321a erhoben oder wird der Rechtsstreit nach der Verkündung eines Vorbehaltsurteils fortgesetzt, so kann das Gericht auf Antrag anordnen, dass die Zwangsvollstreckung gegen oder ohne Sicherheitsleistung einstweilen eingestellt werde oder nur gegen Sicherheitsleistung stattfinde und dass die Vollstreckungsmaßregeln gegen Sicherheitsleistung aufzuheben seien. Die Einstellung der Zwangsvollstreckung ohne Sicherheitsleistung ist nur zulässig, wenn glaubhaft gemacht wird, dass der Schuldner zur Sicherheitsleistung nicht in der Lage ist und die Vollstreckung einen nicht zu ersetzenden Nachteil bringen würde.</P><P>(2) Die Entscheidung ergeht durch Beschluss. Eine Anfechtung des Beschlusses findet nicht statt.</P></Content>
```

## Tatbestand → elements

Modelled sentence: **§ 707 Abs. 1 Satz 2** (`Die Einstellung der Zwangsvollstreckung ohne Sicherheitsleistung ist nur zulässig, wenn glaubhaft gemacht wird, dass der Schuldner zur Sicherheitsleistung nicht in der Lage ist und die Vollstreckung einen nicht zu ersetzenden Nachteil bringen würde.`). The other sentences are out of scope: Abs. 1 Satz 1 (court power on motion after Wiedereinsetzung, Wiederaufnahme, Rüge nach § 321a or continuation after a Vorbehaltsurteil), Abs. 2 (decision by Beschluss, no appeal).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `stay_without_security` (trigger) | BOOL | `Die Einstellung der Zwangsvollstreckung ohne Sicherheitsleistung` | `stayWithoutSecurity` |
| `debtor_unable_to_provide_security` | BOOL | `glaubhaft gemacht wird, dass der Schuldner zur Sicherheitsleistung nicht in der Lage ist` | `debtorUnableToProvideSecurity` |
| `enforcement_irreparable_harm` | BOOL | `die Vollstreckung einen nicht zu ersetzenden Nachteil bringen würde` | `enforcementIrreparableHarm` |

Both conditions of the second clause are taken as facts that have been shown by Glaubhaftmachung; the standard of proof itself is not modelled. No element is an integer: the slice states no amount, period or count. The consequence (`nur zulässig`) is not an input element. `Holds` means that the stay without security is permissible under the sentence.

## Verdict rule

- **`Holds`:** the trigger holds, and both `debtor_unable_to_provide_security` and `enforcement_irreparable_harm` hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds, but at least one of the two conditions fails.
- **`Silent`:** the trigger fails. The stay is not ordered without security, so the sentence is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS707`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same request with both facts shown, `Holds`, versus the same request with the irreparable-harm fact not shown, `Negated`. Only `enforcement_irreparable_harm` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions.
- `silent_requires_no_stay_without_security`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/schuldner.json` (Schuldner, who seeks the stay) and `seats/glaeubiger.json` (Gläubiger, who opposes it). `tests/mirror_cases.json` holds six cases: `Holds`; `Negated` with neither fact shown; `Silent` with all elements false; `Silent` with only the trigger absent; and one isolated flip from the `Holds` vector for each condition (`debtor_unable_to_provide_security` false gives `Negated`, `enforcement_irreparable_harm` false gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 707 Abs. 1 Satz 2 are met in the input facts. It does not model the court's discretion under Abs. 1 Satz 1, the content of the Glaubhaftmachung, the reasons of a decision, or the consequences of a stay.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
