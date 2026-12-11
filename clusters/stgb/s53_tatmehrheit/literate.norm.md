# StGB § 53 — Tatmehrheit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 53, 155019, 155574, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>(1) Hat jemand mehrere Straftaten begangen, die gleichzeitig abgeurteilt werden, und dadurch mehrere Freiheitsstrafen oder mehrere Geldstrafen verwirkt, so wird auf eine Gesamtstrafe erkannt.</P><P>(2) Trifft Freiheitsstrafe mit Geldstrafe zusammen, so wird auf eine Gesamtstrafe erkannt. Jedoch kann das Gericht auf Geldstrafe auch gesondert erkennen; soll in diesen Fällen wegen mehrerer Straftaten Geldstrafe verhängt werden, so wird insoweit auf eine Gesamtgeldstrafe erkannt.</P><P>(3) § 52 Abs. 3 und 4 gilt sinngemäß.</P></Content>
```

## Tatbestand → elements

This cluster models **Abs. 1** of § 53 only. Abs. 2 (Freiheitsstrafe zusammen mit Geldstrafe) and Abs. 3 (Verweis auf § 52 Abs. 3 und 4) are out of scope.

| Element (`tatbestand`) | Words of the slice (Abs. 1) |
|---|---|
| `mehrere_straftaten` (trigger) | „Hat jemand mehrere Straftaten begangen" |
| `gleichzeitig_abgeurteilt` | „die gleichzeitig abgeurteilt werden" |
| `mehrfach_verwirkt` | „dadurch mehrere Freiheitsstrafen oder mehrere Geldstrafen verwirkt" |

The element `mehrfach_verwirkt` covers both alternatives of the slice („mehrere Freiheitsstrafen oder mehrere Geldstrafen"). The seats ask about both.

The consequence („so wird auf eine Gesamtstrafe erkannt") is not an element. A `Holds` verdict means that the consequence applies.

## Verdict rule

- **`Silent`:** `mehrere_straftaten` is false. § 53 is not engaged.
- **`Holds`:** `mehrere_straftaten`, `gleichzeitig_abgeurteilt` and `mehrfach_verwirkt` all hold.
- **`Negated`:** `mehrere_straftaten` holds, but at least one of the other two fails.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds vector versus the same vector with `gleichzeitig_abgeurteilt` flipped to false (Holds → Negated).
- `holds_requires_all_elements` and `silent_requires_no_offences` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six fixtures. They cover Holds, Silent (trigger flipped), Negated (each non-trigger element flipped), and two further distinct vectors.

## Opposing seats

`seats/staatsanwaltschaft.json` (public prosecution) and `seats/angeklagte.json` (accused person) map the same three core fields.

## Scope limits

- Only Abs. 1 is modelled. The integer thresholds are not part of this rule, so there are no integer elements.
- Only the three conditions named in Abs. 1 are inputs. Other conditions of the Gesamtstrafe rules, including the sentencing decision of the court, are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
