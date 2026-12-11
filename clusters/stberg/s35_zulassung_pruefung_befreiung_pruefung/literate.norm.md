# StBerG § 35 — Zulassung zur Prüfung, Befreiung von der Prüfung, organisatorische Durchführung der Prüfung, Abnahme der Prüfung, Wiederholung der Prüfung und Besetzung des Prü

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 35, 137833, 139075, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Als Steuerberater darf nur bestellt werden, wer die Prüfung als Steuerberater bestanden hat oder von dieser Prüfung befreit worden ist. Die Prüfung muss vor einem Prüfungsausschuss abgelegt werden, der bei der für die Finanzverwaltung zuständigen obersten Landesbehörde zu bilden ist. Diesem gehören drei Beamte des höheren Dienstes oder vergleichbare Angestellte der Finanzverwaltung an, davon einer als Vorsitzender, sowie drei Steuerberater oder zwei Steuerberater und ein Vertreter der Wirtschaft.</P><P>(2) Die Teilnahme an der Prüfung bedarf der Zulassung.</P><P>(3) Das Ergebnis der Prüfung wird dem Bewerber von der für die Finanzverwaltung zuständigen obersten Landesbehörde bekannt gegeben. Das Bestehen der Prüfung ist von der für die Finanzverwaltung zuständigen obersten Landesbehörde, die Befreiung von der Prüfung ist von der zuständigen Steuerberaterkammer schriftlich zu bescheinigen.</P><P>(4) Die Prüfung kann zweimal wiederholt werden.</P><P>(5) Die Zulassung zur Prüfung, die Befreiung von der Prüfung und die organisatorische Durchführung der Prüfung sind Aufgaben der zuständigen Steuerberaterkammer. Die Abnahme der Prüfung ist Aufgabe des Prüfungsausschusses.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 35 Abs. 1 Satz 1** (Voraussetzung der Bestellung als Steuerberater). The sentence `Als Steuerberater darf nur bestellt werden, wer die Prüfung als Steuerberater bestanden hat oder von dieser Prüfung befreit worden ist.` carries the conditions of the rule. Abs. 1 Satz 2 and Satz 3 (composition of the Prüfungsausschuss), Abs. 2 (Zulassung zur Prüfung), Abs. 3 (Bekanntgabe des Ergebnisses), Abs. 4 (Wiederholung der Prüfung) and Abs. 5 (Zuständigkeiten) are out of scope and are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `appointment_sought` (trigger) | BOOL | `Als Steuerberater darf nur bestellt werden` (the appointment is the subject of the rule) | `appointmentSought` |
| `exam_passed` | BOOL | `wer die Prüfung als Steuerberater bestanden hat` | `examPassed` |
| `exempted_from_exam` | BOOL | `oder von dieser Prüfung befreit worden ist` | `exemptedFromExam` |

The two qualification elements are the two statutory alternatives joined by `oder`. Each has its own seat question and its own element, so neither alternative is folded into the other. No element is an integer: the slice states no amount, period or count for this sentence. The consequence `darf nur bestellt werden` is not an input element. `Holds` means that the qualification condition of Abs. 1 Satz 1 is met for the application, not that an appointment is granted.

## Verdict rule

- **`Holds`:** `appointment_sought` holds and at least one of `exam_passed` and `exempted_from_exam` holds (`holds` = `all` of the trigger and `any` of the two qualification elements).
- **`Negated`:** the trigger holds and neither `exam_passed` nor `exempted_from_exam` holds.
- **`Silent`:** the trigger fails. No appointment is sought, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS35`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `exam_passed` flipped from present to absent, with no exemption, `Holds` turns into `Negated`.
- `boundary_exempted_witness`: `exempted_from_exam` flipped from present to absent, with no examination passed, `Holds` turns into `Negated`.
- `holds_requires_qualification`: `Holds` forces the trigger and at least one qualification element.
- `silent_requires_no_appointment`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

Note on the isolated boundary cases: the two qualification elements are alternatives. From a `Holds` vector where both hold, flipping one of them alone still gives `Holds`. The isolated flip for `exam_passed` is therefore taken from `STBERG35-H1-EXAM-PASSED-HOLDS`, and the isolated flip for `exempted_from_exam` from `STBERG35-H2-EXEMPTED-HOLDS`. Both lead to the same vector, `STBERG35-N1-NEITHER-NEGATED`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/bewerber.json` (Bewerber/in) and `seats/steuerberaterkammer.json` (Steuerberaterkammer). Each seat asks about the trigger and about both qualification alternatives. `tests/mirror_cases.json` holds seven cases: three `Holds` (one per alternative, plus both), one `Negated` (neither alternative), and three `Silent` (trigger absent, with each qualification combination).

## Scope and limits

The verdict only states whether the qualification condition of Abs. 1 Satz 1 is met in the input facts. It does not model whether a Prüfung was properly held, the composition of the Prüfungsausschuss, the written certificates under Abs. 3, the Wiederholung under Abs. 4, or any decision on an appointment.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
