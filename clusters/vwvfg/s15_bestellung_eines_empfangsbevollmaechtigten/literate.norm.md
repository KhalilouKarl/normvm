# VwVfG § 15 — Bestellung eines Empfangsbevollmächtigten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 15, 61425, 62063, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>Ein Beteiligter ohne Wohnsitz oder gewöhnlichen Aufenthalt, Sitz oder Geschäftsleitung im Inland hat der Behörde auf Verlangen innerhalb einer angemessenen Frist einen Empfangsbevollmächtigten im Inland zu benennen. Unterlässt er dies, gilt ein an ihn gerichtetes Schriftstück am siebenten Tage nach der Aufgabe zur Post und ein elektronisch übermitteltes Dokument am vierten Tage nach der Absendung als zugegangen. Dies gilt nicht, wenn feststeht, dass das Dokument den Empfänger nicht oder zu einem späteren Zeitpunkt erreicht hat. Auf die Rechtsfolgen der Unterlassung ist der Beteiligte hinzuweisen.</P></Content>
```

## Tatbestand → elements

Modelled rule: the Zugangsfiktion (deemed receipt) of sentence 2, with its condition set taken from sentence 1 (the party without domestic presence, the request, the omission) and the exception in sentence 3. The slice has no Absatz numbering. Out of scope: the duty sentence as an obligation of the party (its wording is the condition of the omission and is not an input), the day counts of sentence 2 (seventh day after posting, fourth day after sending), which fix the consequence and not a condition, the Hinweis duty in the final sentence, and the distinction between paper and electronic delivery, which changes only the consequence timing.

No element is an integer: the slice states no period in days, no amount and no count as a condition. The phrase `innerhalb einer angemessenen Frist` has no numeric bound in the slice and is therefore carried inside a BOOL element.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `foreign_party` | BOOL | `Ein Beteiligter ohne Wohnsitz oder gewöhnlichen Aufenthalt, Sitz oder Geschäftsleitung im Inland` | trigger |
| `named_on_request` | BOOL | `hat der Behörde auf Verlangen` | condition |
| `agent_not_named` | BOOL | `innerhalb einer angemessenen Frist einen Empfangsbevollmächtigten im Inland zu benennen` together with `Unterlässt er dies` | condition |
| `receipt_disproved` | BOOL | `Dies gilt nicht, wenn feststeht, dass das Dokument den Empfänger nicht oder zu einem späteren Zeitpunkt erreicht hat` | exception |

The four alternatives of `foreign_party` (Wohnsitz, gewöhnlicher Aufenthalt, Sitz, Geschäftsleitung) are carried by one element. Each seat question names all four.

Lean fields (`core.lean`, `Section15Facts`): `foreignParty`, `namedOnRequest`, `agentNotNamed`, `receiptDisproved`.

## Verdict rule

- **`Holds`:** `foreign_party`, `named_on_request` and `agent_not_named` hold, and `receipt_disproved` does not hold (`holds` = `all` of the three positive elements and `not` of the exception). The consequence (deemed receipt) is not an input; `Holds` means that the conditions of the fiction are met.
- **`Negated`:** the trigger holds but at least one condition fails, or the exception applies. Example: `Negated` with the exception present (`factsDisproved`, `factsMultiFail`).
- **`Silent`:** the trigger fails. The party has domestic residence, habitual abode, seat or management, so § 15 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS15`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same party, request and omission, `Holds`, versus the same facts with the non-receipt exception present, `Negated`. Only `receipt_disproved` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the request, the omission, and the absence of the exception.
- `silent_requires_no_foreign_party`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/behoerde.json` (Behörde) and `seats/beteiligter.json` (Beteiligter). `tests/mirror_cases.json` holds eight cases: `Holds`; `Negated` with several failures; two `Silent` cases (no foreign party, and the trigger flip with the other facts as in `Holds`); and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other three flips give `Negated`).

## Scope and limits

The verdict states only whether the conditions of the Zugangsfiktion in § 15 are met by the input facts. It does not model how the facts are established, whether the Hinweis of the final sentence was given, the timing of the deemed receipt, or any consequence for time limits.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
