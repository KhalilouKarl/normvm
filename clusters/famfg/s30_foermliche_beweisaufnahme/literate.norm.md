# FamFG § 30 — Förmliche Beweisaufnahme

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 30, 153091, 154397, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Das Gericht entscheidet nach pflichtgemäßem Ermessen, ob es die entscheidungserheblichen Tatsachen durch eine förmliche Beweisaufnahme entsprechend der Zivilprozessordnung feststellt.</P><P>(2) Eine förmliche Beweisaufnahme hat stattzufinden, wenn es in diesem Gesetz vorgesehen ist.</P><P>(3) Eine förmliche Beweisaufnahme über die Richtigkeit einer Tatsachenbehauptung soll stattfinden, wenn das Gericht seine Entscheidung maßgeblich auf die Feststellung dieser Tatsache stützen will und die Richtigkeit von einem Beteiligten ausdrücklich bestritten wird.</P><P>(4) Den Beteiligten ist Gelegenheit zu geben, zum Ergebnis einer förmlichen Beweisaufnahme Stellung zu nehmen, soweit dies zur Aufklärung des Sachverhalts oder zur Gewährung rechtlichen Gehörs erforderlich ist.</P><P>(5) In geeigneten Fällen und soweit ausreichende Kapazitäten zur Verfügung stehen, kann das Gericht auf Antrag oder von Amts wegen die Vernehmung eines Zeugen oder Sachverständigen per Bild- und Tonübertragung gestatten. Das Antragsrecht steht den Beteiligten, Zeugen und Sachverständigen zu. § 128a Absatz 1, 5 und 6 der Zivilprozessordnung gilt entsprechend. Entscheidungen über die Gestattung oder Ablehnung der Vernehmung per Bild- und Tonübertragung sind unanfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 30 Abs. 5 Satz 1** (Vernehmung eines Zeugen oder Sachverständigen per Bild- und Tonübertragung). Sentence 1 carries the conditions of the rule (`In geeigneten Fällen und soweit ausreichende Kapazitäten zur Verfügung stehen, kann das Gericht auf Antrag oder von Amts wegen die Vernehmung eines Zeugen oder Sachverständigen per Bild- und Tonübertragung gestatten.`).

Out of scope: Abs. 1 (discretion on formal taking of evidence), Abs. 2 (cases in which formal taking of evidence takes place), Abs. 3 (formal taking of evidence on disputed facts; it carries only two genuine conditions, so it was not modelled as a separate rule), Abs. 4 (opportunity to comment), the second and third sentences of Abs. 5 (right to apply; cross-reference to § 128a ZPO; unappealability), and the application-or-ex-officio alternative of Satz 1, which describes how the court may act and is not a restricting condition.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `witness_or_expert_hearing` (trigger) | BOOL | `die Vernehmung eines Zeugen oder Sachverständigen` | `witnessOrExpertHearing` |
| `suitable_case` | BOOL | `In geeigneten Fällen` | `suitableCase` |
| `sufficient_capacity` | BOOL | `soweit ausreichende Kapazitäten zur Verfügung stehen` | `sufficientCapacity` |

No element is an integer: the slice states no amount, period or count for this sentence. The consequence (`gestatten`) is not an input element. `Holds` means that the conditions of Satz 1 are met for the hearing.

## Verdict rule

- **`Holds`:** the trigger holds, `suitable_case` holds and `sufficient_capacity` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but `suitable_case` or `sufficient_capacity` fails. Example: `Negated` with the case not suitable (`FAMFG30-C5`).
- **`Silent`:** the trigger fails. The hearing does not concern a witness or an expert, so Abs. 5 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS30`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same hearing of a witness or expert in a suitable case, `Holds` with sufficient capacity versus `Negated` without capacity. Only `sufficient_capacity` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions of Satz 1.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). Both seats cover the two statutory alternatives of the trigger, Zeuge and Sachverständiger. `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (multiple failures), `Silent` (no witness or expert, all false), `Silent` (trigger flip from the `Holds` vector), and one isolated flip for each of the two conditions from the `Holds` vector (both give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 5 Satz 1 are met in the input facts. It does not decide whether a hearing is to be permitted, it does not model the right to apply, the cross-reference to § 128a ZPO, or the unappealability of the decision, and it does not model how capacity or suitability is established.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
