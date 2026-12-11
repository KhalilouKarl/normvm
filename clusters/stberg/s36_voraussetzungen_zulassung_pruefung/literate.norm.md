# StBerG § 36 — Voraussetzungen für die Zulassung zur Prüfung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 36, 139353, 141899, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Die Zulassung zur Steuerberaterprüfung setzt voraus, dass der Bewerber, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">ein wirtschaftswissenschaftliches oder rechtswissenschaftliches Hochschulstudium oder ein anderes Hochschulstudium mit wirtschaftswissenschaftlicher Fachrichtung erfolgreich abgeschlossen hat und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">danach praktisch tätig gewesen ist.</LA></DD></DL>Die praktische Tätigkeit muss über einen Zeitraum von mindestens drei Jahren ausgeübt worden sein, wenn die Regelstudienzeit des Hochschulstudiums nach Satz 1 Nr. 1 weniger als vier Jahre beträgt, sonst über einen Zeitraum von mindestens zwei Jahren. Wurde in einem Hochschulstudium nach Satz 1 Nr. 1 ein erster berufsqualifizierender Abschluss und in einem, einen solchen ersten Abschluss voraussetzenden, weiteren Hochschulstudium nach Satz 1 Nr. 1 ein weiterer berufsqualifizierender Abschluss erworben, werden die Regelstudienzeiten beider Studiengänge zusammengerechnet; Zeiten der praktischen Tätigkeit werden berücksichtigt, soweit sie nach dem Erwerb des ersten berufsqualifizierenden Abschlusses liegen.</P><P>(2) Ein Bewerber ist zur Steuerberaterprüfung auch zuzulassen, wenn er <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">eine Abschlussprüfung in einem kaufmännischen Ausbildungsberuf bestanden hat oder eine andere gleichwertige Vorbildung besitzt und nach Abschluss der Ausbildung acht Jahre oder im Falle der erfolgreich abgelegten Prüfung zum geprüften Bilanzbuchhalter oder Steuerfachwirt sechs Jahre praktisch tätig gewesen ist oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Finanzverwaltung als Beamter des gehobenen Dienstes oder als vergleichbarer Angestellter angehört oder angehört hat und bei ihr mindestens sechs Jahre als Sachbearbeiter oder in mindestens gleichwertiger Stellung praktisch tätig gewesen ist.</LA></DD></DL></P><P>(3) Die in den Absätzen 1 und 2 geforderte praktische Tätigkeit muss sich in einem Umfang von mindestens 16 Wochenstunden auf das Gebiet der von den Bundes- oder Landesfinanzbehörden verwalteten Steuern erstrecken.</P><P>(4) Nachweise über das Vorliegen der in den Absätzen 1 bis 3 genannten Voraussetzungen sind nach Maßgabe der Bestimmungen des amtlichen Vordrucks zu erbringen, der gemäß § 158 Nr. 1 Buchstabe a eingeführt worden ist. Der Bewerber hat diese Unterlagen seinem Antrag auf Zulassung zur Prüfung beizufügen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 36 Abs. 1 Satz 1** (Zulassung zur Steuerberaterprüfung: Voraussetzungen Hochschulstudium und praktische Tätigkeit). The statute states the requirement as `setzt voraus, dass der Bewerber, 1. … erfolgreich abgeschlossen hat und 2. danach praktisch tätig gewesen ist.` Satz 2 adds the duration of the practice (`über einen Zeitraum von mindestens drei Jahren … sonst … zwei Jahren`). Satz 2 is part of the same fact (the practice period required by Satz 1 Nr. 2) and is therefore folded into one element.

Out of scope: Abs. 1 Satz 2 Regelstudienzeit aggregation for two degrees (only its outcome enters the period element), Abs. 2 (alternative admission routes for commercial training, Finanzverwaltung), Abs. 3 (16 Wochenstunden, tax-area scope), Abs. 4 (proof documents and forms).

Durations are stated in years, so they are modelled as a BOOL condition and not as an integer (no DAYS or ENUM element for years).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `admission_requested` (trigger) | BOOL | `Die Zulassung zur Steuerberaterprüfung setzt voraus, dass der Bewerber` | `admissionRequested` |
| `degree_completed` | BOOL | `ein wirtschaftswissenschaftliches oder rechtswissenschaftliches Hochschulstudium oder ein anderes Hochschulstudium mit wirtschaftswissenschaftlicher Fachrichtung erfolgreich abgeschlossen hat` (Satz 1 Nr. 1) | `degreeCompleted` |
| `practice_period_met` | BOOL | `danach praktisch tätig gewesen ist` (Satz 1 Nr. 2) with `über einen Zeitraum von mindestens drei Jahren … sonst über einen Zeitraum von mindestens zwei Jahren` (Satz 2) | `practicePeriodMet` |

No element is an integer: the period is expressed in years, so the period requirement is a single BOOL condition. The alternative periods (three years when the Regelstudienzeit is under four years, otherwise two years) are not split into separate elements. The consequence (`zuzulassen`, admission) is not an input element. `Holds` means that the conditions of Satz 1 are met.

## Verdict rule

- **`Holds`:** `admission_requested`, `degree_completed` and `practice_period_met` all hold (`holds` = `all` of the three).
- **`Negated`:** the trigger holds but the degree or the practice period is not established.
- **`Silent`:** the trigger fails. No admission to the Steuerberaterprüfung is requested, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS36`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same applicant with all conditions met, `Holds`, versus the same applicant without the practice period, `Negated`. Only `practice_period_met` differs.
- `holds_requires_all_elements`: `Holds` forces every element.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/bewerber.json` (Bewerber) and `seats/behoerde.json` (Behörde als Zulassungsstelle). `tests/mirror_cases.json` holds six cases: `Holds`, two `Negated` cases (one isolated flip per element from the `Holds` vector, plus one with multiple failures), and `Silent` cases (the trigger flipped, and no element met).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model the Regelstudienzeit calculation, the aggregation of two degrees, the alternative routes of Abs. 2, the tax-area requirement of Abs. 3 or the proof procedure of Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
