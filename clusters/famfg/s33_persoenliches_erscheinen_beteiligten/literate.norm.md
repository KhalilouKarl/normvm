# FamFG § 33 — Persönliches Erscheinen der Beteiligten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 33, 156236, 157893, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Das Gericht kann das persönliche Erscheinen eines Beteiligten zu einem Termin anordnen und ihn anhören, wenn dies zur Aufklärung des Sachverhalts sachdienlich erscheint. Sind in einem Verfahren mehrere Beteiligte persönlich anzuhören, hat die Anhörung eines Beteiligten in Abwesenheit der anderen Beteiligten stattzufinden, falls dies zum Schutz des anzuhörenden Beteiligten oder aus anderen Gründen erforderlich ist. Als persönliches Erscheinen gilt auch die Teilnahme an einem Termin per Bild- und Tonübertragung nach § 32 Absatz 3.</P><P>(2) Der verfahrensfähige Beteiligte ist selbst zu laden, auch wenn er einen Bevollmächtigten hat; dieser ist von der Ladung zu benachrichtigen. Das Gericht soll die Zustellung der Ladung anordnen, wenn das Erscheinen eines Beteiligten ungewiss ist.</P><P>(3) Bleibt der ordnungsgemäß geladene Beteiligte unentschuldigt im Termin aus, kann gegen ihn durch Beschluss ein Ordnungsgeld verhängt werden. Die Festsetzung des Ordnungsgeldes kann wiederholt werden. Im Fall des wiederholten, unentschuldigten Ausbleibens kann die Vorführung des Beteiligten angeordnet werden. Erfolgt eine genügende Entschuldigung nachträglich und macht der Beteiligte glaubhaft, dass ihn an der Verspätung der Entschuldigung kein Verschulden trifft, werden die nach den Sätzen 1 bis 3 getroffenen Anordnungen aufgehoben. Der Beschluss, durch den ein Ordnungsmittel verhängt wird, ist mit der sofortigen Beschwerde in entsprechender Anwendung der §§ 567 bis 572 der Zivilprozessordnung anfechtbar.</P><P>(4) Der Beteiligte ist auf die Folgen seines Ausbleibens in der Ladung hinzuweisen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 33 Abs. 3 Satz 1** (Ordnungsgeld gegen einen Beteiligten, der im Termin unentschuldigt ausbleibt). The rule is `Bleibt der ordnungsgemäß geladene Beteiligte unentschuldigt im Termin aus, kann gegen ihn durch Beschluss ein Ordnungsgeld verhängt werden.` The consequence (`kann ... ein Ordnungsgeld verhängt werden`) is not an input element; `Holds` means that the conditions of Satz 1 are met.

Out of scope: Abs. 1 (Anordnung des persönlichen Erscheinens und Anhörung), Abs. 2 (Ladung), Abs. 3 Sätze 2 bis 5 (wiederholte Festsetzung, Vorführung, nachträgliche Entschuldigung, Anfechtbarkeit) and Abs. 4 (Hinweis auf die Folgen des Ausbleibens).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `absent_from_termin` (trigger) | BOOL | `Bleibt ... im Termin aus` | `absentFromTermin` |
| `duly_summoned` | BOOL | `der ordnungsgemäß geladene Beteiligte` | `dulySummoned` |
| `unexcused` | BOOL | `unentschuldigt` | `unexcused` |

No element is an integer: the slice states no amount, period or count for Satz 1. The amount of the Ordnungsgeld and the repetition in Satz 2 are not modelled.

## Verdict rule

- **`Holds`:** the trigger holds, `duly_summoned` holds and `unexcused` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds, but the party was not duly summoned or the absence is excused. Example: `Negated` with `duly_summoned` false (`factsNotSummoned`).
- **`Silent`:** the trigger fails. The party does not remain absent from the hearing, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS33`):
- `silent_witness` (`factsAppeared`), `negated_witness` (`factsExcused`), `holds_witness` (`factsHolds`), decided by kernel evaluation.
- `boundary_witness`: `factsHolds` (`Holds`) versus `factsNotSummoned` (`Negated`). Only `duly_summoned` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the ordnungsgemäße Ladung and the unentschuldigte Ausbleiben.
- `silent_requires_no_absence`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/gericht.json` (Gericht) and `seats/beteiligter.json` (Beteiligter). `tests/mirror_cases.json` holds eight cases, one for each of the eight distinct input vectors: `Holds` (all true), `Negated` (one element false, or two false), and `Silent` (trigger false). The isolated flips from the `Holds` vector are `FAMFG33-C2` (duly summoned flipped, `Negated`), `FAMFG33-C3` (excuse flipped, `Negated`) and `FAMFG33-C4` (trigger flipped, `Silent`).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 Satz 1 are met in the input facts. It does not model how the facts are established, whether the Ladung was ordnungsgemäß zugestellt, the amount of a Ordnungsgeld, the Vorführung, or the review of the Beschluss under §§ 567 bis 572 ZPO.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
