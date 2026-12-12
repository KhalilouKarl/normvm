# FamFG § 150 — Kosten in Scheidungssachen und Folgesachen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 150, 298517, 300186, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Wird die Scheidung der Ehe ausgesprochen, sind die Kosten der Scheidungssache und der Folgesachen gegeneinander aufzuheben.</P><P>(2) Wird der Scheidungsantrag abgewiesen oder zurückgenommen, trägt der Antragsteller die Kosten der Scheidungssache und der Folgesachen. Werden Scheidungsanträge beider Ehegatten zurückgenommen oder abgewiesen oder ist das Verfahren in der Hauptsache erledigt, sind die Kosten der Scheidungssache und der Folgesachen gegeneinander aufzuheben.</P><P>(3) Sind in einer Folgesache, die nicht nach § 140 Abs. 1 abzutrennen ist, außer den Ehegatten weitere Beteiligte vorhanden, tragen diese ihre außergerichtlichen Kosten selbst.</P><P>(4) Erscheint in den Fällen der Absätze 1 bis 3 die Kostenverteilung insbesondere im Hinblick auf eine Versöhnung der Ehegatten oder auf das Ergebnis einer als Folgesache geführten Unterhaltssache oder Güterrechtssache als unbillig, kann das Gericht die Kosten nach billigem Ermessen anderweitig verteilen. Es kann dabei auch berücksichtigen, ob ein Beteiligter einer richterlichen Anordnung zur Teilnahme an einem Informationsgespräch nach § 135 nicht nachgekommen ist, sofern der Beteiligte dies nicht genügend entschuldigt hat. Haben die Beteiligten eine Vereinbarung über die Kosten getroffen, soll das Gericht sie ganz oder teilweise der Entscheidung zugrunde legen.</P><P>(5) Die Vorschriften der Absätze 1 bis 4 gelten auch hinsichtlich der Folgesachen, über die infolge einer Abtrennung gesondert zu entscheiden ist. Werden Folgesachen als selbständige Familiensachen fortgeführt, sind die hierfür jeweils geltenden Kostenvorschriften anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 150 Abs. 2** (Kostenverteilung bei Abweisung oder Rücknahme des Scheidungsantrags). Sentence 1 (`Wird der Scheidungsantrag abgewiesen oder zurückgenommen, trägt der Antragsteller die Kosten der Scheidungssache und der Folgesachen.`) gives the trigger and the consequence. Sentence 2 (`Werden Scheidungsanträge beider Ehegatten zurückgenommen oder abgewiesen oder ist das Verfahren in der Hauptsache erledigt, sind die Kosten … gegeneinander aufzuheben.`) carries the two cases in which the costs are split instead. Both Satz 2 cases enter as negated conditions of the holds rule.

Out of scope: Abs. 1 (divorce pronounced, costs set off against each other), Abs. 3 (costs of further parties in a Folgesache), Abs. 4 (court discretion to deviate, reconciliation, agreements of the parties), Abs. 5 (separated Folgesachen). The consequence (`trägt der Antragsteller die Kosten`) is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `antrag_abgewiesen_oder_zurueckgenommen` (trigger) | BOOL | `Wird der Scheidungsantrag abgewiesen oder zurückgenommen` (Abs. 2 Satz 1) | `antragAbgewiesenOderZurueckgenommen` |
| `beide_antraege_betroffen` | BOOL | `Werden Scheidungsanträge beider Ehegatten zurückgenommen oder abgewiesen` (Abs. 2 Satz 2, first case) | `beideAntraegeBetroffen` |
| `hauptsache_erledigt` | BOOL | `ist das Verfahren in der Hauptsache erledigt` (Abs. 2 Satz 2, second case) | `hauptsacheErledigt` |

No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** the trigger holds, `beide_antraege_betroffen` does not hold and `hauptsache_erledigt` does not hold (`holds` = `all` of the trigger and `not` of the two Satz 2 cases).
- **`Negated`:** the trigger holds but at least one Satz 2 case is present. The Satz 2 split then applies instead of Satz 1 (kept as `Negated`, since the Holds consequence does not apply).
- **`Silent`:** the trigger fails. The petition is neither dismissed nor withdrawn, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS150`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: one petition dismissed or withdrawn with no Satz 2 case, `Holds`, versus the same petition with `beide_antraege_betroffen` present, `Negated`. Only `beide_antraege_betroffen` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and the absence of both Satz 2 cases.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). `tests/mirror_cases.json` holds eight cases, one per Boolean vector of the three elements: `Holds` (trigger only), `Silent` (trigger absent, with the Satz 2 fields in each combination), and `Negated` (trigger with one or both Satz 2 cases). The isolated flip of each element from the `Holds` vector is included: the trigger flip gives `Silent`, each Satz 2 flip gives `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model the court's decision on costs under Abs. 4, the reconciliation or agreement cases of Abs. 4, the costs of further parties under Abs. 3, the separation of Folgesachen under Abs. 5, or the amount of any costs.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
