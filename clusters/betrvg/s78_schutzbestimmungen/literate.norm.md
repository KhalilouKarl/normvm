# BetrVG § 78 — Schutzbestimmungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 78, 132565, 133658, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>Die Mitglieder des Betriebsrats, des Gesamtbetriebsrats, des Konzernbetriebsrats, der Jugend- und Auszubildendenvertretung, der Gesamt-Jugend- und Auszubildendenvertretung, der Konzern-Jugend- und Auszubildendenvertretung, des Wirtschaftsausschusses, der Bordvertretung, des Seebetriebsrats, der in § 3 Abs. 1 genannten Vertretungen der Arbeitnehmer, der Einigungsstelle, einer tariflichen Schlichtungsstelle (§ 76 Abs. 8) und einer betrieblichen Beschwerdestelle (§ 86) sowie Auskunftspersonen (§ 80 Absatz 2 Satz 4) dürfen in der Ausübung ihrer Tätigkeit nicht gestört oder behindert werden. Sie dürfen wegen ihrer Tätigkeit nicht benachteiligt oder begünstigt werden; dies gilt auch für ihre berufliche Entwicklung. Eine Begünstigung oder Benachteiligung liegt im Hinblick auf das gezahlte Arbeitsentgelt nicht vor, wenn das Mitglied einer in Satz 1 genannten Vertretung in seiner Person die für die Gewährung des Arbeitsentgelts erforderlichen betrieblichen Anforderungen und Kriterien erfüllt und die Festlegung nicht ermessensfehlerhaft erfolgt.</P></Content>
```

## Modelled Subsection

Modelled: **§ 78 Satz 1** (Störungs- und Behinderungsverbot for members of the bodies named there, in the exercise of their activity). Out of scope: **§ 78 Satz 2** (Benachteiligungs- und Begünstigungsverbot, including the development of the career) and **§ 78 Satz 3** (the Entgelt exception). Those sentences are not evaluated by this cluster.

## Tatbestand → elements

| Element | Statutory words (§ 78 Satz 1) | Lean field |
|---|---|---|
| E1 `protected_body_member` (trigger) | „Die Mitglieder des Betriebsrats, … der Einigungsstelle, einer tariflichen Schlichtungsstelle (§ 76 Abs. 8) und einer betrieblichen Beschwerdestelle (§ 86) sowie Auskunftspersonen (§ 80 Absatz 2 Satz 4)" | `protectedBodyMember` |
| E2 `in_exercise_of_activity` | „in der Ausübung ihrer Tätigkeit" | `inExerciseOfActivity` |
| E3 `disturbed_or_hindered` | „nicht gestört oder behindert werden" (both alternatives „gestört" and „behindert" in one condition) | `disturbedOrHindered` |

The slice has no numeric threshold, so the cluster has no integer element.

## Three-Valued Verdict

- **`Holds`:** E1, E2 and E3 all hold (`holds` = all of E1, E2, E3). The conditions of the Satz 1 prohibition are met.
- **`Negated`:** E1 holds, but E2 or E3 fails. Example: a member who is not disturbed in the exercise of the activity.
- **`Silent`:** E1 fails. The person is not a member of a body named in Satz 1, so Satz 1 is not engaged.

The verdict reports whether the listed conditions are met. It does not decide whether a particular act is lawful or unlawful.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: two inputs that differ only in E3 (`factsHolds` versus `factsNotDisturbed`) receive `Holds` and `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_member` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing Seats and Mirror Cases

Two seats: `seats/mitglied.json` (the member as affected person) and `seats/arbeitgeber.json` (the employer as opposing party). Both map the same three core fields. `tests/mirror_cases.json` holds six fixtures: one Holds, one Silent and one Negated case per element (an isolated flip of each element from the Holds vector), and one Negated base case with no disturbance.

## Scope Limits

- Only § 78 Satz 1 is modelled. Satz 2 (Benachteiligung and Begünstigung) and Satz 3 (Entgelt exception, with its betriebliche Anforderungen and ermessensfehlerfreie Festlegung) are not modelled.
- Whether a particular act constitutes a Störung or Behinderung is taken as a Boolean input and is not decided by this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted from the pinned BetrVG XML.
