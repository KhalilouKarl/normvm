# EStG § 43b — Bemessung der Kapitalertragsteuer bei bestimmten Gesellschaften

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 43b, 972709, 976082, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Auf Antrag wird die Kapitalertragsteuer für Kapitalerträge im Sinne des § 20 Absatz 1 Nummer 1, die einer Muttergesellschaft, die weder ihren Sitz noch ihre Geschäftsleitung im Inland hat, oder einer in einem anderen Mitgliedstaat der Europäischen Union gelegenen Betriebsstätte dieser Muttergesellschaft, aus Ausschüttungen einer Tochtergesellschaft zufließen, nicht erhoben; § 50d Absatz 3 gilt entsprechend. <SUP class="Rec">2</SUP>Satz 1 gilt auch für Ausschüttungen einer Tochtergesellschaft, die einer in einem anderen Mitgliedstaat der Europäischen Union gelegenen Betriebsstätte einer unbeschränkt steuerpflichtigen Muttergesellschaft zufließen. <SUP class="Rec">3</SUP>Ein Zufluss an die Betriebsstätte liegt nur vor, wenn die Beteiligung an der Tochtergesellschaft tatsächlich zu dem Betriebsvermögen der Betriebsstätte gehört. <SUP class="Rec">4</SUP>Die Sätze 1 bis 3 gelten nicht für Kapitalerträge im Sinne des § 20 Absatz 1 Nummer 1, die anlässlich der Liquidation oder Umwandlung einer Tochtergesellschaft zufließen.</P><P>(2) <SUP class="Rec">1</SUP>Muttergesellschaft im Sinne des Absatzes 1 ist jede Gesellschaft, die <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die in der Anlage 2 zu diesem Gesetz bezeichneten Voraussetzungen erfüllt und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">nach Artikel 3 Absatz 1 Buchstabe a der Richtlinie 2011/96/EU des Rates vom 30. November 2011 über das gemeinsame Steuersystem der Mutter- und Tochtergesellschaften verschiedener Mitgliedstaaten (ABl. L 345 vom 29.12.2011, S. 8), die zuletzt durch die Richtlinie 2014/86/EU (ABl. L 219 vom 25.7.2014, S. 40) geändert worden ist, zum Zeitpunkt der Entstehung der Kapitalertragsteuer gemäß § 44 Absatz 1 Satz 2 nachweislich mindestens zu 10 Prozent unmittelbar am Kapital der Tochtergesellschaft beteiligt ist (Mindestbeteiligung).</LA></DD></DL> <SUP class="Rec">2</SUP>Ist die Mindestbeteiligung zu diesem Zeitpunkt nicht erfüllt, ist der Zeitpunkt des Gewinnverteilungsbeschlusses maßgeblich. <SUP class="Rec">3</SUP>Tochtergesellschaft im Sinne des Absatzes 1 sowie des Satzes 1 ist jede unbeschränkt steuerpflichtige Gesellschaft, die die in der Anlage 2 zu diesem Gesetz und in Artikel 3 Absatz 1 Buchstabe b der Richtlinie 2011/96/EU bezeichneten Voraussetzungen erfüllt. <SUP class="Rec">4</SUP>Weitere Voraussetzung ist, dass die Beteiligung nachweislich ununterbrochen zwölf Monate besteht. <SUP class="Rec">5</SUP>Wird dieser Beteiligungszeitraum nach dem Zeitpunkt der Entstehung der Kapitalertragsteuer gemäß § 44 Absatz 1 Satz 2 vollendet, ist die einbehaltene und abgeführte Kapitalertragsteuer nach § 50c Absatz 3 zu erstatten; das Freistellungsverfahren nach § 50c Absatz 2 ist ausgeschlossen.</P><P>(2a) Betriebsstätte im Sinne der Absätze 1 und 2 ist eine feste Geschäftseinrichtung in einem anderen Mitgliedstaat der Europäischen Union, durch die die Tätigkeit der Muttergesellschaft ganz oder teilweise ausgeübt wird, wenn das Besteuerungsrecht für die Gewinne dieser Geschäftseinrichtung nach dem jeweils geltenden Abkommen zur Vermeidung der Doppelbesteuerung dem Staat, in dem sie gelegen ist, zugewiesen wird und diese Gewinne in diesem Staat der Besteuerung unterliegen.</P><P>(3) (weggefallen)</P></Content>
```

## Tatbestand → elements
Modelled subsection: **§ 43b Abs. 1** (Freistellung der Kapitalertragsteuer auf Antrag bei Ausschüttungen einer Tochtergesellschaft an eine Muttergesellschaft ohne Inlandssitz oder deren EU-Betriebsstätte). Sentence 1 carries the conditions and the consequence (`wird … nicht erhoben`, which is not an input). Sentence 4 is modelled as the exception for distributions on the occasion of a liquidation or transformation.
Out of scope: Abs. 1 Satz 2 (distributions to an EU permanent establishment of a domestic parent), Abs. 1 Satz 3 (attribution of the participation to the permanent establishment's business assets), Abs. 2 (definitions of Muttergesellschaft, Tochtergesellschaft, Mindestbeteiligung and the holding period), Abs. 2a (definition of Betriebsstätte) and Abs. 3 (repealed). The cross-reference `§ 50d Absatz 3 gilt entsprechend` is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `kapitalertrag_aus_tochter` (trigger) | BOOL | `Kapitalerträge im Sinne des § 20 Absatz 1 Nummer 1` … `aus Ausschüttungen einer Tochtergesellschaft zufließen` | `kapitalertragAusTochter` |
| `auf_antrag` | BOOL | `Auf Antrag` | `aufAntrag` |
| `recipient_foreign_parent_or_eu_pe` | BOOL | `einer Muttergesellschaft, die weder ihren Sitz noch ihre Geschäftsleitung im Inland hat, oder einer in einem anderen Mitgliedstaat der Europäischen Union gelegenen Betriebsstätte dieser Muttergesellschaft` | `recipientForeignParentOrEuPe` |
| `liquidation_oder_umwandlung` | BOOL | `anlässlich der Liquidation oder Umwandlung einer Tochtergesellschaft zufließen` (Satz 4, exception) | `liquidationOderUmwandlung` |

No element is an integer: the slice states no amount, rate, period or count for this subsection. The first alternative of the recipient element (parent without domestic seat or management) and the second (EU permanent establishment of that parent) are combined in one Boolean element.

## Verdict rule
- **`Holds`:** the trigger holds, `auf_antrag` and `recipient_foreign_parent_or_eu_pe` hold, and `liquidation_oder_umwandlung` does not hold (`holds` = `all` of the two positive elements and `not` of the exception).
- **`Negated`:** the trigger holds but relief is not requested, the recipient does not qualify, or the liquidation or transformation exception applies.
- **`Silent`:** the trigger fails. No distribution from a subsidiary is involved, so § 43b Abs. 1 is not engaged.

## Verified witnesses
`core.lean` (namespace `NormVM.Clusters.EstgS43b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same distribution with all conditions met, `Holds`, versus the same distribution with the Satz 4 exception present, `Negated`. Only `liquidation_oder_umwandlung` differs.
- `holds_requires_all_elements`: `Holds` forces each positive element and the absence of the exception.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases
Two seats project onto the same four core fields: `seats/muttergesellschaft.json` (Muttergesellschaft, applicant) and `seats/finanzamt.json` (Finanzamt, authority). The recipient question in both seats asks about both statutory alternatives. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no subsidiary distribution), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the others give `Negated`).

## Scope and limits
The verdict only states whether the conditions of Abs. 1 Satz 1 and Satz 4 are met in the input facts. It does not model the ownership thresholds, holding periods or the definitions of Abs. 2 and 2a, the procedure for the refund under § 50c, or any tax amount.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
