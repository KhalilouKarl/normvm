# EStG § 45d — Mitteilungen an das Bundeszentralamt für Steuern

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 45d, 1049228, 1051446, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Wer nach § 44 Absatz 1 dieses Gesetzes und nach § 7 des Investmentsteuergesetzes zum Steuerabzug verpflichtet ist, hat dem Bundeszentralamt für Steuern nach Maßgabe des § 93c der Abgabenordnung neben den in § 93c Absatz 1 der Abgabenordnung genannten Angaben folgende Daten zu übermitteln: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei den Kapitalerträgen, für die ein Freistellungsauftrag erteilt worden ist, <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">die Kapitalerträge, bei denen vom Steuerabzug Abstand genommen worden ist oder bei denen Kapitalertragsteuer auf Grund des Freistellungsauftrags gemäß § 44b Absatz 6 Satz 4 dieses Gesetzes oder gemäß § 7 Absatz 5 Satz 1 des Investmentsteuergesetzes erstattet wurde,</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">die Kapitalerträge, bei denen die Erstattung von Kapitalertragsteuer beim Bundeszentralamt für Steuern beantragt worden ist,</LA></DD></DL></LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Kapitalerträge, bei denen auf Grund einer Nichtveranlagungs-Bescheinigung einer natürlichen Person nach § 44a Absatz 2 Satz 1 Nummer 2 vom Steuerabzug Abstand genommen oder eine Erstattung vorgenommen wurde.</LA></DD></DL><SUP class="Rec">2</SUP>Bei einem gemeinsamen Freistellungsauftrag sind die Daten beider Ehegatten zu übermitteln. <SUP class="Rec">3</SUP>§ 72a Absatz 4, § 93c Absatz 1 Nummer 3 und § 203a der Abgabenordnung finden keine Anwendung.</P><P>(2) <SUP class="Rec">1</SUP>Das Bundeszentralamt für Steuern darf den Sozialleistungsträgern die Daten nach Absatz 1 mitteilen, soweit dies zur Überprüfung des bei der Sozialleistung zu berücksichtigenden Einkommens oder Vermögens erforderlich ist oder die betroffene Person zustimmt. <SUP class="Rec">2</SUP>Für Zwecke des Satzes 1 ist das Bundeszentralamt für Steuern berechtigt, die ihm von den Sozialleistungsträgern übermittelten Daten mit den vorhandenen Daten nach Absatz 1 im Wege des automatisierten Datenabgleichs zu überprüfen und das Ergebnis den Sozialleistungsträgern mitzuteilen.</P><P>(3) (weggefallen)</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 45d Abs. 1 Satz 1 Nr. 1 und Nr. 2** (Pflicht des Steuerabzugsverpflichteten, dem Bundeszentralamt für Steuern bestimmte Daten zu übermitteln). The duty is modelled as the set of conditions under which the listed data must be transmitted; the transmission itself (`hat ... zu übermitteln`) is the consequence and is not an input.

Out of scope: Satz 2 (gemeinsamer Freistellungsauftrag, Datenpflicht beider Ehegatten), Satz 3 (Nichtanwendung von § 72a Absatz 4, § 93c Absatz 1 Nummer 3 und § 203a AO), Abs. 2 (Mitteilung an Sozialleistungsträger und automatisierter Datenabgleich) and Abs. 3 (weggefallen). The content of § 93c AO and § 44a Absatz 2 Satz 1 Nummer 2 EStG enters only as cross-references and is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `withholding_obligor` (trigger) | BOOL | `Wer nach § 44 Absatz 1 dieses Gesetzes und nach § 7 des Investmentsteuergesetzes zum Steuerabzug verpflichtet ist` | `withholdingObligor` |
| `freistellungsauftrag_erteilt` | BOOL | `bei den Kapitalerträgen, für die ein Freistellungsauftrag erteilt worden ist` (Nr. 1) | `freistellungsauftragErteilt` |
| `freistellung_outcome_or_request` | BOOL | `die Kapitalerträge, bei denen vom Steuerabzug Abstand genommen worden ist oder bei denen Kapitalertragsteuer ... erstattet wurde` (Nr. 1 Buchst. a) bzw. `die Kapitalerträge, bei denen die Erstattung von Kapitalertragsteuer beim Bundeszentralamt für Steuern beantragt worden ist` (Nr. 1 Buchst. b) | `freistellungOutcomeOrRequest` |
| `nichtveranlagung_bescheinigung` | BOOL | `die Kapitalerträge, bei denen auf Grund einer Nichtveranlagungs-Bescheinigung einer natürlichen Person nach § 44a Absatz 2 Satz 1 Nummer 2 vom Steuerabzug Abstand genommen oder eine Erstattung vorgenommen wurde` (Nr. 2) | `nichtveranlagungBescheinigung` |

Nr. 1 Buchst. a and b are two alternatives for the same Freistellungsauftrag category, so they form one element. The Nr. 1 category applies only together with a Freistellungsauftrag, which is why `freistellungsauftrag_erteilt` and `freistellung_outcome_or_request` are combined by `all`. Nr. 2 is a separate category and enters as its own element.

No element is an integer: the modelled subsection states no amount, day count or rate. The consequence (`Daten zu übermitteln`) is not an input element. `Holds` means that the conditions for the data transmission duty are met.

## Verdict rule

- **`Holds`:** `withholding_obligor` holds and either (`freistellungsauftrag_erteilt` and `freistellung_outcome_or_request`) or `nichtveranlagung_bescheinigung` holds.
- **`Negated`:** `withholding_obligor` holds but neither Nr. 1 nor Nr. 2 is met by the facts.
- **`Silent`:** `withholding_obligor` fails. § 45d Abs. 1 is not engaged.

The `holds` expression is `all` of the trigger and an `any` of the Nr. 1 conjunction and the Nr. 2 element.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS45d`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same obligor case with a Freistellungsauftrag, `Holds`, versus without it, `Negated`. Only `freistellungsauftrag_erteilt` differs.
- `holds_nv_witness`: the Nr. 2 alternative alone yields `Holds`.
- `holds_requires_obligor_and_relief`: `Holds` forces the obligor condition and either Nr. 1 or Nr. 2.
- `silent_requires_no_obligor`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/abzugsverpflichteter.json` (Steuerabzugsverpflichteter) and `seats/betroffene_person.json` (Betroffene Person). Each seat question covers every statutory alternative of its element; the Nr. 1 outcome question names both Buchstabe a and Buchstabe b.

`tests/mirror_cases.json` holds eight cases. Base cases cover `Holds` through Nr. 1, `Holds` through Nr. 2, `Negated` without any relief basis, `Silent` with the trigger absent, and an all-true `Holds`. Isolated flips from the Holds vector `(obligor, FSA, outcome, NV) = (true, true, true, false)` are: trigger flip gives `Silent`; FSA flip gives `Negated`; outcome flip gives `Negated`. The Nr. 2 flip from that vector gives `Holds` (the Nr. 1 branch still holds), so the Nr. 2 boundary is tested from `(true, false, false, false)` (`Negated`) to `(true, false, false, true)` (`Holds`).

## Scope and limits

The verdict only states whether the conditions of § 45d Abs. 1 Satz 1 Nr. 1 and Nr. 2 are met in the input facts. It does not model how the facts are established, whether a transmission has taken place, the content of the data under § 93c AO, or the rules for Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
