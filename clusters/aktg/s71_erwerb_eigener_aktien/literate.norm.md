# AktG § 71 — Erwerb eigener Aktien

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 71, 137332, 141309, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Gesellschaft darf eigene Aktien nur erwerben, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn der Erwerb notwendig ist, um einen schweren, unmittelbar bevorstehenden Schaden von der Gesellschaft abzuwenden,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wenn die Aktien Personen, die im Arbeitsverhältnis zu der Gesellschaft oder einem mit ihr verbundenen Unternehmen stehen oder standen, zum Erwerb angeboten werden sollen,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">wenn der Erwerb geschieht, um Aktionäre nach § 305 Abs. 2, § 320b oder nach § 29 Abs. 1, § 125 Satz 1 in Verbindung mit § 29 Abs. 1, § 207 Abs. 1 Satz 1, § 313 Absatz 1, auch in Verbindung mit § 327, oder § 340 Absatz 1 des Umwandlungsgesetzes abzufinden,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">wenn der Erwerb unentgeltlich geschieht oder ein Kreditinstitut oder Wertpapierinstitut mit dem Erwerb eine Einkaufskommission ausführt,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">durch Gesamtrechtsnachfolge,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">auf Grund eines Beschlusses der Hauptversammlung zur Einziehung nach den Vorschriften über die Herabsetzung des Grundkapitals,</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">wenn sie ein Kreditinstitut, ein Finanzdienstleistungsinstitut, ein Wertpapierinstitut oder ein Finanzunternehmen ist, aufgrund eines Beschlusses der Hauptversammlung zum Zwecke des Wertpapierhandels. Der Beschluß muß bestimmen, daß der Handelsbestand der zu diesem Zweck zu erwerbenden Aktien fünf vom Hundert des Grundkapitals am Ende jeden Tages nicht übersteigen darf; er muß den niedrigsten und höchsten Gegenwert festlegen. Die Ermächtigung darf höchstens fünf Jahre gelten; oder</LA></DD><DT>8.</DT><DD Font="normal"><LA Size="normal">aufgrund einer höchstens fünf Jahre geltenden Ermächtigung der Hauptversammlung, die den niedrigsten und höchsten Gegenwert sowie den Anteil am Grundkapital, der zehn vom Hundert nicht übersteigen darf, festlegt. Als Zweck ist der Handel in eigenen Aktien ausgeschlossen. § 53a ist auf Erwerb und Veräußerung anzuwenden. Erwerb und Veräußerung über die Börse genügen dem. Eine andere Veräußerung kann die Hauptversammlung beschließen; § 186 Abs. 3, 4 und § 193 Abs. 2 Nr. 4 sind in diesem Fall entsprechend anzuwenden. Die Hauptversammlung kann den Vorstand ermächtigen, die eigenen Aktien ohne weiteren Hauptversammlungsbeschluß einzuziehen.</LA></DD></DL></P><P>(2) Auf die zu den Zwecken nach Absatz 1 Nr. 1 bis 3, 7 und 8 erworbenen Aktien dürfen zusammen mit anderen Aktien der Gesellschaft, welche die Gesellschaft bereits erworben hat und noch besitzt, nicht mehr als zehn vom Hundert des Grundkapitals entfallen. Dieser Erwerb ist ferner nur zulässig, wenn die Gesellschaft im Zeitpunkt des Erwerbs eine Rücklage in Höhe der Aufwendungen für den Erwerb bilden könnte, ohne das Grundkapital oder eine nach Gesetz oder Satzung zu bildende Rücklage zu mindern, die nicht zur Zahlung an die Aktionäre verwandt werden darf. In den Fällen des Absatzes 1 Nr. 1, 2, 4, 7 und 8 ist der Erwerb nur zulässig, wenn auf die Aktien der Ausgabebetrag voll geleistet ist.</P><P>(3) In den Fällen des Absatzes 1 Nr. 1 und 8 hat der Vorstand die nächste Hauptversammlung über die Gründe und den Zweck des Erwerbs, über die Zahl der erworbenen Aktien und den auf sie entfallenden Betrag des Grundkapitals, über deren Anteil am Grundkapital sowie über den Gegenwert der Aktien zu unterrichten. Im Falle des Absatzes 1 Nr. 2 sind die Aktien innerhalb eines Jahres nach ihrem Erwerb an die Arbeitnehmer auszugeben.</P><P>(4) Ein Verstoß gegen die Absätze 1 oder 2 macht den Erwerb eigener Aktien nicht unwirksam. Ein schuldrechtliches Geschäft über den Erwerb eigener Aktien ist jedoch nichtig, soweit der Erwerb gegen die Absätze 1 oder 2 verstößt.</P></Content>
```

## Tatbestand → elements

Modelled rule: **§ 71 Abs. 1 Nr. 1** (Erwerb zur Abwendung eines schweren, unmittelbar bevorstehenden Schadens), together with the requirements that **Abs. 2 Satz 1, 2 und 3** attach to acquisitions under Abs. 1 Nr. 1 (the share cap, the Rücklage condition and the full payment of the issue amount). The text of Abs. 2 names "Absatz 1 Nr. 1" in each of these sentences, so they are modelled as conditions of the same acquisition.

Out of scope: Abs. 1 Nr. 2 to 8 (other purposes, including Nr. 7 and Nr. 8 which the cap of Abs. 2 Satz 1 also names), Abs. 3 (reporting duty and employee issue), Abs. 4 (effect of a violation on the acquisition and on the contract). The cross-references to §§ 53a, 186, 193, 305, 320b and the Umwandlungsgesetz are not modelled.

The consequence sentence `darf ... nur erwerben` is not an input. The verdict states whether the conditions of the Nr. 1 case are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `company_acquires_own_shares` (trigger) | BOOL | `Die Gesellschaft darf eigene Aktien nur erwerben` | `companyAcquiresOwnShares` |
| `averts_severe_imminent_damage` | BOOL | `wenn der Erwerb notwendig ist, um einen schweren, unmittelbar bevorstehenden Schaden von der Gesellschaft abzuwenden` (Abs. 1 Nr. 1) | `averts` |
| `aggregate_share_bps` | BPS (0 to 10000) | `nicht mehr als zehn vom Hundert des Grundkapitals` (Abs. 2 Satz 1, together with other own shares) | `aggregateShareBps` |
| `reserve_could_be_formed` | BOOL | `wenn die Gesellschaft im Zeitpunkt des Erwerbs eine Rücklage in Höhe der Aufwendungen für den Erwerb bilden könnte, ohne das Grundkapital oder eine nach Gesetz oder Satzung zu bildende Rücklage zu mindern` (Abs. 2 Satz 2) | `reserveCouldBeFormed` |
| `issue_amount_fully_paid` | BOOL | `In den Fällen des Absatzes 1 Nr. 1 ... ist der Erwerb nur zulässig, wenn auf die Aktien der Ausgabebetrag voll geleistet ist` (Abs. 2 Satz 3) | `issueAmountFullyPaid` |

The share cap is stated as ten per cent; it is entered as 1000 basis points (BPS) so that the threshold is an integer. No other numeric threshold is taken from the slice. The period of one year in Abs. 3 and the five-year limits in Nr. 7 and 8 are outside the modelled rule.

## Verdict rule

- **`Holds`:** the trigger holds, `averts_severe_imminent_damage`, `reserve_could_be_formed` and `issue_amount_fully_paid` hold, and `aggregate_share_bps` is at most 1000 (`holds` = `all` of the trigger, the three BOOL conditions and `le(aggregate_share_bps, 1000)`).
- **`Negated`:** the trigger holds but at least one condition fails, or the share is above 1000 basis points. Example: `factsMultiFail` in `core.lean`.
- **`Silent`:** the trigger fails. No acquisition of own shares by the company, so AktG § 71 Abs. 1 Nr. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS71`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same acquisition with the share at 1000 basis points, `Holds`, versus 1001 basis points, `Negated`. Only `aggregate_share_bps` differs.
- `holds_requires_all_elements`: `Holds` forces every condition and the share at or below 1000 basis points.
- `silent_requires_no_acquisition`: `Silent` is reached only when the company does not acquire own shares.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/vorstand.json` (Vorstand der Gesellschaft) and `seats/aktionaer.json` (Aktionär). `tests/mirror_cases.json` holds eight cases: two `Holds` (share at the cap and below it), one `Negated` with several failures, one `Silent` (no acquisition), and one isolated flip per non-trigger element from the `Holds` vector (`averts`, the share at 1001 basis points, the Rücklage condition, full payment). The trigger flip gives `Silent`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Nr. 1 and Abs. 2 are met in the input facts. It does not model the reasons given for an acquisition, the valuation of the shares, the Abs. 4 consequences of a violation, or the rules for the other purposes listed in Abs. 1.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
