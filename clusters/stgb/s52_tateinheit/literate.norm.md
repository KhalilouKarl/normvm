# StGB § 52 Abs. 4 — Nebenstrafen, Nebenfolgen und Maßnahmen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 52, 154130, 154779, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>(1) Verletzt dieselbe Handlung mehrere Strafgesetze oder dasselbe Strafgesetz mehrmals, so wird nur auf eine Strafe erkannt.</P><P>(2) Sind mehrere Strafgesetze verletzt, so wird die Strafe nach dem Gesetz bestimmt, das die schwerste Strafe androht. Sie darf nicht milder sein, als die anderen anwendbaren Gesetze es zulassen.</P><P>(3) Geldstrafe kann das Gericht unter den Voraussetzungen des § 41 neben Freiheitsstrafe gesondert verhängen.</P><P>(4) Auf Nebenstrafen, Nebenfolgen und Maßnahmen (§ 11 Absatz 1 Nummer 8) muss oder kann erkannt werden, wenn eines der anwendbaren Gesetze dies vorschreibt oder zulässt.</P></Content>
```

## Modelled subsection

Modelled: § 52 Absatz 4 (the verbatim slice above). Subsections (1) (same act, one penalty), (2) (heavier-penalty law and its lower bound), and (3) (separate fine under § 41) are out of scope for this cluster.

## Tatbestand → elements

| Element (`id`) | Statutory words (Abs. 4) | Kind |
|---|---|---|
| `ancillary_sanction` | "Nebenstrafen, Nebenfolgen und Maßnahmen (§ 11 Absatz 1 Nummer 8)" | BOOL (trigger) |
| `prescribed_by_applicable_law` | "eines der anwendbaren Gesetze dies vorschreibt" | BOOL |
| `permitted_by_applicable_law` | "eines der anwendbaren Gesetze dies zulässt" | BOOL |

The consequence words ("muss oder kann erkannt werden") are not an element. The `holds` condition is `all(ancillary_sanction, any(prescribed_by_applicable_law, permitted_by_applicable_law))`. No integer element is used, because the modelled subsection states no number.

## Three-Valued Verdict

- **`Silent`:** `ancillary_sanction` is false. The item is not a Nebenstrafe, Nebenfolge or Maßnahme, and § 52 Abs. 4 is not engaged.
- **`Holds`:** `ancillary_sanction` is true and at least one of the two applicable-law alternatives holds.
- **`Negated`:** `ancillary_sanction` is true and neither alternative holds.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`): `silent_witness`, `negated_witness`, `holds_witness`, `boundary_witness` (flipping only `prescribed_by_applicable_law` from Holds gives Negated), `holds_requires_ancillary` and `holds_requires_some_alternative`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Test vectors

`tests/mirror_cases.json` holds seven vectors. Isolated boundary cases: flipping `ancillary_sanction` gives Silent (C5, C6); flipping `prescribed_by_applicable_law` and `permitted_by_applicable_law` gives the same Negated vector (C4), which serves as the boundary case for both alternatives.

## Opposing Seats

`seats/anklage.json` (prosecution) and `seats/verteidigung.json` (defence) map the same three core fields. Both cover every alternative in the Abs. 4 wording: "Nebenstrafe", "Nebenfolge" and "Maßnahme", and separately "vorschreibt" and "zulässt".

## Scope Limits

Only § 52 Abs. 4 is modelled. The cluster does not decide whether a given measure is a Nebenstrafe, Nebenfolge or Maßnahme under § 11 Absatz 1 Nummer 8. That classification is taken as a Boolean input. Abs. 1 to 3 are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
