# EStG § 48a — Verfahren

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 48a, 1063638, 1065937, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Der Leistungsempfänger hat bis zum zehnten Tag nach Ablauf des Monats, in dem die Gegenleistung im Sinne des § 48 erbracht wird, eine elektronische Anmeldung, in der er den Steuerabzug für den Anmeldungszeitraum selbst zu berechnen hat, nach amtlich vorgeschriebenem Datensatz über die amtlich vorgeschriebene Schnittstelle zu übermitteln. <SUP class="Rec">2</SUP>Auf Antrag kann das Finanzamt zur Vermeidung unbilliger Härten auf die Übermittlung nach amtlich vorgeschriebenem Datensatz über die amtlich vorgeschriebene Schnittstelle verzichten; in diesem Fall ist die Anmeldung vom Leistungsempfänger nach amtlich vorgeschriebenem Vordruck abzugeben. <SUP class="Rec">3</SUP>Der Abzugsbetrag ist am zehnten Tag nach Ablauf des Anmeldungszeitraums fällig und an das für den Leistenden zuständige Finanzamt für Rechnung des Leistenden abzuführen. <SUP class="Rec">4</SUP>Die Anmeldung des Abzugsbetrags steht einer Steueranmeldung gleich.</P><P>(2) Der Leistungsempfänger hat mit dem Leistenden unter Angabe <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">des Namens und der Anschrift des Leistenden,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">des Rechnungsbetrags, des Rechnungsdatums und des Zahlungstags,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">der Höhe des Steuerabzugs und</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">des Finanzamts, bei dem der Abzugsbetrag angemeldet worden ist,</LA></DD></DL>über den Steuerabzug abzurechnen.</P><P>(3) <SUP class="Rec">1</SUP>Der Leistungsempfänger haftet für einen nicht oder zu niedrig abgeführten Abzugsbetrag. <SUP class="Rec">2</SUP>Der Leistungsempfänger haftet nicht, wenn ihm im Zeitpunkt der Gegenleistung eine Freistellungsbescheinigung (§ 48b) vorgelegen hat, auf deren Rechtmäßigkeit er vertrauen konnte. <SUP class="Rec">3</SUP>Er darf insbesondere dann nicht auf eine Freistellungsbescheinigung vertrauen, wenn diese durch unlautere Mittel oder durch falsche Angaben erwirkt wurde und ihm dies bekannt oder infolge grober Fahrlässigkeit nicht bekannt war. <SUP class="Rec">4</SUP>Den Haftungsbescheid erlässt das für den Leistenden zuständige Finanzamt.</P><P>(4) § 50b gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 48a Abs. 3** (Haftung des Leistungsempfängers für den Abzugsbetrag). Satz 1 gives the liability rule; Satz 2 gives the exemption by an exemption certificate (§ 48b); Satz 3 limits reliance on that certificate. The consequence (`haftet`) is not an input element. `Holds` means that the liability applies.

Out of scope: Abs. 1 (electronic filing duty and deadlines), Abs. 2 (settlement duty), Abs. 4 (reference to § 50b). The Haftungsbescheid sentence of Satz 4 names only the competent office and is not modelled. The cross-reference to § 48b is not expanded; the certificate enters only as the Boolean `freistellung_at_payment`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `withholding_underpaid` (trigger) | BOOL | `für einen nicht oder zu niedrig abgeführten Abzugsbetrag` (Satz 1) | `withholdingUnderpaid` |
| `freistellung_at_payment` | BOOL | `im Zeitpunkt der Gegenleistung eine Freistellungsbescheinigung (§ 48b) vorgelegen hat` (Satz 2) | `freistellungAtPayment` |
| `certificate_fraud_known` | BOOL | `durch unlautere Mittel oder durch falsche Angaben erwirkt wurde und ihm dies bekannt oder infolge grober Fahrlässigkeit nicht bekannt war` (Satz 3) | `certificateFraudKnown` |

No element is an integer: the slice states no amount, period or rate for this subsection.

## Verdict rule

- **`Holds`:** the trigger holds and either no exemption certificate was presented at the time of the consideration, or the certificate was obtained by improper means or false statements that were known or not unknown through gross negligence (`holds` = `all` of `withholding_underpaid` and `any` of `not freistellung_at_payment` and `certificate_fraud_known`).
- **`Negated`:** the trigger holds, a certificate was presented, and the Satz 3 case does not apply. The exemption of Satz 2 is engaged, so the liability does not apply (`factsExempt`).
- **`Silent`:** the trigger fails. The amount was not or not too low remitted, so Abs. 3 is not engaged.

Note on Satz 2: the slice says `auf deren Rechtmäßigkeit er vertrauen konnte`. The model captures the reliance limit only through Satz 3 (`certificate_fraud_known`), which is the case the text names. Other grounds on which reliance could fail are not modelled.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS48a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: (a) the same underpaid case without a certificate (`Holds`) versus with a certificate (`Negated`), differing only in `freistellung_at_payment`; (b) the certificate case with and without known fraud (`Negated` versus `Holds`), differing only in `certificate_fraud_known`.
- `holds_requires_underpayment_and_no_protection`: `Holds` forces the underpayment and either the absence of the certificate or known fraud.
- `silent_requires_no_underpayment`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/leistungsempfaenger.json` (Leistungsempfänger) and `seats/finanzamt.json` (Finanzamt). Both seat questions for `certificate_fraud_known` name both alternatives of Satz 3 (`unlautere Mittel` and `falsche Angaben`) and both knowledge alternatives (`bekannt` and `grobe Fahrlässigkeit nicht bekannt`).

`tests/mirror_cases.json` holds seven cases: `Holds` (underpaid, no certificate), `Silent` (trigger absent, three vectors), `Negated` (certificate present, no fraud), `Holds` (certificate with known fraud), and `Holds` (fraud flag without certificate, showing that the fraud element alone does not change the verdict). The isolated flip of `certificate_fraud_known` that changes the verdict starts from the `Negated` vector, because from the `Holds` vector without a certificate the fraud element has no effect.

## Scope and limits

The verdict only states whether the conditions of Abs. 3 are met in the input facts. It does not model how the underpayment is established, the amount of the liability, the Haftungsbescheid, or the procedure under Abs. 1 and 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
