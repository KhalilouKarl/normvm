# AktG § 122 — Einberufung auf Verlangen einer Minderheit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 122, 272019, 273951, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Hauptversammlung ist einzuberufen, wenn Aktionäre, deren Anteile zusammen den zwanzigsten Teil des Grundkapitals erreichen, die Einberufung schriftlich unter Angabe des Zwecks und der Gründe verlangen; das Verlangen ist an den Vorstand zu richten. Die Satzung kann das Recht, die Einberufung der Hauptversammlung zu verlangen, an eine andere Form und an den Besitz eines geringeren Anteils am Grundkapital knüpfen. Die Antragsteller haben nachzuweisen, dass sie seit mindestens 90 Tagen vor dem Tag des Zugangs des Verlangens Inhaber der Aktien sind und dass sie die Aktien bis zur Entscheidung des Vorstands über den Antrag halten. § 121 Absatz 7 ist entsprechend anzuwenden.</P><P>(2) In gleicher Weise können Aktionäre, deren Anteile zusammen den zwanzigsten Teil des Grundkapitals oder den anteiligen Betrag von 500 000 Euro erreichen, verlangen, daß Gegenstände auf die Tagesordnung gesetzt und bekanntgemacht werden. Jedem neuen Gegenstand muss eine Begründung oder eine Beschlussvorlage beiliegen. Das Verlangen im Sinne des Satzes 1 muss der Gesellschaft mindestens 24 Tage, bei börsennotierten Gesellschaften mindestens 30 Tage vor der Versammlung zugehen; der Tag des Zugangs ist nicht mitzurechnen.</P><P>(3) Wird dem Verlangen nicht entsprochen, so kann das Gericht die Aktionäre, die das Verlangen gestellt haben, ermächtigen, die Hauptversammlung einzuberufen oder den Gegenstand bekanntzumachen. Zugleich kann das Gericht den Vorsitzenden der Versammlung bestimmen. Auf die Ermächtigung muß bei der Einberufung oder Bekanntmachung hingewiesen werden. Gegen die Entscheidung ist die Beschwerde zulässig. Die Antragsteller haben nachzuweisen, dass sie die Aktien bis zur Entscheidung des Gerichts halten.</P><P>(4) Die Gesellschaft trägt die Kosten der Hauptversammlung und im Fall des Absatzes 3 auch die Gerichtskosten, wenn das Gericht dem Antrag stattgegeben hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 122 Abs. 1 Satz 1 and Satz 3** (Einberufung der Hauptversammlung auf Verlangen von Aktionären). Satz 1 carries the conditions of the demand (`Die Hauptversammlung ist einzuberufen, wenn Aktionäre, deren Anteile zusammen den zwanzigsten Teil des Grundkapitals erreichen, die Einberufung schriftlich unter Angabe des Zwecks und der Gründe verlangen; das Verlangen ist an den Vorstand zu richten.`). Satz 3 carries the proof of the holding period (`Die Antragsteller haben nachzuweisen, dass sie seit mindestens 90 Tagen vor dem Tag des Zugangs des Verlangens Inhaber der Aktien sind und dass sie die Aktien bis zur Entscheidung des Vorstands über den Antrag halten.`).

Out of scope: Satz 2 (the Satzung may set another form and a smaller shareholding; this is an alternative rule set by the company, not modelled), Satz 4 (cross-reference to § 121 Abs. 7), Abs. 2 (agenda items, 24/30-day rule and 500 000 Euro alternative), Abs. 3 (court authorisation) and Abs. 4 (costs). The consequence (`ist einzuberufen`) is not an input element. `Holds` means that the conditions of Satz 1 and Satz 3 are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `convocation_demanded` (trigger) | BOOL | `wenn Aktionäre … die Einberufung … verlangen` | `convocationDemanded` |
| `shareholding_reaches_twentieth` | BOOL | `deren Anteile zusammen den zwanzigsten Teil des Grundkapitals erreichen` | `shareholdingReachesTwentieth` |
| `demand_written_with_purpose_reasons` | BOOL | `die Einberufung schriftlich unter Angabe des Zwecks und der Gründe verlangen` | `demandWrittenWithPurposeReasons` |
| `demand_addressed_to_board` | BOOL | `das Verlangen ist an den Vorstand zu richten` | `demandAddressedToBoard` |
| `holding_period_days` | DAYS (0 to 10000) | `seit mindestens 90 Tagen vor dem Tag des Zugangs des Verlangens Inhaber der Aktien sind` (threshold `ge 90`) | `holdingPeriodDays` (`Int`) |
| `held_until_board_decision` | BOOL | `dass sie die Aktien bis zur Entscheidung des Vorstands über den Antrag halten` | `heldUntilBoardDecision` |

The `DAYS` element carries the period in days as stated in the slice (`90 Tagen`). The `min` and `max` of the element are the admissible domain of the input and not a statutory figure.

## Verdict rule

- **`Holds`:** the trigger holds, `shareholding_reaches_twentieth`, `demand_written_with_purpose_reasons`, `demand_addressed_to_board` and `held_until_board_decision` hold, and `holding_period_days` is at least 90 (`holds` = `all` of the five Boolean elements and `ge(holding_period_days, 90)`).
- **`Negated`:** the trigger holds but at least one condition fails, including a holding period below 90 days.
- **`Silent`:** the trigger fails. No demand by shareholders is made, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS122`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same demand with a holding period of 90 days gives `Holds`, with 89 days gives `Negated`. Only `holding_period_days` differs.
- `holds_requires_all_elements`: `Holds` forces every condition, including `90 ≤ holdingPeriodDays`.
- `silent_requires_no_demand`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same six core fields: `seats/antragsteller.json` (the applicant shareholders) and `seats/gesellschaft.json` (the company, represented by the management board). `tests/mirror_cases.json` holds eleven cases: `Holds` (C1, C2), `Negated` (C3 with several failures; C6 with the 89-day boundary; C7 to C10 with one isolated flip each from the Holds vector; C11 with 0 days), and `Silent` (C4 with no demand; C5 with the trigger flipped and all other elements true).

## Scope and limits

The verdict only states whether the conditions of Satz 1 and Satz 3 are met in the input facts. It does not model how the shareholding is established, the content of the Satzung, the agenda rules of Abs. 2, or the court procedure under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
