# ZPO § 381 — Genügende Entschuldigung des Ausbleibens

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 381, 534053, 534852, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Die Auferlegung der Kosten und die Festsetzung eines Ordnungsmittels unterbleiben, wenn das Ausbleiben des Zeugen rechtzeitig genügend entschuldigt wird. Erfolgt die Entschuldigung nach Satz 1 nicht rechtzeitig, so unterbleiben die Auferlegung der Kosten und die Festsetzung eines Ordnungsmittels nur dann, wenn glaubhaft gemacht wird, dass den Zeugen an der Verspätung der Entschuldigung kein Verschulden trifft. Erfolgt die genügende Entschuldigung oder die Glaubhaftmachung nachträglich, so werden die getroffenen Anordnungen unter den Voraussetzungen des Satzes 2 aufgehoben.</P><P>(2) Die Anzeigen und Gesuche des Zeugen können schriftlich oder zum Protokoll der Geschäftsstelle oder mündlich in dem zur Vernehmung bestimmten neuen Termin angebracht werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 381 Abs. 1 Satz 1 and Satz 2** (Absehen von Kostenauferlegung und Ordnungsmittel bei genügender Entschuldigung des Zeugen). Sentence 1 carries the timely-excuse route (`wenn das Ausbleiben des Zeugen rechtzeitig genügend entschuldigt wird`). Sentence 2 carries the late-excuse route (`Erfolgt die Entschuldigung nach Satz 1 nicht rechtzeitig … nur dann, wenn glaubhaft gemacht wird, dass den Zeugen an der Verspätung der Entschuldigung kein Verschulden trifft`).

Out of scope: the subsequent-excuse sentence (`Erfolgt die genügende Entschuldigung oder die Glaubhaftmachung nachträglich, so werden die getroffenen Anordnungen … aufgehoben`), which states a consequence (Aufhebung) and is not modelled; and Abs. 2 (form and place of the Anzeigen und Gesuche des Zeugen).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `witness_absent` (trigger) | BOOL | `das Ausbleiben des Zeugen` (Satz 1) | `witnessAbsent` |
| `excuse_timely_sufficient` | BOOL | `rechtzeitig genügend entschuldigt wird` (Satz 1) | `excuseTimelySufficient` |
| `late_excuse_no_fault_shown` | BOOL | `glaubhaft gemacht wird, dass den Zeugen an der Verspätung der Entschuldigung kein Verschulden trifft` (Satz 2) | `lateExcuseNoFaultShown` |

The presupposition of Satz 2, that the excuse was not given in time, is written into `holds` as `not excuse_timely_sufficient` and is not a separate element. No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`Auferlegung der Kosten` and `Festsetzung eines Ordnungsmittels` unterbleiben) is not an input element. `Holds` means that the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds and either `excuse_timely_sufficient` holds, or `excuse_timely_sufficient` does not hold and `late_excuse_no_fault_shown` holds. In `holds`: `all [witness_absent, any [excuse_timely_sufficient, all [not excuse_timely_sufficient, late_excuse_no_fault_shown]]]`.
- **`Negated`:** the trigger holds but neither route is made out.
- **`Silent`:** the trigger fails. No absence of the witness, so § 381 Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS381`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the timely-excuse case (`Holds`) versus the same case with the timely excuse removed (`Negated`). Only `excuse_timely_sufficient` differs.
- `holds_requires_absence`: `Holds` forces the trigger.
- `holds_requires_excuse`: `Holds` forces a timely sufficient excuse or the Satz 2 no-fault showing.
- `silent_requires_no_absence`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (the party that named the witness) and `seats/zeuge.json` (the witness). Each seat covers both statutory routes through its own question on the timely excuse and on the Satz 2 no-fault showing.

`tests/mirror_cases.json` holds eight cases, one per truth vector of the three elements, so every vector is covered exactly once. The isolated flips from the Holds vectors are: trigger flip from `ZPO381-C1` gives `ZPO381-C5` (Silent); timely-excuse flip from `ZPO381-C1` and no-fault flip from `ZPO381-C2` both give `ZPO381-C3` (Negated). Cases `ZPO381-C6`, `ZPO381-C7` and `ZPO381-C8` cover the remaining vectors, in which the Satz 2 showing is present alongside a timely excuse or an absent trigger.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 and Satz 2 are met in the input facts. It does not model how the timeliness of an excuse or the credibility of a showing is established, the content of the Anzeigen und Gesuche under Abs. 2, or the Aufhebung of earlier orders under the subsequent-excuse sentence.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
