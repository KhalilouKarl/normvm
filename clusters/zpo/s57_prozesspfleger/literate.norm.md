# ZPO § 57 — Prozesspfleger

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 57, 181313, 181820, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Soll eine nicht prozessfähige Partei verklagt werden, die ohne gesetzlichen Vertreter ist, so hat ihr der Vorsitzende des Prozessgerichts, falls mit dem Verzug Gefahr verbunden ist, auf Antrag bis zu dem Eintritt des gesetzlichen Vertreters einen besonderen Vertreter zu bestellen.</P><P>(2) Der Vorsitzende kann einen solchen Vertreter auch bestellen, wenn in den Fällen des § 20 eine nicht prozessfähige Person bei dem Gericht ihres Aufenthaltsortes verklagt werden soll.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 57 Abs. 1** (besonderer Vertreter für eine nicht prozessfähige Partei, die ohne gesetzlichen Vertreter ist, bei Gefahr im Verzug auf Antrag). The one sentence of Abs. 1 carries all conditions of the rule. Its consequence (`hat ihr ... einen besonderen Vertreter zu bestellen`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

Out of scope: Abs. 2 (Bestellung bei einer Klage am Aufenthaltsort nach § 20), which is modelled as a separate subsection and is not represented in these elements. Also out of scope: the temporal limit `bis zu dem Eintritt des gesetzlichen Vertreters`, which describes the duration of the appointment and not a condition for it.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `unrepresented_incapable_party_sued` (trigger) | BOOL | `Soll eine nicht prozessfähige Partei verklagt werden, die ohne gesetzlichen Vertreter ist` | `unrepresentedIncapablePartySued` |
| `danger_in_delay` | BOOL | `falls mit dem Verzug Gefahr verbunden ist` | `dangerInDelay` |
| `application_filed` | BOOL | `auf Antrag` | `applicationFiled` |

No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** the trigger holds, `danger_in_delay` holds and `application_filed` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but `danger_in_delay` or `application_filed` does not hold.
- **`Silent`:** the trigger fails. No incapable party without a legal representative is to be sued, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS57`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same action with all conditions met, `Holds`, versus the same action without `danger_in_delay`, `Negated`. Only `danger_in_delay` differs.
- `holds_requires_all_elements`: `Holds` forces every condition of Abs. 1.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds six cases: `Holds` (C1), `Negated` with two failures (C2), `Silent` with all conditions absent (C3), and one isolated flip per element from the `Holds` vector (C4 trigger flip gives `Silent`; C5 and C6 flip `danger_in_delay` and `application_filed` and give `Negated`). All six input vectors are distinct.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model whether a party is in fact incapable of conducting proceedings, how the absence of a legal representative is established, how danger in delay is assessed, the appointment decision itself, or the procedural consequences of an appointment.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
