# EStG § 37b — Pauschalierung der Einkommensteuer bei Sachzuwendungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 37b, 811690, 814494, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Steuerpflichtige können die Einkommensteuer einheitlich für alle innerhalb eines Wirtschaftsjahres gewährten <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">betrieblich veranlassten Zuwendungen, die zusätzlich zur ohnehin vereinbarten Leistung oder Gegenleistung erbracht werden, und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Geschenke im Sinne des § 4 Absatz 5 Satz 1 Nummer 1,</LA></DD></DL>die nicht in Geld bestehen, mit einem Pauschsteuersatz von 30 Prozent erheben. <SUP class="Rec">2</SUP>Bemessungsgrundlage der pauschalen Einkommensteuer sind die Aufwendungen des Steuerpflichtigen einschließlich Umsatzsteuer; bei Zuwendungen an Arbeitnehmer verbundener Unternehmen ist Bemessungsgrundlage mindestens der sich nach § 8 Absatz 3 Satz 1 ergebende Wert. <SUP class="Rec">3</SUP>Die Pauschalierung ist ausgeschlossen, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">soweit die Aufwendungen je Empfänger und Wirtschaftsjahr oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wenn die Aufwendungen für die einzelne Zuwendung</LA></DD></DL>den Betrag von 10 000 Euro übersteigen.</P><P>(2) <SUP class="Rec">1</SUP>Absatz 1 gilt auch für betrieblich veranlasste Zuwendungen an Arbeitnehmer des Steuerpflichtigen, soweit sie nicht in Geld bestehen und zusätzlich zum ohnehin geschuldeten Arbeitslohn erbracht werden. <SUP class="Rec">2</SUP>In den Fällen des § 8 Absatz 2 Satz 2 bis 10, Absatz 3, § 40 Absatz 2 sowie in Fällen, in denen Vermögensbeteiligungen überlassen werden, ist Absatz 1 nicht anzuwenden; Entsprechendes gilt, soweit die Zuwendungen nach § 40 Absatz 1 pauschaliert worden sind. <SUP class="Rec">3</SUP>§ 37a Absatz 1 bleibt unberührt.</P><P>(3) <SUP class="Rec">1</SUP>Die pauschal besteuerten Sachzuwendungen bleiben bei der Ermittlung der Einkünfte des Empfängers außer Ansatz. <SUP class="Rec">2</SUP>Auf die pauschale Einkommensteuer ist § 40 Absatz 3 und 4 sinngemäß anzuwenden. <SUP class="Rec">3</SUP>Der Steuerpflichtige hat den Empfänger von der Steuerübernahme zu unterrichten.</P><P>(4) <SUP class="Rec">1</SUP>Die pauschale Einkommensteuer gilt als Lohnsteuer und ist von dem die Sachzuwendung gewährenden Steuerpflichtigen in der Lohnsteuer-Anmeldung der Betriebsstätte nach § 41 Absatz 2 anzumelden und spätestens am zehnten Tag nach Ablauf des für die Betriebsstätte maßgebenden Lohnsteuer-Anmeldungszeitraums an das Betriebsstättenfinanzamt abzuführen. <SUP class="Rec">2</SUP>Hat der Steuerpflichtige mehrere Betriebsstätten im Sinne des Satzes 1, so ist das Finanzamt der Betriebsstätte zuständig, in der die für die pauschale Besteuerung maßgebenden Sachbezüge ermittelt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 37b Abs. 1** (einheitliche Pauschalierung der Einkommensteuer auf Sachzuwendungen mit 30 Prozent, mit Ausschluss nach Satz 3). The other subsections are out of scope: Abs. 2 (Zuwendungen an Arbeitnehmer and the exclusions by cross-reference), Abs. 3 (Anrechnung beim Empfänger), Abs. 4 (Anmeldung und Abführung). The rate of 30 Prozent and the Bemessungsgrundlage of Satz 2 are the consequence and are not input elements.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `in_kind_business_benefit` (trigger) | BOOL | `betrieblich veranlassten Zuwendungen, die zusätzlich zur ohnehin vereinbarten Leistung oder Gegenleistung erbracht werden` (Nr. 1) or `Geschenke im Sinne des § 4 Absatz 5 Satz 1 Nummer 1` (Nr. 2), each `die nicht in Geld bestehen` | `inKindBusinessBenefit` |
| `recipient_year_expenses_cents` | EUR_CENTS (0 to 100 000 000) | `Die Pauschalierung ist ausgeschlossen, soweit die Aufwendungen je Empfänger und Wirtschaftsjahr` (Satz 3 Nr. 1), with the threshold `den Betrag von 10 000 Euro übersteigen` | `recipientYearExpensesCents` |
| `single_gift_expenses_cents` | EUR_CENTS (0 to 100 000 000) | `wenn die Aufwendungen für die einzelne Zuwendung` (Satz 3 Nr. 2), with the threshold `den Betrag von 10 000 Euro übersteigen` | `singleGiftExpensesCents` |

