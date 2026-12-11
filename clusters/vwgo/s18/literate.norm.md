# VwGO § 18 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 18, 23212, 23592, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>Zur Deckung eines nur vorübergehenden Personalbedarfs kann ein Beamter auf Lebenszeit mit der Befähigung zum Richteramt für die Dauer von mindestens zwei Jahren, längstens jedoch für die Dauer seines Hauptamts, zum Richter auf Zeit ernannt werden. § 15 Absatz 1 Satz 1 und 3 sowie Absatz 2 des Deutschen Richtergesetzes ist entsprechend anzuwenden.</P></Content>
```


## Tatbestand → elements

Modelled provision: **VwGO § 18** (Ernennung zum Richter auf Zeit). The pinned slice is a single paragraph without an Absatz number; its operative sentence (`Zur Deckung eines nur vorübergehenden Personalbedarfs kann ein Beamter auf Lebenszeit ... zum Richter auf Zeit ernannt werden.`) is modelled. The second sentence (`§ 15 Absatz 1 Satz 1 und 3 sowie Absatz 2 des Deutschen Richtergesetzes ist entsprechend anzuwenden.`) is a cross-reference to another statute and is not modelled.

Out of scope: the content of § 15 DRiG (cross-reference only), the procedure for the appointment, and the consequences of the appointment (the appointment itself and its legal effects).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `appointment_considered` (trigger) | BOOL | `zum Richter auf Zeit ernannt werden` (the appointment in view; presupposed by the rule) | `appointmentConsidered` |
| `temporary_need` | BOOL | `Zur Deckung eines nur vorübergehenden Personalbedarfs` | `temporaryNeed` |
| `civil_servant_for_life` | BOOL | `ein Beamter auf Lebenszeit` | `civilServantForLife` |
| `judicial_qualification` | BOOL | `mit der Befähigung zum Richteramt` | `judicialQualification` |
| `term_within_bounds` | BOOL | `für die Dauer von mindestens zwei Jahren, längstens jedoch für die Dauer seines Hauptamts` | `termWithinBounds` |

No element is an integer. The slice states the term limits in years and in terms of the main office, so the term is one Boolean element (`termWithinBounds`) and no day, cent or count value is invented. The consequence (`ernannt werden`) is not an input element: `Holds` means that the conditions of the sentence are met.

## Verdict rule

- **`Holds`:** the trigger holds and `temporary_need`, `civil_servant_for_life`, `judicial_qualification` and `term_within_bounds` all hold (`holds` = `all` of the five elements).
- **`Negated`:** the trigger holds but at least one condition fails.
- **`Silent`:** the trigger fails. No appointment is under consideration, so § 18 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS18`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same appointment with all conditions met, `Holds`, versus the same appointment with `term_within_bounds` absent, `Negated`. Only `term_within_bounds` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_appointment`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/ernennungsbehoerde.json` (Ernennungsbehörde) and `seats/betroffener_beamter.json` (betroffener Beamter). The seat question for `term_within_bounds` asks about both the minimum of two years and the maximum of the main office, so every alternative of that element is covered.

`tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (multiple failures), `Silent` (no appointment, all false), `Silent` (trigger absent with all conditions true), and one isolated flip per condition from the `Holds` vector (`Negated` for each of the four conditions).

## Scope and limits

The verdict states only whether the conditions of the operative sentence of § 18 are met in the input facts. It does not model how the facts are established, the reasons for a particular appointment, or the consequences of the appointment under the Deutsches Richtergesetz.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
