# FamFG § 43 — Ergänzung des Beschlusses

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 43, 172101, 172511, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Wenn ein Antrag, der nach den Verfahrensakten von einem Beteiligten gestellt wurde, ganz oder teilweise übergangen oder die Kostenentscheidung unterblieben ist, ist auf Antrag der Beschluss nachträglich zu ergänzen.</P><P>(2) Die nachträgliche Entscheidung muss binnen einer zweiwöchigen Frist, die mit der schriftlichen Bekanntgabe des Beschlusses beginnt, beantragt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 43 Abs. 1 Satz 1** (nachträgliche Ergänzung des Beschlusses auf Antrag). The other subsection, **Abs. 2** (zweiwöchige Frist für die nachträgliche Entscheidung), is out of scope and is not modelled here.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `party_application_in_file` (trigger) | BOOL | `Wenn ein Antrag, der nach den Verfahrensakten von einem Beteiligten gestellt wurde` | `partyApplicationInFile` |
| `omission_in_decision` | BOOL | `ganz oder teilweise übergangen oder die Kostenentscheidung unterblieben ist` | `omissionInDecision` |
| `supplement_requested` | BOOL | `ist auf Antrag der Beschluss nachträglich zu ergänzen` (the words `auf Antrag` as the condition) | `supplementRequested` |

The element `omission_in_decision` is one condition with two alternatives joined by `oder`: the application was wholly or partly overlooked, or the cost decision was omitted. Both alternatives are one BOOL, so no single alternative can be flipped on its own in the tests.

No element is an integer: the slice states no amount and no period for Abs. 1. The consequence (`nachträglich zu ergänzen`) is not an input element. `Holds` means that the supplementary decision of Abs. 1 applies to the facts given.

## Verdict rule

- **`Holds`:** the trigger holds, `omission_in_decision` holds and `supplement_requested` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but no omission is present, or the supplementation is not requested on application.
- **`Silent`:** the trigger fails. No application by a party is on the court file, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS43`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same file with the omission present and the request made, `Holds`, versus the same file with no omission, `Negated`. Only `omission_in_decision` differs.
- `holds_requires_all_elements`: `Holds` forces the party application, the omission and the request.
- `silent_requires_no_application`: `Silent` is reached only when no party application is on the file.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). The omission question in each seat covers both alternatives of `omission_in_decision` (overlooked in whole or in part, and omitted cost decision).

`tests/mirror_cases.json` holds eight cases, one for each of the eight distinct input vectors: `Holds`, `Negated` (no omission, no request), three `Silent` vectors without a party application, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the omission flip and the request flip give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model the time limit of Abs. 2, the form of the decision, how the facts are established from the court file, or the procedural consequences of a supplementary decision.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
