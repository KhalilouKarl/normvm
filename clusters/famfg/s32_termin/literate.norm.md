# FamFG § 32 — Termin

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 32, 155130, 155966, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Das Gericht kann die Sache mit den Beteiligten in einem Termin erörtern. Die §§ 219, 227 Abs. 1, 2 und 4 der Zivilprozessordnung gelten entsprechend.</P><P>(2) Zwischen der Ladung und dem Termin soll eine angemessene Frist liegen.</P><P>(3) In geeigneten Fällen und soweit ausreichende Kapazitäten zur Verfügung stehen, soll das Gericht zur Erörterung der Sache auf Antrag eines Beteiligten oder von Amts wegen die Teilnahme per Bild- und Tonübertragung für einen Beteiligten, mehrere oder alle Beteiligte gestatten. § 128a Absatz 1, 5 und 6 der Zivilprozessordnung gilt entsprechend. Die Ablehnung eines Antrags auf Teilnahme per Bild- und Tonübertragung ist kurz zu begründen. Entscheidungen über die Gestattung oder Ablehnung der Erörterung per Bild- und Tonübertragung sind unanfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 32 Abs. 3 Satz 1** (Gestattung der Teilnahme per Bild- und Tonübertragung an der Erörterung). Sentence 1 carries the conditions of the rule: `In geeigneten Fällen und soweit ausreichende Kapazitäten zur Verfügung stehen, soll das Gericht zur Erörterung der Sache auf Antrag eines Beteiligten oder von Amts wegen die Teilnahme per Bild- und Tonübertragung … gestatten.`

Out of scope: Abs. 1 (Erörterung im Termin, reference to §§ 219, 227 ZPO), Abs. 2 (Frist zwischen Ladung und Termin), Abs. 3 Satz 2 (reference to § 128a Abs. 1, 5 und 6 ZPO), Abs. 3 Satz 3 (duty to give brief reasons for a refusal) and Abs. 3 Satz 4 (non-appealability). The consequence of Satz 1 (`soll … gestatten`) is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `video_requested_or_ex_officio` (trigger) | BOOL | `auf Antrag eines Beteiligten oder von Amts wegen` | `videoRequestedOrExOfficio` |
| `suitable_case` | BOOL | `In geeigneten Fällen` | `suitableCase` |
| `sufficient_capacity` | BOOL | `soweit ausreichende Kapazitäten zur Verfügung stehen` | `sufficientCapacity` |

No element is an integer: the slice states no amount, period or count for this subsection. The two alternatives of the trigger (`auf Antrag eines Beteiligten` and `von Amts wegen`) are carried by one Boolean fact, and the seat questions cover both.

## Verdict rule

- **`Holds`:** the trigger holds, `suitable_case` holds and `sufficient_capacity` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two conditions of Satz 1 fails.
- **`Silent`:** the trigger fails. The video participation is not considered on an application or ex officio, so Abs. 3 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS32`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same Erörterung with trigger, suitable case and sufficient capacity, `Holds`, versus the same Erörterung in an unsuitable case, `Negated`. Only `suitable_case` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions of Satz 1.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/party_a.json` (Beteiligter, Antragsteller) and `seats/party_b.json` (anderer Beteiligter, Gegenseite). Both seat questions for the trigger name both alternatives (Antrag eines Beteiligten and von Amts wegen).

`tests/mirror_cases.json` holds eight cases, which is every input vector over the three Boolean elements: `Holds` (all true), `Negated` (multiple failures), three `Silent` cases with the trigger absent, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, `suitable_case` flip and `sufficient_capacity` flip each give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 Satz 1 are met in the input facts. It does not model how suitability or capacity is established, the reasons given for a refusal, or the procedural consequences of a decision under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
