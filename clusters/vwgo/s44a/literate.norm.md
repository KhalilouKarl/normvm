# VwGO § 44a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 44a, 43470, 43786, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>Rechtsbehelfe gegen behördliche Verfahrenshandlungen können nur gleichzeitig mit den gegen die Sachentscheidung zulässigen Rechtsbehelfen geltend gemacht werden. Dies gilt nicht, wenn behördliche Verfahrenshandlungen vollstreckt werden können oder gegen einen Nichtbeteiligten ergehen.</P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 44a VwGO**. The section has no Absätze; the whole single-sentence rule and its "Dies gilt nicht, wenn …" exception clause is modelled. Nothing is out of scope within the slice.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `procedural_act_remedy` (trigger) | BOOL | `Rechtsbehelfe gegen behördliche Verfahrenshandlungen` | `proceduralActRemedy` |
| `act_enforceable` | BOOL | `wenn behördliche Verfahrenshandlungen vollstreckt werden können` (exception, first alternative) | `actEnforceable` |
| `addressed_to_nonparticipant` | BOOL | `oder gegen einen Nichtbeteiligten ergehen` (exception, second alternative) | `addressedToNonparticipant` |

The consequence (`nur gleichzeitig mit den gegen die Sachentscheidung zulässigen Rechtsbehelfen geltend gemacht werden`) is not an input element. `Holds` means that this consequence applies, that is, the remedy is bound to the remedies against the decision on the merits. The two exception alternatives are separate elements because the slice names them as separate alternatives joined by `oder`.

## Verdict rule

- **`Holds`:** the trigger holds, and neither `act_enforceable` nor `addressed_to_nonparticipant` holds (`holds` = `all` of the trigger and `not` of each exception alternative).
- **`Negated`:** the trigger holds and at least one exception alternative applies. Example: `Negated` with `act_enforceable` present (`factsEnforceable`).
- **`Silent`:** the trigger fails. No remedy is directed against a procedural act, so § 44a is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS44a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same remedy with no exception, `Holds`, versus the same remedy with the enforceability alternative present, `Negated`. Only `act_enforceable` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and the absence of both exception alternatives.
- `silent_requires_no_remedy`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/behoerde.json` (Behörde). Each seat asks one question per element, and the two exception questions cover both `oder` alternatives of the slice.

`tests/mirror_cases.json` holds seven cases: `Holds` (the base vector), `Silent` (no remedy), `Negated` with each exception alternative flipped in isolation, `Negated` with both present, and two `Silent` cases where the trigger is absent and an exception is present. The trigger flip from the `Holds` vector gives `Silent` (`VWGO44A-C2`); each exception flip gives `Negated` (`VWGO44A-C3`, `VWGO44A-C4`).

## Scope and limits

The verdict only states whether the conditions of § 44a are met in the input facts. It does not model what counts as a behördliche Verfahrenshandlung, how the remedies against the decision on the merits are determined, whether a particular decision is a Sachentscheidung, or the procedural consequences of a `Holds` verdict. The consequence clause is represented only by the `Holds` verdict.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
