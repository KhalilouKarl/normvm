# ZVG § 45 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zvg, § 45, 49280, 50199, 110d2037c571f5ce3fe1fde1b1328e3ed4c809d89cb3967b09a18acc0fe2f167) -->
```xml-slice
<Content><P>(1) Ein Recht ist bei der Feststellung des geringsten Gebots insoweit, als es zur Zeit der Eintragung des Versteigerungsvermerks aus dem Grundbuch ersichtlich war, nach dem Inhalt des Grundbuchs, im übrigen nur dann zu berücksichtigen, wenn es rechtzeitig angemeldet und, falls der Gläubiger widerspricht, glaubhaft gemacht wird.</P><P>(2) Von wiederkehrenden Leistungen, die nach dem Inhalt des Grundbuchs zu entrichten sind, brauchen die laufenden Beträge nicht angemeldet, die rückständigen nicht glaubhaft gemacht zu werden.</P><P>(3) Ansprüche nach § 10 Abs. 1 Nr. 2 sind bei der Anmeldung durch einen entsprechenden Titel oder durch die Niederschrift der Beschlüsse einschließlich ihrer Anlagen oder in sonst geeigneter Weise glaubhaft zu machen. Aus dem Vorbringen müssen sich die Zahlungspflicht, die Art und der Bezugszeitraum des Anspruchs sowie seine Fälligkeit ergeben.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 45 Abs. 1** (Berücksichtigung von Rechten bei der Feststellung des geringsten Gebots). Satz 1 of Abs. 1 carries all conditions of the rule: `Ein Recht ist bei der Feststellung des geringsten Gebots insoweit, als es zur Zeit der Eintragung des Versteigerungsvermerks aus dem Grundbuch ersichtlich war, nach dem Inhalt des Grundbuchs, im übrigen nur dann zu berücksichtigen, wenn es rechtzeitig angemeldet und, falls der Gläubiger widerspricht, glaubhaft gemacht wird.`

Out of scope: Abs. 2 (omission of the current amounts of recurring payments) and Abs. 3 (form of substantiation of claims under § 10 Abs. 1 Nr. 2). The cross-reference `§ 10 Abs. 1 Nr. 2` appears only in Abs. 3 and is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `right_at_minimum_bid` (trigger) | BOOL | `Ein Recht ist bei der Feststellung des geringsten Gebots` | `rightAtMinimumBid` |
| `apparent_in_grundbuch` | BOOL | `insoweit, als es zur Zeit der Eintragung des Versteigerungsvermerks aus dem Grundbuch ersichtlich war, nach dem Inhalt des Grundbuchs` | `apparentInGrundbuch` |
| `timely_registered` | BOOL | `wenn es rechtzeitig angemeldet` | `timelyRegistered` |
| `creditor_objects` | BOOL | `falls der Gläubiger widerspricht` | `creditorObjects` |
| `glaubhaft_gemacht` | BOOL | `glaubhaft gemacht wird` | `glaubhaftGemacht` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`zu berücksichtigen`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, and either `apparent_in_grundbuch` holds, or `timely_registered` holds and either the creditor does not object or `glaubhaft_gemacht` holds. In `holds` terms: `all` of the trigger and `any` of (`apparent_in_grundbuch`, `all` of (`timely_registered`, `any` of (`not creditor_objects`, `glaubhaft_gemacht`))).
- **`Negated`:** the trigger holds but neither alternative is met. Example: `Negated` with the right neither apparent nor registered.
- **`Silent`:** the trigger fails. No right is involved in the determination of the minimum bid, so Abs. 1 is not engaged.

The two alternatives of the `insoweit` clause (land register, or registration) are modelled as a disjunction. The statute gives no separate condition for the land-register alternative, so `apparent_in_grundbuch` appears without further requirements.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZvgS45`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: a registered right, creditor objects, right substantiated (`Holds`), versus the same right without substantiation (`Negated`). Only `glaubhaft_gemacht` differs.
- `holds_requires_trigger`: `Holds` forces the trigger.
- `holds_requires_grundbuch_or_registration`: `Holds` forces one of the two alternatives.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/anmeldender_berechtigter.json` (the right holder who registers a right) and `seats/glaeubiger.json` (the creditor who may object). Every statutory alternative has a seat question: the land-register alternative, the registration alternative, the objection and the substantiation.

`tests/mirror_cases.json` holds eleven cases: `Holds` through the land-register alternative, `Holds` through registration without objection, `Holds` through registration with objection and substantiation, `Negated` (neither alternative), and `Silent` (no trigger, with the other conditions present). Each element has one isolated flip case from a `Holds` base:
- `right_at_minimum_bid` flipped gives `Silent` (`ZVG45-B1`).
- `apparent_in_grundbuch` flipped gives `Negated` (`ZVG45-B2`), from the `Holds` base with the land-register alternative true, registration not timely, creditor objecting and not substantiated; once the land-register alternative is flipped, no alternative holds.
- `timely_registered` flipped gives `Negated` (`ZVG45-B3`).
- `glaubhaft_gemacht` flipped gives `Negated` (`ZVG45-B4`).

Note on the isolated flips: the statute is a disjunction. A single-element flip from a vector where the other alternative already holds would still give `Holds`. For that reason the base vector differs by element: `apparent_in_grundbuch` is flipped from a vector where the registration alternative does not hold, so that it is the only holding alternative. The `creditor_objects` flip from the no-objection `Holds` base (`ZVG45-C3`) produces the same input vector as the `glaubhaft_gemacht` flip (`ZVG45-B4`), so it is listed once.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, how the Grundbuch content is determined, the amount or priority of a right, the meaning of `rechtzeitig`, or the content of Abs. 2 and Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
