# JGG § 52a — Anrechnung von Untersuchungshaft bei Jugendstrafe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(jgg, § 52a, 139390, 140043, 5049ffa276569e6e739d22458f55635219f467c2c1d84c2f1c70d6ed332eac85) -->
```xml-slice
<Content><P>(1) Hat der Angeklagte aus Anlaß einer Tat, die Gegenstand des Verfahrens ist oder gewesen ist, Untersuchungshaft oder eine andere Freiheitsentziehung erlitten, so wird sie auf die Jugendstrafe angerechnet. Der Richter kann jedoch anordnen, daß die Anrechnung ganz oder zum Teil unterbleibt, wenn sie im Hinblick auf das Verhalten des Angeklagten nach der Tat oder aus erzieherischen Gründen nicht gerechtfertigt ist. Erzieherische Gründe liegen namentlich vor, wenn bei Anrechnung der Freiheitsentziehung die noch erforderliche erzieherische Einwirkung auf den Angeklagten nicht gewährleistet ist.</P><P>(2) (weggefallen)</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 52a Abs. 1** (Anrechnung der Freiheitsentziehung auf die Jugendstrafe, mit der Ausnahme nach Satz 2). Out of scope: § 52a Abs. 2 (weggefallen), and the sentence „Erzieherische Gründe liegen namentlich vor, wenn …“, which is a further explanation of the exception and is not modelled as its own element. The judge's power „kann anordnen“ is not modelled; only the statutory condition of the exception is an element. The legal consequence („wird sie auf die Jugendstrafe angerechnet“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `freiheitsentziehung_erlitten` | „Hat der Angeklagte … Untersuchungshaft oder eine andere Freiheitsentziehung erlitten“ | BOOL | `trigger` |
| `aus_anlass_verfahrenstat` | „aus Anlaß einer Tat, die Gegenstand des Verfahrens ist oder gewesen ist“ | BOOL | condition in `holds` |
| `anrechnung_nicht_gerechtfertigt` | „Der Richter kann jedoch anordnen, daß die Anrechnung ganz oder zum Teil unterbleibt, wenn sie im Hinblick auf das Verhalten des Angeklagten nach der Tat oder aus erzieherischen Gründen nicht gerechtfertigt ist“ | BOOL | exception; `not` in `holds` |

The slice states no number in Abs. 1, so no integer element is used. The period of detention is not stated, so no duration element is modelled.

## Verdict rule

- **`Silent`:** `freiheitsentziehung_erlitten` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `aus_anlass_verfahrenstat` is true, and `anrechnung_nicht_gerechtfertigt` is false.
- **`Negated`:** the trigger is true, but the offence link is missing or the crediting exception applies.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Negated base or boundary cases, one Silent base case, and one isolated flip per element from the Holds vector (trigger flip to Silent, offence-link flip to Negated, exception flip to Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `anrechnung_nicht_gerechtfertigt` set to true, which gives Negated.
- `holds_requires_all_elements`: Holds forces the trigger, the offence link, and the absence of the exception.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/angeklagte_person.json` (Verteidigung) and `seats/staatsanwaltschaft.json` map the same three core fields. The trigger question names both alternatives („Untersuchungshaft“ and „andere Freiheitsentziehung“). The offence-link question names both alternatives („ist“ and „gewesen ist“). The exception question names both grounds („Verhalten nach der Tat“ and „erzieherische Gründe“).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
