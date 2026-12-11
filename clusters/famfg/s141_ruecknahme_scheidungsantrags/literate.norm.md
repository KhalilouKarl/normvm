# FamFG § 141 — Rücknahme des Scheidungsantrags

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 141, 291542, 292098, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>Wird ein Scheidungsantrag zurückgenommen, erstrecken sich die Wirkungen der Rücknahme auch auf die Folgesachen. Dies gilt nicht für Folgesachen, die die Übertragung der elterlichen Sorge oder eines Teils der elterlichen Sorge wegen Gefährdung des Kindeswohls auf einen Elternteil, einen Vormund oder Pfleger betreffen, sowie für Folgesachen, hinsichtlich derer ein Beteiligter vor Wirksamwerden der Rücknahme ausdrücklich erklärt hat, sie fortführen zu wollen. Diese werden als selbständige Familiensachen fortgeführt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 141** has no Absätze. The modelled rule is the extension of the withdrawal of a Scheidungsantrag to the Folgesachen (sentence 1), with the two exception clauses (`Dies gilt nicht für …` and `sowie für …`, both in sentence 2 of the slice). The final sentence (`Diese werden als selbständige Familiensachen fortgeführt.`) states the consequence for the excepted Folgesachen and is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `scheidungsantrag_zurueckgenommen` (trigger) | BOOL | `Wird ein Scheidungsantrag zurückgenommen` | `scheidungsantragZurueckgenommen` |
| `folgesache_kindeswohl_sorgerecht` | BOOL | `Folgesachen, die die Übertragung der elterlichen Sorge oder eines Teils der elterlichen Sorge wegen Gefährdung des Kindeswohls auf einen Elternteil, einen Vormund oder Pfleger betreffen` (exception) | `folgesacheKindeswohlSorgerecht` |
| `folgesache_fortfuehrung_erklaert` | BOOL | `Folgesachen, hinsichtlich derer ein Beteiligter vor Wirksamwerden der Rücknahme ausdrücklich erklärt hat, sie fortführen zu wollen` (exception) | `folgesacheFortfuehrungErklaert` |

No element is an integer: the slice states no amount, day count, period or rate. The consequence (`erstrecken sich die Wirkungen der Rücknahme auch auf die Folgesachen`) is not an input element. `Holds` means that the withdrawal's effects extend to the Folgesache in the input facts.

## Verdict rule

- **`Holds`:** the trigger holds, and neither exception holds (`holds` = `all` of the trigger and `not` of each exception).
- **`Negated`:** the trigger holds and at least one exception applies. Examples: both exceptions present (`factsMultiFail`); only the second exception present (`factsExcludedB`).
- **`Silent`:** the trigger fails. No Scheidungsantrag is withdrawn, so § 141 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS141`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same withdrawal with no exception, `Holds`, versus the same withdrawal with `folgesache_fortfuehrung_erklaert` present, `Negated`. Only that element differs.
- `trigger_boundary_witness`: the same Folgesache with no exception facts and no withdrawal, `Silent`, versus the `Holds` facts with the trigger flipped. Only the trigger differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and the absence of both exceptions.
- `silent_requires_no_withdrawal`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). Each seat question for `folgesache_kindeswohl_sorgerecht` names all three alternatives of the slice (Elternteil, Vormund, Pfleger) and both forms of the subject (`elterliche Sorge` and `eines Teils`). `tests/mirror_cases.json` holds eight cases, each a distinct input vector: `Holds`, `Negated` (both exceptions), three `Silent` cases with no withdrawal, and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, each exception flip gives `Negated`). All eight input vectors are distinct.

## Scope and limits

The verdict only states whether the conditions of sentence 1 and sentence 2 are met in the input facts. Each input describes one Folgesache. The slice does not define the term Folgesache, nor the moment at which the withdrawal takes effect (`Wirksamwerden`), nor the meaning of `ausdrücklich`; these appear in the statute only as words and are taken over as they stand. The procedural handling of the excepted Folgesachen (`selbständige Familiensachen`) is not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
