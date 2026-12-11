# BGB § 32 — Mitgliederversammlung; Beschlussfassung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 32, 62698, 63992, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Die Angelegenheiten des Vereins werden, soweit sie nicht von dem Vorstand oder einem anderen Vereinsorgan zu besorgen sind, durch Beschlussfassung in einer Versammlung der Mitglieder geordnet. Zur Gültigkeit des Beschlusses ist erforderlich, dass der Gegenstand bei der Berufung bezeichnet wird. Bei der Beschlussfassung entscheidet die Mehrheit der abgegebenen Stimmen.</P><P>(2) Bei der Berufung der Versammlung kann vorgesehen werden, dass Mitglieder auch ohne Anwesenheit am Versammlungsort im Wege der elektronischen Kommunikation an der Versammlung teilnehmen und andere Mitgliederrechte ausüben können (hybride Versammlung). Die Mitglieder können beschließen, dass künftige Versammlungen auch als virtuelle Versammlungen einberufen werden können, an der Mitglieder ohne Anwesenheit am Versammlungsort im Wege der elektronischen Kommunikation teilnehmen und ihre anderen Mitgliederrechte ausüben müssen. Wird eine hybride oder virtuelle Versammlung einberufen, so muss bei der Berufung auch angegeben werden, wie die Mitglieder ihre Rechte im Wege der elektronischen Kommunikation ausüben können.</P><P>(3) Auch ohne Versammlung der Mitglieder ist ein Beschluss gültig, wenn alle Mitglieder ihre Zustimmung zu dem Beschluss in Textform erklären.</P></Content>
```

## Modelled subsection

This cluster models **§ 32 Abs. 3** only: a resolution adopted without a members' meeting is valid if all members declare consent in text form. The meeting-based rules of Abs. 1 and 2 are left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("ist ein Beschluss gültig") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `ohne_versammlung` (trigger) | BOOL | "Auch ohne Versammlung der Mitglieder" | The resolution is taken without a members' meeting. If false the verdict is `Silent`. |
| `alle_zugestimmt` | BOOL | "alle Mitglieder ihre Zustimmung zu dem Beschluss" | Every member consents; a partial consent is false. |
| `textform` | BOOL | "in Textform erklären" | The consents are declared in text form. |

## Verdict rule

- **`Silent`:** the trigger `ohne_versammlung` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`alle_zugestimmt` and `textform`) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `holds_requires_each_condition`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/verein.json` (Association) and `seats/mitglieder.json` (Members) map the same 3 core fields.

## Scope limits

- Only Abs. 3 is modelled; Abs. 1 and 2 are out of scope.
- The verdict does not decide whether the resolution is otherwise lawful.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
