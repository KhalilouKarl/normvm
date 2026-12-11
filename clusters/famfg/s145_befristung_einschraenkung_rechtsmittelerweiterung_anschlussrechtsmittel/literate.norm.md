# FamFG § 145 — Befristung und Einschränkung von Rechtsmittelerweiterung und Anschlussrechtsmittel

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 145, 294448, 295611, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Ist eine nach § 142 einheitlich ergangene Entscheidung teilweise durch Beschwerde oder Rechtsbeschwerde angefochten worden, können Teile der einheitlichen Entscheidung, die eine andere Familiensache betreffen, durch Erweiterung des Rechtsmittels oder im Wege der Anschließung an das Rechtsmittel nur noch bis zum Ablauf eines Monats nach Bekanntgabe der Rechtsmittelbegründung angefochten werden; bei mehreren Bekanntgaben ist die letzte maßgeblich. Ist eine Begründung des Rechtsmittels gesetzlich nicht vorgeschrieben, so tritt an die Stelle der Bekanntgabe der Rechtsmittelbegründung die Bekanntgabe des Schriftsatzes, mit dem das Rechtsmittel eingelegt wurde.</P><P>(2) Erfolgt innerhalb dieser Frist eine solche Erweiterung des Rechtsmittels oder Anschließung an das Rechtsmittel, so verlängert sich die Frist um einen weiteren Monat. Im Fall einer erneuten Erweiterung des Rechtsmittels oder Anschließung an das Rechtsmittel innerhalb der verlängerten Frist gilt Satz 1 entsprechend.</P><P>(3) Durch die Anschließung an die Beschwerde eines Versorgungsträgers kann der Scheidungsausspruch nicht angefochten werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 145 Abs. 1 Satz 1** (Befristung der Erweiterung des Rechtsmittels und der Anschließung an das Rechtsmittel gegen eine nach § 142 einheitlich ergangene Entscheidung). The conditions of Satz 1 are the three elements below. Its consequence (`nur noch bis zum Ablauf eines Monats ... angefochten werden`) is not an input element.

Out of scope: Satz 2 of Abs. 1 (replacement of the notification of the statement of grounds by the notification of the filing when no statement of grounds is required), the rule that the last notification is decisive (`bei mehreren Bekanntgaben ist die letzte maßgeblich`), which is only used as a timing reference and not modelled as an element, Abs. 2 (extension of the period by one further month) and Abs. 3 (no challenge of the divorce pronouncement through joinder to a pension provider's appeal).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `partially_appealed` (trigger) | BOOL | `Ist eine nach § 142 einheitlich ergangene Entscheidung teilweise durch Beschwerde oder Rechtsbeschwerde angefochten worden` | `partiallyAppealed` |
| `other_family_matter` | BOOL | `Teile der einheitlichen Entscheidung, die eine andere Familiensache betreffen` | `otherFamilyMatter` |
| `after_one_month_deadline` | BOOL | `durch Erweiterung des Rechtsmittels oder im Wege der Anschließung an das Rechtsmittel nur noch bis zum Ablauf eines Monats nach Bekanntgabe der Rechtsmittelbegründung` (true when the step is taken after that period) | `afterOneMonthDeadline` |

No element is an integer. The period is one month, a period in months, so it is modelled as the Boolean `after_one_month_deadline` and not as an integer.

## Verdict rule

Holds means that the time limit of Abs. 1 Satz 1 applies to the extension or joinder: the decision was partly challenged, the challenged parts concern another Familiensache, and the extension or joinder comes after the one-month period. This is the norm's stated consequence, expressed as the verdict. It is not an input.

- **`Holds`:** `partially_appealed` holds, and `other_family_matter` and `after_one_month_deadline` both hold (`holds` = `all` of the two positive elements).
- **`Negated`:** `partially_appealed` holds but at least one of the two other elements does not hold. Under Satz 1 the step is then not barred by the time limit. Examples: the same family matter (`factsSameFamily` in the Lean core) or a step within the period (`factsWithinMonth`).
- **`Silent`:** `partially_appealed` fails. No partial challenge exists, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS145`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same partial challenge against another Familiensache, with the step after the period (`Holds`), versus the step within the period (`Negated`). Only `after_one_month_deadline` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the other family matter and the late timing.
- `silent_requires_no_appeal`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/erweiternder_beteiligter.json` (the party extending or joining the appeal) and `seats/gegenseite.json` (the opposing party). `tests/mirror_cases.json` holds six cases: `C1` (`Holds`), `C2`, `C3` and `C6` (`Negated`, each with a failing non-trigger element, `C6` with both failing), `C4` (`Silent`, trigger absent) and `C5` (`Silent`, all elements false). Isolated flips from the `Holds` vector (`C1`): the trigger flip gives `Silent` (`C4`), the other-family flip gives `Negated` (`C2`), and the timing flip gives `Negated` (`C3`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not decide whether a decision is `einheitlich ergangen` under § 142, whether a party is a Versorgungsträger, or how the notifications are established. It does not model the extension of the period under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
