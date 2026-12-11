# VwGO § 16 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 16, 22015, 22341, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>Bei dem Oberverwaltungsgericht und bei dem Verwaltungsgericht können auf Lebenszeit ernannte Richter anderer Gerichte und ordentliche Professoren des Rechts für eine bestimmte Zeit von mindestens zwei Jahren, längstens jedoch für die Dauer ihres Hauptamts, zu Richtern im Nebenamt ernannt werden.</P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 16** (Ernennung von Richtern im Nebenamt bei dem Oberverwaltungsgericht und dem Verwaltungsgericht). § 16 consists of this one sentence, which is modelled in full. There are no other subsections in the pinned slice.

The sentence names the appointment scope (`Bei dem Oberverwaltungsgericht und bei dem Verwaltungsgericht`), the persons who may be appointed (`auf Lebenszeit ernannte Richter anderer Gerichte und ordentliche Professoren des Rechts`), and the term limits (`für eine bestimmte Zeit von mindestens zwei Jahren, längstens jedoch für die Dauer ihres Hauptamts`). The consequence (`zu Richtern im Nebenamt ernannt werden`) is not an input element. `Holds` means that the conditions of the sentence are met.

Periods are stated in years, so they are modelled as BOOL elements, not as integers. The slice states no amount in days or euros, and no integer element is used.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `at_ovg_or_vg` (trigger) | BOOL | `Bei dem Oberverwaltungsgericht und bei dem Verwaltungsgericht` | `atOvgOrVg` |
| `qualified_person` | BOOL | `auf Lebenszeit ernannte Richter anderer Gerichte und ordentliche Professoren des Rechts` | `qualifiedPerson` |
| `fixed_term_at_least_two_years` | BOOL | `für eine bestimmte Zeit von mindestens zwei Jahren` | `fixedTermAtLeastTwoYears` |
| `term_not_longer_than_main_office` | BOOL | `längstens jedoch für die Dauer ihres Hauptamts` | `termNotLongerThanMainOffice` |

The element `qualified_person` covers both statutory alternatives (Richter anderer Gerichte auf Lebenszeit and ordentlicher Professor des Rechts) in one condition, and the seat questions name both alternatives.

## Verdict rule

- **`Holds`:** the trigger holds, `qualified_person`, `fixed_term_at_least_two_years` and `term_not_longer_than_main_office` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three conditions fails. Example: `Negated` with `qualified_person` false (test `VWGO16-C2`).
- **`Silent`:** the trigger fails. The appointment does not concern the Oberverwaltungsgericht or the Verwaltungsgericht, so § 16 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS16`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same appointment with all conditions met, `Holds`, versus the same appointment where the term is longer than the duration of the main office, `Negated`. Only `term_not_longer_than_main_office` differs.
- `holds_requires_all_elements`: `Holds` forces every condition of the sentence.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/behoerde.json` (Ernennende Stelle) and `seats/bewerber.json` (Person to be appointed). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no appointment at the OVG or VG, all false), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the three condition flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 16 are met in the input facts. It does not model the selection procedure, the consent of the court or of the appointed person, the content of the Hauptamt, or the procedural consequences of an appointment. The terms `Richter im Nebenamt`, `Hauptamt` and `ordentlicher Professor des Rechts` are used only as words of the slice and are not further defined here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
