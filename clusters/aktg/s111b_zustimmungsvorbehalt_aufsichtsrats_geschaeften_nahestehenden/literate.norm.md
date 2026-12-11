# AktG § 111b — Zustimmungsvorbehalt des Aufsichtsrats bei Geschäften mit nahestehenden Personen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 111b, 238918, 240888, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Ein Geschäft der börsennotierten Gesellschaft mit nahestehenden Personen, dessen wirtschaftlicher Wert allein oder zusammen mit den innerhalb des laufenden Geschäftsjahres vor Abschluss des Geschäfts mit derselben Person getätigten Geschäften 1,5 Prozent der Summe aus dem Anlage- und Umlaufvermögen der Gesellschaft gemäß § 266 Absatz 2 Buchstabe A und B des Handelsgesetzbuchs nach Maßgabe des zuletzt festgestellten Jahresabschlusses übersteigt, bedarf der vorherigen Zustimmung des Aufsichtsrats oder eines gemäß § 107 Absatz 3 Satz 4 bis 6 bestellten Ausschusses.</P><P>(2) Bei der Beschlussfassung des Aufsichtsrats nach Absatz 1 können diejenigen Mitglieder des Aufsichtsrats ihr Stimmrecht nicht ausüben, die an dem Geschäft als nahestehende Personen beteiligt sind oder bei denen die Besorgnis eines Interessenkonfliktes auf Grund ihrer Beziehungen zu der nahestehenden Person besteht.</P><P>(3) Ist die Gesellschaft Mutterunternehmen (§ 290 Absatz 1 und 2 des Handelsgesetzbuchs) und nicht gemäß § 290 Absatz 5 oder den §§ 291 bis 293 des Handelsgesetzbuchs von der Konzernrechnungslegungspflicht befreit, so tritt an die Stelle der Summe des Anlage- und Umlaufvermögens der Gesellschaft die Summe aus dem Anlage- und Umlaufvermögen des Konzerns gemäß § 298 Absatz 1 in Verbindung mit § 266 Absatz 2 Buchstabe A und B des Handelsgesetzbuchs nach Maßgabe des zuletzt gebilligten Konzernabschlusses oder in den Fällen des § 315e des Handelsgesetzbuchs die Summe aus den entsprechenden Vermögenswerten des Konzernabschlusses nach den internationalen Rechnungslegungsstandards.</P><P>(4) Verweigert der Aufsichtsrat seine Zustimmung, so kann der Vorstand verlangen, dass die Hauptversammlung über die Zustimmung beschließt. Die an dem Geschäft beteiligten nahestehenden Personen dürfen ihr Stimmrecht bei der Beschlussfassung der Hauptversammlung weder für sich noch für einen anderen ausüben.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 111b Abs. 1** (Zustimmungsvorbehalt des Aufsichtsrats für ein Geschäft mit nahestehenden Personen). The out-of-scope subsections are Abs. 2 (Stimmrechtsausschluss), Abs. 3 (Konzern-Bemessungsgrundlage, which replaces the company's asset sum) and Abs. 4 (Hauptversammlung after refusal).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `listed_related_party_transaction` (trigger) | BOOL | `Ein Geschäft der börsennotierten Gesellschaft mit nahestehenden Personen` | `listedRelatedPartyTransaction` |
| `transaction_value_cents` | EUR_CENTS (0 to 10^14) | `dessen wirtschaftlicher Wert allein oder zusammen mit den innerhalb des laufenden Geschäftsjahres vor Abschluss des Geschäfts mit derselben Person getätigten Geschäften` | `transactionValueCents` |
| `asset_sum_cents` | EUR_CENTS (0 to 10^14) | `der Summe aus dem Anlage- und Umlaufvermögen der Gesellschaft gemäß § 266 Absatz 2 Buchstabe A und B des Handelsgesetzbuchs nach Maßgabe des zuletzt festgestellten Jahresabschlusses` | `assetSumCents` |

The threshold `1,5 Prozent` and the strict `übersteigt` are encoded in the integer expression `value * 1000 > asset sum * 15`, which states the same comparison as value > 1,5 Prozent of the asset sum. The integer literals are the percentage rewritten as a ratio; no other number is introduced. The consequence `bedarf der vorherigen Zustimmung` is not an input element; `Holds` means that the consent requirement applies.

## Verdict rule

- **`Holds`:** `listed_related_party_transaction` holds and `transaction_value_cents * 1000 > asset_sum_cents * 15`.
- **`Negated`:** the trigger holds but the value does not exceed 1,5 Prozent of the asset sum (equal values are not exceeded).
- **`Silent`:** the trigger fails. The transaction is not one of the listed company with related persons, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS111b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same transaction with value exactly 1.500.000 EUR (150000000 cents) against an asset sum of 100 Mio. EUR is `Negated`; one cent more is `Holds`. Only the value differs.
- `holds_requires_trigger`: `Holds` forces the trigger.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/aktionaer.json` (Aktionär) and `seats/vorstand.json` (Vorstand). `tests/mirror_cases.json` holds six cases: `Holds` above the threshold, `Negated` below it, `Silent` when the trigger is false, a threshold boundary pair (`Negated` at 150000000 cents, `Holds` at 150000001 cents), and `Negated` by enlarging the asset sum.

## Scope and limits

The verdict states only whether the conditions of Abs. 1 are met for the facts in the input. The cumulative aggregation of earlier transactions with the same person and the determination of the asset sum from the last adopted annual statements are taken as given input values; the verdict does not model how they are computed. The Konzern-Bemessungsgrundlage of Abs. 3 and the consent procedure of Abs. 2 and Abs. 4 are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
