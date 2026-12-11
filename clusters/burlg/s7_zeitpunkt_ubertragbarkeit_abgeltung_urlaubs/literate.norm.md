# BUrlG § 7 — Zeitpunkt, Übertragbarkeit und Abgeltung des Urlaubs

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(burlg, § 7, 5279, 6859, 2d9b4283d7e3a3197923c9a79712b952873646699b8965ad7daa8e92b7bc2170) -->
```xml-slice
<Content><P>(1) Bei der zeitlichen Festlegung des Urlaubs sind die Urlaubswünsche des Arbeitnehmers zu berücksichtigen, es sei denn, daß ihrer Berücksichtigung dringende betriebliche Belange oder Urlaubswünsche anderer Arbeitnehmer, die unter sozialen Gesichtspunkten den Vorrang verdienen, entgegenstehen. Der Urlaub ist zu gewähren, wenn der Arbeitnehmer dies im Anschluß an eine Maßnahme der medizinischen Vorsorge oder Rehabilitation verlangt.</P><P>(2) Der Urlaub ist zusammenhängend zu gewähren, es sei denn, daß dringende betriebliche oder in der Person des Arbeitnehmers liegende Gründe eine Teilung des Urlaubs erforderlich machen. Kann der Urlaub aus diesen Gründen nicht zusammenhängend gewährt werden, und hat der Arbeitnehmer Anspruch auf Urlaub von mehr als zwölf Werktagen, so muß einer der Urlaubsteile mindestens zwölf aufeinanderfolgende Werktage umfassen.</P><P>(3) Der Urlaub muß im laufenden Kalenderjahr gewährt und genommen werden. Eine Übertragung des Urlaubs auf das nächste Kalenderjahr ist nur statthaft, wenn dringende betriebliche oder in der Person des Arbeitnehmers liegende Gründe dies rechtfertigen. Im Fall der Übertragung muß der Urlaub in den ersten drei Monaten des folgenden Kalenderjahrs gewährt und genommen werden. Auf Verlangen des Arbeitnehmers ist ein nach § 5 Abs. 1 Buchstabe a entstehender Teilurlaub jedoch auf das nächste Kalenderjahr zu übertragen.</P><P>(4) Kann der Urlaub wegen Beendigung des Arbeitsverhältnisses ganz oder teilweise nicht mehr gewährt werden, so ist er abzugelten.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 7 Abs. 2 Satz 2** (Teilung des Urlaubs; zwölf aufeinanderfolgende Werktage). The other subsections (Abs. 1, Abs. 2 Satz 1, Abs. 3 and Abs. 4) are out of scope for this cluster.

| Element (`tatbestand.elements[]`) | Kind | Words of the slice | Statutory role |
|---|---|---|---|
| `not_continuous_for_reasons` (trigger) | BOOL | „Kann der Urlaub aus diesen Gründen nicht zusammenhängend gewährt werden“ | Condition: the leave cannot be granted in one piece for the reasons of Satz 1 |
| `urgent_reasons` | BOOL | „dringende betriebliche oder in der Person des Arbeitnehmers liegende Gründe“ | Condition: these reasons exist (both alternatives, betrieblich and in der Person liegend, are one element) |
| `entitlement_workdays` | DAYS (0 to 366) | „Anspruch auf Urlaub von mehr als zwölf Werktagen“ | Condition: entitlement above the threshold twelve, in Werktage |

The integer bounds 0 and 366 are protocol domain bounds for the input range. They are not statutory values. The only statutory number used is „zwölf“ (twelve), entered as `{"int": 12}` in `gt`.

## Verdict rule

- **Silent:** `not_continuous_for_reasons` is false. Abs. 2 Satz 2 is not engaged.
- **Holds:** `not_continuous_for_reasons`, `urgent_reasons` and `entitlement_workdays > 12` all hold. The consequence „so muß einer der Urlaubsteile mindestens zwölf aufeinanderfolgende Werktage umfassen“ is not an element. Holds means that this consequence applies.
- **Negated:** otherwise.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: entitlement 12 Werktage (Negated) versus 13 Werktage (Holds), with all other facts fixed.
- `holds_requires_trigger` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope and limits

- Only Abs. 2 Satz 2 is modelled. The rule that leave is granted in one piece (Abs. 2 Satz 1) is the default, not an element here.
- The threshold is counted in Werktage (days), so the DAYS kind is used. Months are not used.
- The reasons element does not decide what counts as „dringend“. It takes the existence of the reasons as a Boolean input.

## Opposing seats and mirror invariance

Two seats: `seats/arbeitnehmer.json` (employee) and `seats/arbeitgeber.json` (employer). Both map the same three core fields. `tests/mirror_cases.json` holds seven cases: C1 Holds, C2 to C4 one-element flips from C1 (C2 integer boundary 12, C3 urgent reasons, C4 trigger), and C5 to C7 further distinct vectors.

## Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB)

> Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
