# JGG § 3 — Verantwortlichkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(jgg, § 3, 64015, 64415, 5049ffa276569e6e739d22458f55635219f467c2c1d84c2f1c70d6ed332eac85) -->
```xml-slice
<Content><P>Ein Jugendlicher ist strafrechtlich verantwortlich, wenn er zur Zeit der Tat nach seiner sittlichen und geistigen Entwicklung reif genug ist, das Unrecht der Tat einzusehen und nach dieser Einsicht zu handeln. Zur Erziehung eines Jugendlichen, der mangels Reife strafrechtlich nicht verantwortlich ist, kann der Richter dieselben Maßnahmen anordnen wie das Familiengericht.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 3 Satz 1** (Ein Jugendlicher ist strafrechtlich verantwortlich, wenn er zur Zeit der Tat nach seiner sittlichen und geistigen Entwicklung reif genug ist, das Unrecht der Tat einzusehen und nach dieser Einsicht zu handeln). Out of scope: § 3 Satz 2 (Anordnung von Erziehungsmaßnahmen durch den Richter bei fehlender Reife). The legal consequence of Satz 1 (ist strafrechtlich verantwortlich) is not an element; `Holds` means that the consequence applies.

The slice states no number, so no integer element is used. The age of the Jugendlichen is not stated in the slice and is not quoted here; the trigger is therefore a Boolean input.

| Element id | Words of the slice (Satz 1) | Kind | Role |
|---|---|---|---|
| `jugendlicher_tat` | „Ein Jugendlicher ist strafrechtlich verantwortlich“ (Subjekt der Regel, Tat eines Jugendlichen) | BOOL | `trigger` |
| `einsicht_unrecht` | „wenn er zur Zeit der Tat nach seiner sittlichen und geistigen Entwicklung reif genug ist, das Unrecht der Tat einzusehen“ | BOOL | condition in `holds` |
| `handeln_nach_einsicht` | „und nach dieser Einsicht zu handeln“ | BOOL | condition in `holds` |

The two capacity conditions are modelled as separate elements because the slice names two distinct requirements: insight into the wrongfulness of the act, and acting in accordance with that insight. Both carry the time reference „zur Zeit der Tat“ and the basis „nach seiner sittlichen und geistigen Entwicklung“.

## Verdict rule

- **`Silent`:** `jugendlicher_tat` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `einsicht_unrecht` and `handeln_nach_einsicht` are both true.
- **`Negated`:** the trigger is true, but at least one of the two capacity conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Negated boundary cases (one flip per capacity element from the Holds vector), one Silent boundary case (trigger flipped from the Holds vector), one Silent base case, and one Negated case with both capacity elements false.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `einsicht_unrecht` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/staatsanwaltschaft.json` (verfolgende Stelle) and `seats/beschuldigte_person.json` (beschuldigte Person) map the same three core fields. The capacity questions on both seats name both „sittlichen“ and „geistigen“ Entwicklung and both capacity alternatives („das Unrecht der Tat einzusehen“ and „nach dieser Einsicht zu handeln“).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
