# ZPO § 581 — Besondere Voraussetzungen der Restitutionsklage

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 581, 697100, 697581, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) In den Fällen des vorhergehenden Paragraphen Nummern 1 bis 5 findet die Restitutionsklage nur statt, wenn wegen der Straftat eine rechtskräftige Verurteilung ergangen ist oder wenn die Einleitung oder Durchführung eines Strafverfahrens aus anderen Gründen als wegen Mangels an Beweis nicht erfolgen kann.</P><P>(2) Der Beweis der Tatsachen, welche die Restitutionsklage begründen, kann durch den Antrag auf Parteivernehmung nicht geführt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 581 Abs. 1** (Restitutionsklage in den Fällen des § 580 Nr. 1 bis 5 findet nur statt, wenn die beiden Alternativen des Satzes gegeben sind). Abs. 2 (Beweis der Tatsachen nicht durch Parteivernehmung) is out of scope and not modelled.

The cross-reference `vorhergehenden Paragraphen Nummern 1 bis 5` is kept as the trigger element `restitutionsgrund_nr1_bis5`. The contents of § 580 Nr. 1 bis 5 are not quoted here and are not modelled; the trigger is only the Boolean fact that the case is one of those numbers.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `restitutionsgrund_nr1_bis5` (trigger) | BOOL | `In den Fällen des vorhergehenden Paragraphen Nummern 1 bis 5` | `restitutionsgrundNr1Bis5` |
| `verurteilung_wegen_straftat` | BOOL | `wenn wegen der Straftat eine rechtskräftige Verurteilung ergangen ist` | `verurteilungWegenStraftat` |
| `strafverfahren_nicht_moeglich` | BOOL | `oder wenn die Einleitung oder Durchführung eines Strafverfahrens aus anderen Gründen als wegen Mangels an Beweis nicht erfolgen kann` | `strafverfahrenNichtMoeglich` |

No element is an integer: the slice states no amount, period or count. The consequence (`findet die Restitutionsklage nur statt`) is not an input element; `Holds` means that the admissibility condition of Abs. 1 is met. The two alternatives are joined by `oder` and are therefore modelled as `any`.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `verurteilung_wegen_straftat` and `strafverfahren_nicht_moeglich` holds (`holds` = `any` of the two).
- **`Negated`:** the trigger holds and neither alternative holds.
- **`Silent`:** the trigger fails. The case is not one of Nummern 1 bis 5, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS581`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: a case with the conviction alternative present, `Holds`, versus the same case without it, `Negated`. Only `verurteilung_wegen_straftat` differs.
- `holds_requires_some_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Each seat asks about the trigger and about both alternatives. `tests/mirror_cases.json` holds seven cases: `Holds` for each alternative alone and for both together, `Negated` with neither alternative, and `Silent` for the trigger being absent (with either alternative, and with both false).

Note on the isolated flips: the two alternatives are joined by `oder`, so flipping one alternative from a `Holds` vector does not by itself change the verdict when the other alternative holds. The single isolated `Negated` vector (`ZPO581-C4`) is therefore shared by the two alternatives; the trigger flips are `ZPO581-C5` and `ZPO581-C6`, each `Silent`.

## Scope and limits

The verdict only states whether the admissibility condition of Abs. 1 is met in the input facts. It does not model the cases of § 580 Nr. 1 bis 5, how the facts are established, the consequences of a dismissed Klage, or Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
