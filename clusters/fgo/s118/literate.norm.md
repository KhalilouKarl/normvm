# FGO § 118 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(fgo, § 118, 135669, 136613, 0ca08cc0abd790da04ce3d8f7707950c8e837234a28a50669a02118729abcafe) -->
```xml-slice
<Content><P>(1) Die Revision kann nur darauf gestützt werden, dass das angefochtene Urteil auf der Verletzung von Bundesrecht beruhe. Soweit im Fall des § 33 Abs. 1 Nr. 4 die Vorschriften dieses Unterabschnitts durch Landesgesetz für anwendbar erklärt werden, kann die Revision auch darauf gestützt werden, dass das angefochtene Urteil auf der Verletzung von Landesrecht beruhe.</P><P>(2) Der Bundesfinanzhof ist an die in dem angefochtenen Urteil getroffenen tatsächlichen Feststellungen gebunden, es sei denn, dass in bezug auf diese Feststellungen zulässige und begründete Revisionsgründe vorgebracht sind.</P><P>(3) Wird die Revision auf Verfahrensmängel gestützt und liegt nicht zugleich eine der Voraussetzungen des § 115 Abs. 2 Nr. 1 und 2 vor, so ist nur über die geltend gemachten Verfahrensmängel zu entscheiden. Im Übrigen ist der Bundesfinanzhof an die geltend gemachten Revisionsgründe nicht gebunden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 118 Abs. 3 Satz 1** (first sentence only). Scope: Abs. 1 (grounds of revision, federal and state law), Abs. 2 (binding effect on factual findings) and Abs. 3 Satz 2 (no binding effect on the grounds raised) are out of scope and are not modelled here.

| Element id | Kind | Statutory words (slice) | Role |
|---|---|---|---|
| `procedural_ground_invoked` | BOOL | „Wird die Revision auf Verfahrensmängel gestützt" | E1, trigger |
| `section115_nr1_met` | BOOL | „eine der Voraussetzungen des § 115 Abs. 2 Nr. 1" | E2, condition (alternative 1 of the negative clause) |
| `section115_nr2_met` | BOOL | „eine der Voraussetzungen des § 115 Abs. 2 Nr. 1 und 2" (Nr. 2 alternative) | E3, condition (alternative 2 of the negative clause) |

The negative clause „und liegt nicht zugleich eine der Voraussetzungen des § 115 Abs. 2 Nr. 1 und 2 vor" is split into E2 and E3, one per enumerated number. Both are BOOL because the slice states no numeric threshold for them. No integer element is used in this subsection.

The consequence sentence „so ist nur über die geltend gemachten Verfahrensmängel zu entscheiden" is the legal consequence and is not an element. `Holds` means that consequence applies.

## Verdict rule

- **Silent:** `procedural_ground_invoked` is false. Satz 1 is not engaged (trigger).
- **Holds:** `procedural_ground_invoked` is true and both `section115_nr1_met` and `section115_nr2_met` are false. The decision is limited to the asserted procedural defects.
- **Negated:** `procedural_ground_invoked` is true and at least one of `section115_nr1_met`, `section115_nr2_met` is true. The limitation of Satz 1 does not apply.

Holds expression: `all[ procedural_ground_invoked, not(any[ section115_nr1_met, section115_nr2_met ]) ]`.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FgoS118`):
- `silent_witness`: all three elements false.
- `negated_witness`: E1 true, E2 true, E3 false.
- `holds_witness`: E1 true, E2 false, E3 false.
- `boundary_witness`: the Holds vector and the vector with only E2 flipped give Holds and Negated.
- `holds_requires_all_elements` and `silent_requires_no_procedural_ground` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness` for `evalVerdict`.

`tests/mirror_cases.json` holds six fixtures: the Holds vector, one isolated flip per element (E1 gives Silent, E2 and E3 give Negated), and two further vectors (both § 115 conditions present; no procedural ground with both conditions present).

## Opposing seats

- `seats/revisionsklaeger.json` (Revisionskläger) and `seats/revisionsbeklagte.json` (Revisionsbeklagte) both map the three core fields. Each § 115 Abs. 2 alternative (Nr. 1 and Nr. 2) has its own question.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
