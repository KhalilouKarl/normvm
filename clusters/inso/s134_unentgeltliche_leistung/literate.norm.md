# InsO § 134 — Unentgeltliche Leistung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(inso, § 134, 188858, 189191, 0d9d8900a42f7a597979a82f32652bf8ffb6f2c5c52ad03c0f3c75ac8582e9e7) -->
```xml-slice
<Content><P>(1) Anfechtbar ist eine unentgeltliche Leistung des Schuldners, es sei denn, sie ist früher als vier Jahre vor dem Antrag auf Eröffnung des Insolvenzverfahrens vorgenommen worden.</P><P>(2) Richtet sich die Leistung auf ein gebräuchliches Gelegenheitsgeschenk geringen Werts, so ist sie nicht anfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 134 Abs. 1** (the Anfechtbarkeit rule). § 134 Abs. 2 (gebräuchliches Gelegenheitsgeschenk geringen Werts) is out of scope and is not modelled here.

The rule text is: *Anfechtbar ist eine unentgeltliche Leistung des Schuldners, es sei denn, sie ist früher als vier Jahre vor dem Antrag auf Eröffnung des Insolvenzverfahrens vorgenommen worden.*

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `leistung_des_schuldners` | BOOL | "eine unentgeltliche Leistung des Schuldners" | `trigger`: the performance comes from the debtor. Silent when false. |
| `unentgeltlich` | BOOL | "eine unentgeltliche Leistung" | Condition: the performance is gratuitous. |
| `innerhalb_vier_jahre_vor_antrag` | BOOL | "es sei denn, sie ist früher als vier Jahre vor dem Antrag … vorgenommen worden" (true when it is *not* earlier than four years) | Condition: the exception does not apply. |

The period "vier Jahre" is a period in years, so it is modelled as a BOOL element and not as an integer. The element is true when the performance is not earlier than four years before the application.

Consequence (not an element): *anfechtbar* is the legal effect of `Holds`.

## Three-Valued Verdict

- **`Holds`:** the performance is from the debtor, is gratuitous, and is not earlier than four years before the application (all three elements hold). The § 134 Abs. 1 consequence applies.
- **`Negated`:** the performance is from the debtor but at least one of the gratuitousness or four-year elements fails. Examples: the performance was received for consideration, or it was made earlier than four years before the application.
- **`Silent`:** no performance by the debtor is present, so § 134 Abs. 1 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the performance made earlier than four years (`Negated`) and the same performance within four years (`Holds`) differ in one element only.
- `holds_requires_all_elements` and `silent_requires_no_performance` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing Seats

- `seats/insolvenzverwalter.json`: the insolvency administrator, as the challenging party.
- `seats/anfechtungsgegner.json`: the challenged party, as the recipient of the performance.

Both seats map the same three core fields. `tests/mirror_cases.json` holds six vectors: the Holds vector, one isolated flip per element (C2 for `unentgeltlich`, C3 for `innerhalb_vier_jahre_vor_antrag`, C4 for `leistung_des_schuldners`), and two further vectors (C5, C6).

## Scope Limits

- Only § 134 Abs. 1 is modelled. § 134 Abs. 2 (gebräuchliches Gelegenheitsgeschenk geringen Werts) is out of scope.
- The verdict does not decide the time at which the four-year period starts or the other requirements of the insolvency law. Those are outside this statutory slice and are taken as Boolean inputs.
- Whether a performance is gratuitous is taken as a Boolean input and is not decided here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
