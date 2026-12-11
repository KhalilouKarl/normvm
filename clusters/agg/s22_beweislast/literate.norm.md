# AGG § 22 — Beweislast

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(agg, § 22, 33617, 33912, 28f399667634fbf6e99cf0640fc286ef3c3e5d32ab1b57b45c657c7b35e322b1) -->
```xml-slice
<Content><P>Wenn im Streitfall die eine Partei Indizien beweist, die eine Benachteiligung wegen eines in § 1 genannten Grundes vermuten lassen, trägt die andere Partei die Beweislast dafür, dass kein Verstoß gegen die Bestimmungen zum Schutz vor Benachteiligung vorgelegen hat.</P></Content>
```

## Tatbestand → elements

This cluster models the single sentence of § 22 (there is one Absatz, no Satz 2). The rule is: where a dispute exists, one party proves indicia that suggest a disadvantage on a ground named in § 1, and the other party then bears the burden of proving that no breach of the protection provisions occurred. The burden itself is the legal consequence and is not an input; `Holds` means the consequence applies.

Elements are conditions only, mapped to the words of the slice:

| Element id | Statutory words | Lean field |
|---|---|---|
| `dispute_in_litigation` (A1, trigger) | „Wenn im Streitfall" | `disputeInLitigation` |
| `indicia_proven_by_one_party` (A2) | „die eine Partei Indizien beweist" | `indiciaProvenByOneParty` |
| `indicia_point_to_section1_ground` (A3) | „die eine Benachteiligung wegen eines in § 1 genannten Grundes vermuten lassen" | `indiciaPointToSection1Ground` |

Not modelled as elements: „trägt die andere Partei die Beweislast dafür, dass kein Verstoß … vorgelegen hat" (the consequence, so it stays outside the input set).

## Verdict rule

- **`Silent`:** `dispute_in_litigation` is false. § 22 is not engaged.
- **`Holds`:** a dispute exists, and A2 and A3 both hold. The burden shift applies.
- **`Negated`:** a dispute exists, but A2 or A3 fails.

Integer elements: none. The slice states no number, so no threshold is modelled.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 2 of 3 conditions (indicia proven, no § 1 ground, `Negated`) versus 3 of 3 (`Holds`), with the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_dispute` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six fixtures: Holds, three Negated (including one isolated flip per element of the Holds vector), and two Silent (one isolated flip of the trigger, one all-false vector).

## Opposing seats

Two seats: `seats/indizienpartei.json` (party proving the indicia) and `seats/gegenpartei.json` (the other party, who bears the burden of showing no breach). Both map exactly the three element ids, and both questions cover the „die eine Partei" and „Benachteiligung … in § 1 genannten Grundes" wording.

## Scope

Only the single sentence of § 22 (the pinned slice) is modelled. The sentence refers to the protection provisions and to the grounds named in § 1; neither is modelled here. Which grounds § 1 names is not an input of this cluster. The consequence of the burden allocation is not part of the verdict. The procedural question of how indicia are proven is not modelled.

## Contested doctrine (*Streitstand*)

No Streitstand is recorded for this norm in this cluster. Recording any split would require `registers/forks.json`, which is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
