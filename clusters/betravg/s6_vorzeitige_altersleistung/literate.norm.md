# BetrAVG § 6 — Vorzeitige Altersleistung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betravg, § 6, 34051, 34716, d9fb83aae0b3890ebf65389e93256b9632363e9ef0a57dfec8b838f6d3078df5) -->
```xml-slice
<Content><P>Einem Arbeitnehmer, der die Altersrente aus der gesetzlichen Rentenversicherung als Vollrente in Anspruch nimmt, sind auf sein Verlangen nach Erfüllung der Wartezeit und sonstiger Leistungsvoraussetzungen Leistungen der betrieblichen Altersversorgung zu gewähren. Wird die Altersrente aus der gesetzlichen Rentenversicherung auf einen Teilbetrag beschränkt, können die Leistungen der betrieblichen Altersversorgung eingestellt werden. Der ausgeschiedene Arbeitnehmer ist verpflichtet, eine Beschränkung der Altersrente aus der gesetzlichen Rentenversicherung dem Arbeitgeber oder sonstigen Versorgungsträger unverzüglich anzuzeigen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 6 Satz 1** (Anspruch des Arbeitnehmers auf Leistungen der betrieblichen Altersversorgung bei Inanspruchnahme der Altersrente als Vollrente). Out of scope: Satz 2 (Einstellung bei Beschränkung der Altersrente auf einen Teilbetrag, a permissive rule) and Satz 3 (Anzeigepflicht des ausgeschiedenen Arbeitnehmers).

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `full_pension_claimed` (trigger) | BOOL | `der die Altersrente aus der gesetzlichen Rentenversicherung als Vollrente in Anspruch nimmt` | Trigger |
| `employee_requests` | BOOL | `auf sein Verlangen` | Condition |
| `waiting_period_and_prerequisites_met` | BOOL | `nach Erfüllung der Wartezeit und sonstiger Leistungsvoraussetzungen` | Condition |

The subject `Einem Arbeitnehmer` is not an element. The consequence (`Leistungen ... zu gewähren`) is not an input element; `Holds` means that the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds, `employee_requests` holds and `waiting_period_and_prerequisites_met` holds.
- **`Negated`:** the trigger holds but at least one of the two conditions fails.
- **`Silent`:** the trigger fails. The old-age pension is not claimed as a full pension, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.BetravgS6`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same full-pension claim with request and prerequisites present, `Holds`, versus the same claim without the request, `Negated`. Only `employee_requests` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_no_claim`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/arbeitnehmer.json` (Arbeitnehmer) and `seats/arbeitgeber.json` (Arbeitgeber). `tests/mirror_cases.json` holds seven distinct vectors: `Holds`, `Negated` (two failures), `Silent` (all false), `Silent` (trigger absent, other elements present) and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the two others give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Satz 1 are met in the input facts. It does not model the amount of the benefit, the content of the Wartezeit or the other Leistungsvoraussetzungen, the Satz 2 suspension, or the Satz 3 notification duty.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
