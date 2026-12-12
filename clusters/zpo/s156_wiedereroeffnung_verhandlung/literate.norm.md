# ZPO § 156 — Wiedereröffnung der Verhandlung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 156, 304405, 305338, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Das Gericht kann die Wiedereröffnung einer Verhandlung, die geschlossen war, anordnen.</P><P>(2) Das Gericht hat die Wiedereröffnung insbesondere anzuordnen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">das Gericht einen entscheidungserheblichen und rügbaren Verfahrensfehler (§ 295), insbesondere eine Verletzung der Hinweis- und Aufklärungspflicht (§ 139) oder eine Verletzung des Anspruchs auf rechtliches Gehör, feststellt,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">nachträglich Tatsachen vorgetragen und glaubhaft gemacht werden, die einen Wiederaufnahmegrund (§§ 579, 580) bilden, oder</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">zwischen dem Schluss der mündlichen Verhandlung und dem Schluss der Beratung und Abstimmung (§§ 192 bis 197 des Gerichtsverfassungsgesetzes) ein Richter ausgeschieden ist.</LA></DD> </DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 156 Abs. 2** (Anordnung der Wiedereröffnung, wenn einer von drei Tatbeständen vorliegt). Sentence `Das Gericht hat die Wiedereröffnung insbesondere anzuordnen, wenn` with its three numbered alternatives (Nr. 1 to Nr. 3) carries the conditions of the rule. Abs. 1 (discretionary reopening, `kann`) is out of scope and is not modelled. Its phrase `die geschlossen war` enters only as the trigger `hearing_was_closed`, because the object of Abs. 2 is a reopening of a closed hearing.

Out of scope: the examples in Nr. 1 (`§ 139`, `rechtliches Gehör`) are not separate elements, and the content of `§ 295`, `§§ 579, 580` and `§§ 192 bis 197 des Gerichtsverfassungsgesetzes` appears only as cross-references. The consequence (`anzuordnen`) is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `hearing_was_closed` (trigger) | BOOL | `einer Verhandlung, die geschlossen war` (Abs. 1, object of Abs. 2) | `hearingWasClosed` |
| `procedural_error_found` | BOOL | `das Gericht einen entscheidungserheblichen und rügbaren Verfahrensfehler (§ 295) … feststellt` (Nr. 1) | `proceduralErrorFound` |
| `reopening_facts_substantiated` | BOOL | `nachträglich Tatsachen vorgetragen und glaubhaft gemacht werden, die einen Wiederaufnahmegrund (§§ 579, 580) bilden` (Nr. 2) | `reopeningFactsSubstantiated` |
| `judge_left_before_decision` | BOOL | `zwischen dem Schluss der mündlichen Verhandlung und dem Schluss der Beratung und Abstimmung … ein Richter ausgeschieden ist` (Nr. 3) | `judgeLeftBeforeDecision` |

No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** `hearing_was_closed` holds and at least one of `procedural_error_found`, `reopening_facts_substantiated` or `judge_left_before_decision` holds (`holds` = `all` of the trigger and `any` of the three alternatives).
- **`Negated`:** the trigger holds but none of the three alternatives holds.
- **`Silent`:** the trigger fails. The hearing was not closed, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS156`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same hearing with the Nr. 1 procedural error present, `Holds`, versus the same hearing with it absent, `Negated`. Only `procedural_error_found` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one of the three alternatives.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller.json` (party requesting the reopening) and `seats/gegenpartei.json` (opposing party). Each seat asks about the trigger and each of the three alternatives of Abs. 2.

`tests/mirror_cases.json` holds eight distinct vectors: three `Holds` vectors (one per single alternative), one `Holds` vector with all alternatives, one `Negated` vector (no alternative, which is the isolated flip of each single alternative from a `Holds` vector), one `Silent` vector with all false, and two trigger flips to `Silent`.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, the discretion under Abs. 1, the weighing of the parties' submissions, or the procedural consequences of a reopening order.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