Notes on the mapping:
- The two alternatives of Nr. 1 and Nr. 2 form one trigger element, because the rule applies to both alongside each other and the text joins them with `und`. The qualifier `die nicht in Geld bestehen` is part of the same benefit description.
- The two alternatives of Satz 3 (`soweit` per recipient and year, `wenn` per single benefit) are modelled as two amount elements. The statutory amount `10 000 Euro` is written once in the slice and, by its position after the list, is read as the threshold for both alternatives. This attachment is an interpretation (see Scope and limits).
- The amounts are EUR_CENTS: `10 000 Euro` is 1 000 000 cents. No other number is used.

## Verdict rule

- **`Holds`:** the trigger holds, and both `recipient_year_expenses_cents` and `single_gift_expenses_cents` are at most 1 000 000 cents (`holds` = `all` of the trigger and two `le` comparisons).
- **`Negated`:** the trigger holds and at least one amount exceeds 1 000 000 cents, so the Pauschalierung is excluded under Satz 3. Example: `Negated` with the single benefit at 1 000 001 cents (`factsOverLimit`).
- **`Silent`:** the trigger fails. No in-kind business benefit or gift is given, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS37b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the single benefit at exactly 1 000 000 cents gives `Holds`; at 1 000 001 cents gives `Negated`. Only `singleGiftExpensesCents` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both amount limits.
- `silent_requires_no_benefit`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/zuwendender_steuerpflichtiger.json` (granting taxpayer) and `seats/betriebsstaettenfinanzamt.json` (business-establishment tax office). `tests/mirror_cases.json` holds seven cases: `Holds` (both amounts below the limit), `Holds` at the exact limit, `Negated` for each amount one cent over the limit (isolated flips from the `Holds` vector, each on one element), `Negated` with both amounts over the limit, and `Silent` for the trigger flip and for an all-zero vector.

## Scope and limits

- The verdict states only whether the conditions of § 37b Abs. 1 are met in the input facts, with amounts given in cents. It does not establish the amounts, the aggregation over the Wirtschaftsjahr, or whether a benefit is betrieblich veranlasst.
- The statute says the exclusion applies `soweit` (to the extent) for the per-recipient alternative. The model treats any excess as a full exclusion (`Negated`). It does not compute a partial amount.
- The reading that `den Betrag von 10 000 Euro übersteigen` applies to both alternatives of Satz 3 is an interpretation of the sentence structure, not a settled reading. It is recorded here so that it can be checked.
- The `Abs. 2` exclusions (`§ 8 Absatz 2 Satz 2 bis 10`, `Absatz 3`, `§ 40 Absatz 2`, Vermögensbeteiligungen) are not modelled. The case `Holds` in this model does not rule out those exclusions.
- The consequence (30 Prozent Pauschsteuersatz, Lohnsteuer-Anmeldung) is not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
