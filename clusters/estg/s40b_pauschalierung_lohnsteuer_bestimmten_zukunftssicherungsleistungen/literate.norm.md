# EStG § 40b — Pauschalierung der Lohnsteuer bei bestimmten Zukunftssicherungsleistungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 40b, 903306, 905555, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) Der Arbeitgeber kann die Lohnsteuer von den Zuwendungen zum Aufbau einer nicht kapitalgedeckten betrieblichen Altersversorgung an eine Pensionskasse mit einem Pauschsteuersatz von 20 Prozent der Zuwendungen erheben.</P><P>(2) <SUP class="Rec">1</SUP>Absatz 1 gilt nicht, soweit die zu besteuernden Zuwendungen des Arbeitgebers für den Arbeitnehmer 1 752 Euro im Kalenderjahr übersteigen oder nicht aus seinem ersten Dienstverhältnis bezogen werden. <SUP class="Rec">2</SUP>Sind mehrere Arbeitnehmer gemeinsam in der Pensionskasse versichert, so gilt als Zuwendung für den einzelnen Arbeitnehmer der Teilbetrag, der sich bei einer Aufteilung der gesamten Zuwendungen durch die Zahl der begünstigten Arbeitnehmer ergibt, wenn dieser Teilbetrag 1 752 Euro nicht übersteigt; hierbei sind Arbeitnehmer, für die Zuwendungen von mehr als 2 148 Euro im Kalenderjahr geleistet werden, nicht einzubeziehen. <SUP class="Rec">3</SUP>Für Zuwendungen, die der Arbeitgeber für den Arbeitnehmer aus Anlass der Beendigung des Dienstverhältnisses erbracht hat, vervielfältigt sich der Betrag von 1 752 Euro mit der Anzahl der Kalenderjahre, in denen das Dienstverhältnis des Arbeitnehmers zu dem Arbeitgeber bestanden hat; in diesem Fall ist Satz 2 nicht anzuwenden. <SUP class="Rec">4</SUP>Der vervielfältigte Betrag vermindert sich um die nach Absatz 1 pauschal besteuerten Zuwendungen, die der Arbeitgeber in dem Kalenderjahr, in dem das Dienstverhältnis beendet wird, und in den sechs vorangegangenen Kalenderjahren erbracht hat.</P><P>(3) Von den Beiträgen für eine Unfallversicherung des Arbeitnehmers kann der Arbeitgeber die Lohnsteuer mit einem Pauschsteuersatz von 20 Prozent der Beiträge erheben, wenn mehrere Arbeitnehmer gemeinsam in einem Unfallversicherungsvertrag versichert sind.</P><P>(4) In den Fällen des § 19 Absatz 1 Satz 1 Nummer 3 Satz 2 hat der Arbeitgeber die Lohnsteuer mit einem Pauschsteuersatz in Höhe von 15 Prozent der Sonderzahlungen zu erheben.</P><P>(5) <SUP class="Rec">1</SUP>§ 40 Absatz 3 und 4 ist anzuwenden. <SUP class="Rec">2</SUP>Die Anwendung des § 40 Absatz 1 Satz 1 Nummer 1 auf Bezüge im Sinne des Absatzes 1, des Absatzes 3 und des Absatzes 4 ist ausgeschlossen.</P></Content>
```

## Tatbestand → elements

Modelled rule: **§ 40b Abs. 1 together with the exclusion in Abs. 2 Satz 1**. Abs. 1 alone states only the trigger (`Der Arbeitgeber kann die Lohnsteuer von den Zuwendungen zum Aufbau einer nicht kapitalgedeckten betrieblichen Altersversorgung an eine Pensionskasse`) and the consequence (`mit einem Pauschsteuersatz von 20 Prozent der Zuwendungen erheben`). The conditions that limit the consequence are in Abs. 2 Satz 1 (`Absatz 1 gilt nicht, soweit ...`). The rate of 20 Prozent is the measure of the consequence and is not an input element.

Out of scope: Abs. 2 Satz 2 (joint insurance, `Teilbetrag` per employee), Abs. 2 Satz 3 (`Beendigung des Dienstverhältnisses`, which multiplies the threshold), Abs. 2 Satz 4 (reduction of the multiplied amount), Abs. 3 (accident insurance), Abs. 4 (`Sonderzahlungen`, 15 Prozent) and Abs. 5 (exclusion of § 40 Abs. 1 Satz 1 Nummer 1). These are not modelled, so the verdict is valid only for the ordinary case of Abs. 2 Satz 1 without the Satz 3 variant or joint insurance under Satz 2.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `pensionskasse_zuwendung` (trigger) | BOOL | `Zuwendungen zum Aufbau einer nicht kapitalgedeckten betrieblichen Altersversorgung an eine Pensionskasse` (Abs. 1) | `pensionskasseZuwendung` |
| `zuwendungen_kalenderjahr_cents` | EUR_CENTS (0 to 100000000) | `die zu besteuernden Zuwendungen des Arbeitgebers für den Arbeitnehmer` and `im Kalenderjahr übersteigen` (Abs. 2 Satz 1; threshold 1 752 Euro = 175200 cents) | `zuwendungenKalenderjahrCents` |
| `erstes_dienstverhaeltnis` | BOOL | `nicht aus seinem ersten Dienstverhältnis bezogen werden` (Abs. 2 Satz 1, negated in the exclusion) | `erstesDienstverhaeltnis` |

The threshold enters as `le(zuwendungen_kalenderjahr_cents, 175200)`. The exclusion phrase `übersteigen` therefore makes the amount a condition for Holds when it is at most the threshold. The phrase `nicht aus seinem ersten Dienstverhältnis bezogen werden` makes the first-employment fact a condition that must hold.

The consequence (`kann die Lohnsteuer von den Zuwendungen ... erheben`) is not an input element. `Holds` means that the flat-rate levy of Abs. 1 is available under the conditions of Abs. 2 Satz 1.

## Verdict rule

- **`Holds`:** the trigger holds, `zuwendungen_kalenderjahr_cents` is at most 175200, and `erstes_dienstverhaeltnis` holds (`holds` = `all` of the trigger, `le` and the first-employment element).
- **`Negated`:** the trigger holds but the amount exceeds 175200 cents or the contribution does not stem from the first employment relationship. Example: `factsNotFirst` and `factsOneCentAbove` in `core.lean`.
- **`Silent`:** the trigger fails. No contribution to a Pensionskasse of the kind in Abs. 1 is made, so § 40b Abs. 1 is not engaged.

## Open points

- Abs. 2 Satz 1 says `Absatz 1 gilt nicht, soweit` (to the extent). The model applies the exclusion as a whole: a Boolean comparison of the full amount against the threshold. A partial application for amounts above the threshold is not modelled.
- The threshold is read as a limit for the amount of the calendar year (`im Kalenderjahr übersteigen`). The Satz 3 variant, which multiplies the amount, is not modelled.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS40b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same contribution at 175200 cents gives `Holds`, at 175201 cents gives `Negated`. Only the amount differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the threshold and the first-employment condition.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/arbeitgeber.json` (Arbeitgeber) and `seats/finanzamt.json` (Finanzamt). `tests/mirror_cases.json` holds seven cases: `Holds` at 100000 cents and at the threshold 175200, `Negated` at 175201 cents (boundary flip of the amount), `Negated` with the first-employment flip, `Negated` with both failures, `Silent` for the trigger flip, and `Silent` with all elements absent.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 with Abs. 2 Satz 1 are met in the input facts. It does not model the calculation of the levy, the amount that results from the 20 Prozent rate, the allocation of contributions among several employees, or the procedural handling by the employer or the tax office.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
