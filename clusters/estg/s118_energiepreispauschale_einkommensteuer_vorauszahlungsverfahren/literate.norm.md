# EStG § 118 — Energiepreispauschale im Einkommensteuer-Vorauszahlungsverfahren

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 118, 1467061, 1468495, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Ist eine Einkommensteuer-Vorauszahlung auch für Einkünfte aus § 13, § 15 oder § 18 für den 10. September 2022 festgesetzt worden, dann ist diese Festsetzung um die Energiepreispauschale zu mindern. <SUP class="Rec">2</SUP>Betragen die für den 10. September 2022 festgesetzten Vorauszahlungen weniger als 300 Euro, so mindert die Energiepreispauschale die Vorauszahlung auf 0 Euro.</P><P>(2) <SUP class="Rec">1</SUP>Die Minderung der Einkommensteuer-Vorauszahlung für den 10. September 2022 nach Absatz 1 hat durch Allgemeinverfügung nach § 118 Satz 2 der Abgabenordnung oder durch geänderten Vorauszahlungsbescheid zu erfolgen. <SUP class="Rec">2</SUP>Sachlich zuständig für den Erlass der Allgemeinverfügung ist jeweils die oberste Landesfinanzbehörde. <SUP class="Rec">3</SUP>Die Allgemeinverfügung ist im Bundessteuerblatt und auf den Internetseiten des Bundesministeriums der Finanzen zu veröffentlichen. <SUP class="Rec">4</SUP>Sie gilt am Tag nach der Herausgabe des Bundessteuerblattes, in dem sie veröffentlicht wird, als bekannt gegeben. <SUP class="Rec">5</SUP>Abweichend von § 47 Absatz 1 der Finanzgerichtsordnung endet die Klagefrist mit Ablauf von drei Monaten nach dem Tag der Bekanntgabe der Allgemeinverfügung. <SUP class="Rec">6</SUP>Die Klage ist nur gegen die oberste Finanzbehörde zu richten, die die Allgemeinverfügung erlassen hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 118 Abs. 1 Satz 2** (Mindestbetrag: festgesetzte Vorauszahlungen unter 300 Euro). Satz 1 of Abs. 1 supplies the trigger (Vorauszahlung für Einkünfte aus § 13, § 15 oder § 18, festgesetzt für den 10. September 2022). Satz 2 supplies the amount threshold. The consequence of Satz 2 (Minderung auf 0 Euro) is not an input element.

Out of scope: Abs. 2 (procedure for the reduction: Allgemeinverfügung or geänderter Vorauszahlungsbescheid, competence, publication, Klagefrist, Klagegegner). These sentences describe procedure, not a condition on the reduction.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `prepayment_set_for_10_sep_2022` (trigger) | BOOL | `Ist eine Einkommensteuer-Vorauszahlung auch für Einkünfte aus § 13, § 15 oder § 18 für den 10. September 2022 festgesetzt worden` (Abs. 1 Satz 1; the three alternatives § 13 / § 15 / § 18 are in one element) | `prepaymentSet` |
| `prepayments_set_for_10_sep_2022_cents` | EUR_CENTS (0 to 100000000) | `Betragen die für den 10. September 2022 festgesetzten Vorauszahlungen weniger als 300 Euro` (Abs. 1 Satz 2; threshold 300 Euro = 30000 cents) | `prepaymentsCents` |

The threshold 300 Euro is stated in the slice and is the only number used. The amount is an input fact (the sum of the prepayments set), not a computed consequence.

## Verdict rule

- **`Holds`:** the trigger holds and the prepayments set for 10 September 2022 are below 300 Euro (`holds` = `lt(prepayments_set_for_10_sep_2022_cents, 30000)`). The reduction of the prepayment to 0 Euro applies.
- **`Negated`:** the trigger holds but the prepayments are 300 Euro or more. Abs. 1 Satz 1 still engages (reduction by the Energiepreispauschale), but the Satz 2 reduction to 0 Euro does not apply.
- **`Silent`:** the trigger fails. No prepayment for the date under § 13, § 15 or § 18 was set, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS118`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: 29999 cents gives `Holds`, 30000 cents gives `Negated`. Only the amount differs (the integer threshold x-1 versus x).
- `holds_requires_trigger_and_threshold`: `Holds` forces the trigger and an amount below 30000 cents.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same two core fields: `seats/steuerpflichtiger.json` (Taxpayer) and `seats/finanzbehoerde.json` (Tax authority). Both seat questions name all three statutory alternatives (§ 13, § 15, § 18) of the trigger. `tests/mirror_cases.json` holds six cases: `Holds` at 15000 and 29999 cents, `Negated` at the threshold 30000 and at 50000 cents, and `Silent` with no prepayment set at two amounts. The isolated flips from the `Holds` vector (15000 cents) are: trigger false gives `Silent`, amount raised to 30000 gives `Negated`.

## Scope and limits

The verdict states only whether the conditions of Abs. 1 are met on the input facts. It does not establish the facts (whether a prepayment was set, its legal basis or its amount), does not compute the Energiepreispauschale, and does not model the procedure or the time limits in Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
