# SGG § 96 — Neuer Verwaltungsakt im Klageverfahren

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 96, 135492, 135849, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Nach Klageerhebung wird ein neuer Verwaltungsakt nur dann Gegenstand des Klageverfahrens, wenn er nach Erlass des Widerspruchsbescheides ergangen ist und den angefochtenen Verwaltungsakt abändert oder ersetzt.</P><P>(2) Eine Abschrift des neuen Verwaltungsakts ist dem Gericht mitzuteilen, bei dem das Verfahren anhängig ist.</P></Content>
```

## Tatbestand → elements

This cluster models **§ 96 Abs. 1** only. Abs. 2 (Mitteilung einer Abschrift an das Gericht) is out of scope and is not modelled.

The norm is formalised as three cumulative conditions. The verdict is three-valued in `StatutoryVerdict::{Silent, Holds, Negated}`. The statutory consequence (that the new act becomes Gegenstand des Klageverfahrens) is not an input; `Holds` means that the consequence applies.

## Tatbestand → elements

| Element id | Kind | Statutory words (slice, Abs. 1) | Lean field |
|---|---|---|---|
| `new_act_after_klage` (trigger) | BOOL | „Nach Klageerhebung wird ein neuer Verwaltungsakt …“ (a new administrative act after the action was filed) | `newActAfterKlage` |
| `issued_after_widerspruch` | BOOL | „… wenn er nach Erlass des Widerspruchsbescheides ergangen ist …“ | `issuedAfterWiderspruch` |
| `amends_or_replaces` | BOOL | „… und den angefochtenen Verwaltungsakt abändert oder ersetzt.“ (alternatives: abändert, ersetzt) | `amendsOrReplaces` |

No element is an integer. The slice states no number, duration or amount, so no threshold is modelled and no value was invented.

## Verdict rule

- **`Silent`:** `new_act_after_klage` is false (trigger). Abs. 1 is not engaged.
- **`Holds`:** `new_act_after_klage`, `issued_after_widerspruch` and `amends_or_replaces` all hold.
- **`Negated`:** the trigger holds, but at least one of the other two conditions fails.

The Lean verdict `sgg96Verdict` (`core.lean`) and `evalVerdict` (`export.lean`) implement exactly this rule. `tests/mirror_cases.json` has six cases: one Holds, three Negated and two Silent. Each element is flipped in isolation from the Holds vector.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: two inputs that differ only in `amends_or_replaces` (Negated versus Holds).
- `holds_requires_all_elements` and `silent_requires_no_new_act` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Seats

Two opposing seats project onto the same three core fields: `seats/klaeger.json` (Kläger/in) and `seats/beklagte.json` (Beklagte, the issuing authority). The question for `amends_or_replaces` covers both statutory alternatives, „abändern“ and „ersetzen“.

## Scope Limits

- Only Abs. 1 is modelled. Abs. 2 is out of scope.
- The modelled conditions are the three words-level conditions of Abs. 1. Questions of when an act counts as „neu“ and of the procedural effect of Gegenstand des Klageverfahrens are not decided here. They are taken as Boolean inputs.
- Doctrinal discussion of „abändert oder ersetzt“ is not decided here; the cluster takes it as one Boolean input.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
