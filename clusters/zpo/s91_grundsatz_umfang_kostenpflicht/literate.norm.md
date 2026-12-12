# ZPO § 91 — Grundsatz und Umfang der Kostenpflicht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 91, 214197, 216263, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Die unterliegende Partei hat die Kosten des Rechtsstreits zu tragen, insbesondere die dem Gegner erwachsenen Kosten zu erstatten, soweit sie zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendig waren. Die Kostenerstattung umfasst auch die Entschädigung des Gegners für die durch notwendige Reisen oder durch die notwendige Wahrnehmung von Terminen entstandene Zeitversäumnis; die für die Entschädigung von Zeugen geltenden Vorschriften sind entsprechend anzuwenden.</P><P>(2) Die gesetzlichen Gebühren und Auslagen des Rechtsanwalts der obsiegenden Partei sind in allen Prozessen zu erstatten, Reisekosten eines Rechtsanwalts, der nicht in dem Bezirk des Prozessgerichts niedergelassen ist und am Ort des Prozessgerichts auch nicht wohnt, jedoch nur insoweit, als die Zuziehung zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendig war. Die Kosten mehrerer Rechtsanwälte sind nur insoweit zu erstatten, als sie die Kosten eines Rechtsanwalts nicht übersteigen oder als in der Person des Rechtsanwalts ein Wechsel eintreten musste. In eigener Sache sind dem Rechtsanwalt die Gebühren und Auslagen zu erstatten, die er als Gebühren und Auslagen eines bevollmächtigten Rechtsanwalts erstattet verlangen könnte.</P><P>(3) Zu den Kosten des Rechtsstreits im Sinne der Absätze 1, 2 gehören auch die Gebühren, die durch ein Güteverfahren vor einer durch die Landesjustizverwaltung eingerichteten oder anerkannten Gütestelle entstanden sind; dies gilt nicht, wenn zwischen der Beendigung des Güteverfahrens und der Klageerhebung mehr als ein Jahr verstrichen ist.</P><P>(4) Zu den Kosten des Rechtsstreits im Sinne von Absatz 1 gehören auch Kosten, die die obsiegende Partei der unterlegenen Partei im Verlaufe des Rechtsstreits gezahlt hat.</P><P>(5) Wurde in einem Rechtsstreit über einen Anspruch nach Absatz 1 Satz 1 entschieden, so ist die Verjährung des Anspruchs gehemmt, bis die Entscheidung rechtskräftig geworden ist oder der Rechtsstreit auf andere Weise beendet wird.</P></Content>
```

## Modelled subsection

This cluster models **§ 91 Abs. 2 Satz 2**: the costs of several lawyers are reimbursable only to the extent they do not exceed the costs of one lawyer, or where a change of lawyer was necessary. Abs. 1 and the other sentences are left out. Holds = the costs of several lawyers are reimbursable in full; Negated = they are reimbursable only up to the costs of one lawyer (the partial amount is not computed).

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("sind nur insoweit zu erstatten") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `mehrere_anwaelte` (trigger) | BOOL | "Die Kosten mehrerer Rechtsanwälte" | Several lawyers were engaged. If false the verdict is `Silent`. |
| `kosten_mehrerer_cents` | EUR_CENTS (0 to 100000000) | "als sie die Kosten eines Rechtsanwalts nicht übersteigen" | Total costs of the lawyers. The excess over the costs of one lawyer must not be positive (`le 0` on the difference). Compared via `sub(...) le 0`, a workaround for comparing two amounts. |
| `kosten_eines_cents` | EUR_CENTS (0 to 100000000) | "die Kosten eines Rechtsanwalts" | Costs one lawyer would have caused. |
| `wechsel_notwendig` | BOOL | "als in der Person des Rechtsanwalts ein Wechsel eintreten musste" | A change of the lawyer was unavoidable. |

## Verdict rule

- **`Silent`:** the trigger `mehrere_anwaelte` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`kosten_mehrerer_cents` - `kosten_eines_cents` ≤ 0 or `wechsel_notwendig`) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 9 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/obsiegende.json` (Prevailing party) and `seats/unterliegende.json` (Losing party) map the same 4 core fields.

## Scope limits

- Only Abs. 2 Satz 2 is modelled; Abs. 1, Satz 1 and Satz 3 are out of scope.
- The verdict does not compute the reimbursable partial amount.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
