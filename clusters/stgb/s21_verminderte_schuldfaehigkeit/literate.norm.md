# StGB § 21 — Verminderte Schuldfähigkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 21, 118046, 118314, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>Ist die Fähigkeit des Täters, das Unrecht der Tat einzusehen oder nach dieser Einsicht zu handeln, aus einem der in § 20 bezeichneten Gründe bei Begehung der Tat erheblich vermindert, so kann die Strafe nach § 49 Abs. 1 gemildert werden.</P></Content>
```

## Modelled subsection

The pinned slice is a single operative sentence without an Absatz marker. This cluster models that sentence (the Verminderte-Schuldfähigkeit condition and its consequence). No other part of § 21 is in the slice, so nothing else is out of scope within this unit. The consequence ("kann die Strafe ... gemildert werden") is not an element; `Holds` means only that the conditions of the sentence are met. Whether the mitigation is applied is discretionary ("kann") and is not decided here.

## Tatbestand → elements

| Element id | Statutory words (from the slice) | Kind |
|---|---|---|
| `capacity_reduced` (trigger) | "Ist die Fähigkeit des Täters, das Unrecht der Tat einzusehen oder nach dieser Einsicht zu handeln, ... vermindert" | BOOL |
| `cause_in_s20_ground` | "aus einem der in § 20 bezeichneten Gründe" | BOOL |
| `at_time_of_act` | "bei Begehung der Tat" | BOOL |
| `reduction_considerable` | "erheblich vermindert" | BOOL |

- `capacity_reduced` covers both alternatives of the slice: "einzusehen" (appreciation of wrongness) and "nach dieser Einsicht zu handeln" (acting on that appreciation).
- The slice states no number, so no integer element is used.

## Verdict rule

- `Silent`: `capacity_reduced` is false. § 21 is not engaged.
- `Holds`: `capacity_reduced`, `cause_in_s20_ground`, `at_time_of_act` and `reduction_considerable` all hold.
- `Negated`: `capacity_reduced` holds but at least one of the other three elements fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: two inputs that differ only in `reduction_considerable` (considerable versus not considerable) give `Holds` versus `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_reduction` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope and limits

- The § 20 grounds are only referenced by the slice ("in § 20 bezeichneten Gründe"). This cluster does not model what those grounds are; `cause_in_s20_ground` is a Boolean input.
- "Erheblich" and "vermindert" are taken as Boolean inputs, not as measured quantities.
- The mitigation consequence under § 49 Abs. 1 is not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
