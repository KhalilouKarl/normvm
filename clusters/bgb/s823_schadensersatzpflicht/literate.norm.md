# BGB § 823 — Schadensersatzpflicht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 823, 1316588, 1317139, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Wer vorsätzlich oder fahrlässig das Leben, den Körper, die Gesundheit, die Freiheit, das Eigentum oder ein sonstiges Recht eines anderen widerrechtlich verletzt, ist dem anderen zum Ersatz des daraus entstehenden Schadens verpflichtet.</P><P>(2) Die gleiche Verpflichtung trifft denjenigen, welcher gegen ein den Schutz eines anderen bezweckendes Gesetz verstößt. Ist nach dem Inhalt des Gesetzes ein Verstoß gegen dieses auch ohne Verschulden möglich, so tritt die Ersatzpflicht nur im Falle des Verschuldens ein.</P></Content>
```

## Modelled subsection

This cluster models **Abs. 1** only. Abs. 2 (Schutzgesetz) is out of scope and is not encoded in `tatbestand`.

## Tatbestand → elements

| Element id | Kind | Words of Abs. 1 it maps to | Lean field |
|---|---|---|---|
| `protected_interest_violated` (trigger, E1) | BOOL | „das Leben, den Körper, die Gesundheit, die Freiheit, das Eigentum oder ein sonstiges Recht eines anderen … verletzt" | `protectedInterestViolated` |
| `fault_intent_or_negligence` (E2) | BOOL | „vorsätzlich oder fahrlässig" | `faultIntentOrNegligence` |
| `wrongful` (E3) | BOOL | „widerrechtlich" | `wrongful` |
| `damage_arising` (E4) | BOOL | „ist dem anderen zum Ersatz des daraus entstehenden Schadens verpflichtet" | `damageArising` |

The manifest uses only Boolean elements. The text of Abs. 1 states no numeric threshold, so no integer element is declared.

## Verdict rule

- **`Silent`:** E1 is false. No violation of a protected interest of another person is present, so § 823 Abs. 1 is not engaged.
- **`Holds`:** E1 holds and E2, E3 and E4 all hold.
- **`Negated`:** E1 holds but at least one of E2, E3, E4 fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no violation, all elements false → `Silent`.
- `negated_witness`: violation, no fault, wrongful and damage → `Negated`.
- `holds_witness`: violation, fault, wrongful and damage → `Holds`.
- `boundary_witness`: 3 of 4 elements (no fault) versus 4 of 4 elements, with the count rising by exactly one and the verdict changing from `Negated` to `Holds`.
- `holds_requires_all_elements` and `silent_requires_no_violation` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (claimant, injured party) and `seats/beklagter.json` (respondent, alleged injurer) both map the four core fields under distinct terminology. `tests/mirror_cases.json` holds seven fixtures covering `Holds`, `Negated` and `Silent`, including a boundary fixture for each element.

## Scope limits

- Only Abs. 1 is modelled. Abs. 2 is not encoded.
- Terms such as „Rechtsgut", „widerrechtlich" and „Verschulden" are represented as Boolean facts supplied per case. The cluster does not decide how a given fact pattern falls under them.
- The Abs. 1 list of protected interests is kept as one element. It is not split into one element per interest.
- The sub-elements of Verschulden (Vorsatz and Fahrlässigkeit) are collapsed into one element, E2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
