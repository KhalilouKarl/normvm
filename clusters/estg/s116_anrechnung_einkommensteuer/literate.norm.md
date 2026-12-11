# EStG § 116 — Anrechnung auf die Einkommensteuer

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 116, 1463506, 1464001, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Eine nach § 115 Absatz 1 festgesetzte Energiepreispauschale ist auf die festgesetzte Einkommensteuer anzurechnen. <SUP class="Rec">2</SUP>Die festgesetzte Energiepreispauschale ist bei der Ermittlung des Unterschiedsbetrages nach § 233a Absatz 3 Satz 1 der Abgabenordnung entsprechend zu berücksichtigen.</P><P>(2) Ergibt sich nach der Anrechnung nach Absatz 1 ein Erstattungsbetrag, so wird dieser dem Anspruchsberechtigten ausgezahlt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 116 Abs. 2** (Auszahlung des Erstattungsbetrages nach der Anrechnung). Its condition is `Ergibt sich nach der Anrechnung nach Absatz 1 ein Erstattungsbetrag`, and its consequence is `so wird dieser dem Anspruchsberechtigten ausgezahlt`. The consequence is not an input element.

Abs. 1 Satz 1 supplies the trigger: an energy price lump sum assessed under § 115 Abs. 1 is set off against the assessed income tax. The set-off itself is not modelled as an element; only the condition that the lump sum exists is.

Out of scope: Abs. 1 Satz 2 (the lump sum in the determination of the `Unterschiedsbetrag` under § 233a Abs. 3 Satz 1 AO, which is referenced but not modelled), and the content of § 115 Abs. 1 and § 233a AO, which appear only as cross-references.

Why the refund condition is a comparison of two amounts: the Anrechnung sets the lump sum against the assessed income tax, so a refund (`Erstattungsbetrag`) arises exactly when the lump sum is larger than the assessed income tax. The slice itself states no amount and no threshold; the two amounts are facts of the individual case, not statutory numbers.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `epp_festgesetzt` (trigger) | BOOL | `Eine nach § 115 Absatz 1 festgesetzte Energiepreispauschale` | `eppFestgesetzt` |
| `epp_cents` | EUR_CENTS | `die festgesetzte Energiepreispauschale` (amount of the lump sum, Abs. 1 Satz 1) | `eppCents` |
| `est_cents` | EUR_CENTS | `auf die festgesetzte Einkommensteuer` (amount of the assessed income tax, Abs. 1 Satz 1) | `estCents` |

## Verdict rule

- **`Holds`:** the trigger holds and `epp_cents` is greater than `est_cents` (`holds` = `all` of `epp_festgesetzt` and `gt(epp_cents, est_cents)`). The consequence (payout of the refund) applies.
- **`Negated`:** the trigger holds but `epp_cents` is not greater than `est_cents`, so no refund arises after the set-off.
- **`Silent`:** the trigger fails. No energy price lump sum under § 115 Abs. 1 was assessed, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS116`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: lump sum 10001 Cent against income tax 10000 Cent gives `Holds`; lump sum 10000 Cent against 10000 Cent gives `Negated`. Only the lump sum differs by one cent, at the threshold `epp_cents` = `est_cents`.
- `holds_requires_all_elements`: `Holds` forces the trigger and the strict excess of the lump sum over the income tax.
- `silent_requires_trigger_absent`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/finanzamt.json` (Finanzamt, which applies the set-off) and `seats/anspruchsberechtigter.json` (Anspruchsberechtigter, who may receive the payout). `tests/mirror_cases.json` holds seven cases: `Holds` (base vector and the one-cent boundary above), `Negated` (boundary at equality and one isolated flip for each amount element), `Silent` (trigger flip from the `Holds` vector, and an all-zero vector).

## Scope and limits

The verdict only states whether the condition of Abs. 2 is met in the input amounts. It does not model how the lump sum or the income tax is assessed, the `Unterschiedsbetrag` under § 233a AO, the amount of the payout, or the person entitled to it.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
