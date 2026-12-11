# EStG § 48c — Anrechnung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 48c, 1068846, 1071316, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Soweit der Abzugsbetrag einbehalten und angemeldet worden ist, wird er auf vom Leistenden zu entrichtende Steuern nacheinander wie folgt angerechnet: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die nach § 41a Absatz 1 einbehaltene und angemeldete Lohnsteuer,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Vorauszahlungen auf die Einkommen- oder Körperschaftsteuer,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Einkommen- oder Körperschaftsteuer des Besteuerungs- oder Veranlagungszeitraums, in dem die Leistung erbracht worden ist, und</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die vom Leistenden im Sinne der §§ 48, 48a anzumeldenden und abzuführenden Abzugsbeträge.</LA></DD></DL> <SUP class="Rec">2</SUP>Die Anrechnung nach Satz 1 Nummer 2 kann nur für Vorauszahlungszeiträume innerhalb des Besteuerungs- oder Veranlagungszeitraums erfolgen, in dem die Leistung erbracht worden ist. <SUP class="Rec">3</SUP>Die Anrechnung nach Satz 1 Nummer 2 darf nicht zu einer Erstattung führen.</P><P>(2) <SUP class="Rec">1</SUP>Auf Antrag des Leistenden erstattet das nach § 20a Absatz 1 der Abgabenordnung zuständige Finanzamt den Abzugsbetrag. <SUP class="Rec">2</SUP>Die Erstattung setzt voraus, dass der Leistende nicht zur Abgabe von Lohnsteueranmeldungen verpflichtet ist und eine Veranlagung zur Einkommen- oder Körperschaftsteuer nicht in Betracht kommt oder der Leistende glaubhaft macht, dass im Veranlagungszeitraum keine zu sichernden Steueransprüche entstehen werden. <SUP class="Rec">3</SUP>Der elektronische Antrag ist nach amtlich vorgeschriebenem Datensatz über die amtlich vorgeschriebene Schnittstelle bis zum Ablauf des zweiten Kalenderjahres zu übermitteln, das auf das Jahr folgt, in dem der Abzugsbetrag angemeldet worden ist; weitergehende Fristen nach einem Abkommen zur Vermeidung der Doppelbesteuerung bleiben unberührt. <SUP class="Rec">4</SUP>Auf Antrag kann das Finanzamt zur Vermeidung unbilliger Härten auf eine elektronische Übermittlung des Antrags verzichten. <SUP class="Rec">5</SUP>In diesem Fall ist der Antrag auf Erstattung des Abzugsbetrags vom Leistenden nach amtlich vorgeschriebenem Muster zu stellen.</P><P>(3) Das Finanzamt kann die Anrechnung ablehnen, soweit der angemeldete Abzugsbetrag nicht abgeführt worden ist und Anlass zu der Annahme besteht, dass ein Missbrauch vorliegt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 48c Abs. 2** (Erstattung des Abzugsbetrags auf Antrag durch das Finanzamt). Sentence 1 carries the trigger (`Der Abzugsbetrag ist angemeldet worden`, as stated in Satz 3) and the consequence (`erstattet`, not an input). Sentence 2 carries the refund precondition. Sentence 3 carries the deadline for the electronic application. Sentences 4 and 5 (waiver of electronic transmission and the paper form) are out of scope and are not modelled. Abs. 1 (order of set-off) and Abs. 3 (refusal of set-off for abuse) are out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `abzugsbetrag_angemeldet` (trigger) | BOOL | `der Abzugsbetrag angemeldet worden ist` (Abs. 2 Satz 3) | `abzugsbetragAngemeldet` |
| `erstattungsvoraussetzung_satz2` | BOOL | `Die Erstattung setzt voraus, dass ... nicht zur Abgabe von Lohnsteueranmeldungen verpflichtet ist und eine Veranlagung ... nicht in Betracht kommt oder der Leistende glaubhaft macht, dass ... keine zu sichernden Steueransprüche entstehen werden` (Satz 2, both alternatives in one element) | `erstattungsvoraussetzungSatz2` |
| `antrag_frist_gewahrt` | BOOL | `Der elektronische Antrag ist ... bis zum Ablauf des zweiten Kalenderjahres zu übermitteln, das auf das Jahr folgt, in dem der Abzugsbetrag angemeldet worden ist` (Satz 3) | `antragFristGewahrt` |

The consequence (`erstattet das ... Finanzamt den Abzugsbetrag`) is not an input element, and the claim itself (`Auf Antrag des Leistenden`) is not modelled as an element. `Holds` means that the conditions of Abs. 2 are met and the refund under Satz 1 is available. The electronic form requirement of Satz 3 (`amtlich vorgeschriebener Datensatz`) and the waiver of Satz 4 are not modelled; `antrag_frist_gewahrt` covers only the deadline. No element is an integer: the slice states the deadline as a calendar year relative to the reporting year, which is expressed as a BOOL (`innerhalb der Frist`).

## Verdict rule

- **`Holds`:** `abzugsbetrag_angemeldet`, `erstattungsvoraussetzung_satz2` and `antrag_frist_gewahrt` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two conditions fails.
- **`Silent`:** the trigger fails. No withholding amount has been reported, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS48c`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with all conditions met (`Holds`) versus the same facts with the deadline missed (`Negated`). Only `antrag_frist_gewahrt` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/leistender.json` (Leistender) and `seats/finanzamt.json` (Finanzamt). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (two failures), `Silent` (nothing reported), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, the decision of the Finanzamt on an application, the amount of the refund, or the rules on other taxes in Abs. 1 and Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
