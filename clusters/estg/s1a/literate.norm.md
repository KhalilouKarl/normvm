# EStG § 1a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 1a, 54928, 57424, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) Für Staatsangehörige eines Mitgliedstaates der Europäischen Union oder eines Staates, auf den das Abkommen über den Europäischen Wirtschaftsraum anwendbar ist, die nach § 1 Absatz 1 unbeschränkt einkommensteuerpflichtig sind oder die nach § 1 Absatz 3 als unbeschränkt einkommensteuerpflichtig zu behandeln sind, gilt bei Anwendung von § 10 Absatz 1a und § 26 Absatz 1 Satz 1 Folgendes: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Aufwendungen im Sinne des § 10 Absatz 1a sind auch dann als Sonderausgaben abziehbar, wenn der Empfänger der Leistung oder Zahlung nicht unbeschränkt einkommensteuerpflichtig ist. <SUP class="Rec">2</SUP>Voraussetzung ist, dass <DL Type="alpha"><DT>a)</DT><DD Font="normal"><LA>der Empfänger seinen Wohnsitz oder gewöhnlichen Aufenthalt im Hoheitsgebiet eines anderen Mitgliedstaates der Europäischen Union oder eines Staates hat, auf den das Abkommen über den Europäischen Wirtschaftsraum Anwendung findet und</LA></DD><DT>b)</DT><DD Font="normal"><LA>die Besteuerung der nach § 10 Absatz 1a zu berücksichtigenden Leistung oder Zahlung beim Empfänger durch eine Bescheinigung der zuständigen ausländischen Steuerbehörde nachgewiesen wird;</LA></DD></DL></LA></DD><DT>1a.</DT><DD Font="normal"><LA Size="normal">(weggefallen)</LA></DD><DT>1b.</DT><DD Font="normal"><LA Size="normal">(weggefallen)</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der nicht dauernd getrennt lebende Ehegatte ohne Wohnsitz oder gewöhnlichen Aufenthalt im Inland wird auf Antrag für die Anwendung des § 26 Absatz 1 Satz 1 als unbeschränkt einkommensteuerpflichtig behandelt. <SUP class="Rec">2</SUP>Nummer 1 Satz 2 Buchstabe a gilt entsprechend. <SUP class="Rec">3</SUP>Bei Anwendung des § 1 Absatz 3 Satz 2 ist auf die Einkünfte beider Ehegatten abzustellen und der Grundfreibetrag nach § 32a Absatz 1 Satz 2 Nummer 1 zu verdoppeln.</LA></DD></DL></P><P>(2) Für unbeschränkt einkommensteuerpflichtige Personen im Sinne des § 1 Absatz 2, die die Voraussetzungen des § 1 Absatz 3 Satz 2 bis 5 erfüllen, und für unbeschränkt einkommensteuerpflichtige Personen im Sinne des § 1 Absatz 3, die die Voraussetzungen des § 1 Absatz 2 Satz 1 Nummer 1 und 2 erfüllen und an einem ausländischen Dienstort tätig sind, gilt die Regelung des Absatzes 1 Nummer 2 entsprechend mit der Maßgabe, dass auf Wohnsitz oder gewöhnlichen Aufenthalt im Staat des ausländischen Dienstortes abzustellen ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 1a Abs. 1 Nr. 1** (Sonderausgabenabzug von Aufwendungen im Sinne des § 10 Abs. 1a, wenn der Empfänger nicht unbeschränkt einkommensteuerpflichtig ist). Sentence 1 of Nr. 1 carries the rule (`Aufwendungen im Sinne des § 10 Absatz 1a sind auch dann als Sonderausgaben abziehbar, wenn der Empfänger der Leistung oder Zahlung nicht unbeschränkt einkommensteuerpflichtig ist.`). Sentence 2 (`Voraussetzung ist, dass`) with its letters a) and b) (joined by `und`) lists the conditions that must all be met.

Out of scope: Abs. 1 Nr. 2 (Ehegatten-Antrag), Abs. 1 Nr. 1a and 1b (weggefallen), Abs. 2 (unbeschränkt Steuerpflichtige nach § 1 Abs. 2 und 3 mit ausländischem Dienstort). The content of § 10 Abs. 1a is a cross-reference that defines the expenses; it is not modelled as an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `eu_ewr_national_taxpayer_unbeschraenkt` (trigger) | BOOL | `Für Staatsangehörige eines Mitgliedstaates der Europäischen Union oder eines Staates, auf den das Abkommen über den Europäischen Wirtschaftsraum anwendbar ist, die nach § 1 Absatz 1 unbeschränkt einkommensteuerpflichtig sind oder die nach § 1 Absatz 3 als unbeschränkt einkommensteuerpflichtig zu behandeln sind` | `euEwrNationalTaxpayerUnbeschraenkt` |
| `recipient_not_unbeschraenkt` | BOOL | `wenn der Empfänger der Leistung oder Zahlung nicht unbeschränkt einkommensteuerpflichtig ist` (Nr. 1 Satz 1) | `recipientNotUnbeschraenkt` |
| `recipient_residence_eu_ewr` | BOOL | `der Empfänger seinen Wohnsitz oder gewöhnlichen Aufenthalt im Hoheitsgebiet eines anderen Mitgliedstaates der Europäischen Union oder eines Staates hat, auf den das Abkommen über den Europäischen Wirtschaftsraum Anwendung findet` (Nr. 1 Satz 2 Buchst. a) | `recipientResidenceEuEwr` |
| `tax_proof_certificate` | BOOL | `die Besteuerung der nach § 10 Absatz 1a zu berücksichtigenden Leistung oder Zahlung beim Empfänger durch eine Bescheinigung der zuständigen ausländischen Steuerbehörde nachgewiesen wird` (Nr. 1 Satz 2 Buchst. b) | `taxProofCertificate` |

No element is an integer: the slice states no amount, period or count for this rule. The consequence (`als Sonderausgaben abziehbar`) is not an input element. `Holds` means that the Nr. 1 conditions are met for the payment in question.

## Verdict rule

- **`Holds`:** the trigger holds, the recipient is not unbeschränkt einkommensteuerpflichtig, the recipient has residence or habitual abode in another EU or EEA state, and the taxation is proven by a certificate of the foreign tax authority (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three Nr. 1 conditions fails.
- **`Silent`:** the trigger fails. The taxpayer is not an EU/EEA national unlimitedly taxable under § 1 Abs. 1 or treated so under § 1 Abs. 3, so § 1a Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS1a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same payment with all conditions met, `Holds`, versus the same payment without the foreign tax certificate, `Negated`. Only `tax_proof_certificate` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and all three Nr. 1 conditions.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/finanzamt.json` (Finanzamt) and `seats/steuerpflichtige_person.json` (Steuerpflichtige Person). Each seat question names every alternative of its element: the trigger covers EU and EEA nationality and § 1 Abs. 1 and § 1 Abs. 3; the residence element covers Wohnsitz and gewöhnlicher Aufenthalt and the EU and EEA territories. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (trigger absent with all other facts false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, each Nr. 1 condition flip gives `Negated`).

## Scope and limits

The verdict only states whether the Nr. 1 conditions are met in the input facts. It does not model the content of § 10 Abs. 1a, the amount of deductible expenses, the foreign tax certificate itself, or the other subsections of § 1a. The reading of "Staatsangehörige" and "unbeschränkt einkommensteuerpflichtig" is taken from the statute text only; no separate doctrinal split is recorded.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
