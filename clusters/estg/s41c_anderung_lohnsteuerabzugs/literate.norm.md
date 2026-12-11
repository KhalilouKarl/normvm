# EStG § 41c — Änderung des Lohnsteuerabzugs

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 41c, 923564, 927412, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Der Arbeitgeber ist berechtigt, bei der jeweils nächstfolgenden Lohnzahlung bisher erhobene Lohnsteuer zu erstatten oder noch nicht erhobene Lohnsteuer nachträglich einzubehalten, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn ihm elektronische Lohnsteuerabzugsmerkmale zum Abruf zur Verfügung gestellt werden oder ihm der Arbeitnehmer eine Bescheinigung für den Lohnsteuerabzug mit Eintragungen vorlegt, die auf einen Zeitpunkt vor Abruf der Lohnsteuerabzugsmerkmale oder vor Vorlage der Bescheinigung für den Lohnsteuerabzug zurückwirken, oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wenn er erkennt, dass er die Lohnsteuer bisher nicht vorschriftsmäßig einbehalten hat; dies gilt auch bei rückwirkender Gesetzesänderung.</LA></DD></DL> <SUP class="Rec">2</SUP>In den Fällen des Satzes 1 Nummer 1, wenn es sich um Lohnsteuerabzugsmerkmale nach § 39 Absatz 4 Nummer 4 handelt, und in den Fällen des Satzes 1 Nummer 2 ist der Arbeitgeber jedoch verpflichtet, wenn ihm dies wirtschaftlich zumutbar ist.</P><P>(2) <SUP class="Rec">1</SUP>Die zu erstattende Lohnsteuer ist dem Betrag zu entnehmen, den der Arbeitgeber für seine Arbeitnehmer insgesamt an Lohnsteuer einbehalten oder übernommen hat. <SUP class="Rec">2</SUP>Wenn die zu erstattende Lohnsteuer aus dem Betrag nicht gedeckt werden kann, der insgesamt an Lohnsteuer einzubehalten oder zu übernehmen ist, wird der Fehlbetrag dem Arbeitgeber auf Antrag vom Betriebsstättenfinanzamt ersetzt.</P><P>(3) <SUP class="Rec">1</SUP>Nach Ablauf des Kalenderjahres oder, wenn das Dienstverhältnis vor Ablauf des Kalenderjahres endet, nach Beendigung des Dienstverhältnisses, ist die Änderung des Lohnsteuerabzugs nur bis zur Übermittlung oder Ausschreibung der Lohnsteuerbescheinigung zulässig. <SUP class="Rec">2</SUP>Bei Änderung des Lohnsteuerabzugs nach Ablauf des Kalenderjahres ist die nachträglich einzubehaltende Lohnsteuer nach dem Jahresarbeitslohn zu ermitteln. <SUP class="Rec">3</SUP>Eine Erstattung von Lohnsteuer ist nach Ablauf des Kalenderjahres nur im Wege des Lohnsteuer-Jahresausgleichs nach § 42b zulässig. <SUP class="Rec">4</SUP>Eine Minderung der einzubehaltenden und zu übernehmenden Lohnsteuer (§ 41a Absatz 1 Satz 1 Nummer 1) nach § 164 Absatz 2 Satz 1 der Abgabenordnung ist nach der Übermittlung oder Ausschreibung der Lohnsteuerbescheinigung nur dann zulässig, wenn sich der Arbeitnehmer ohne vertraglichen Anspruch und gegen den Willen des Arbeitgebers Beträge verschafft hat, für die Lohnsteuer einbehalten wurde. <SUP class="Rec">5</SUP>In diesem Fall hat der Arbeitgeber die bereits übermittelte oder ausgestellte Lohnsteuerbescheinigung zu berichtigen und sie als geändert gekennzeichnet an die Finanzverwaltung zu übermitteln; § 41b Absatz 1 gilt entsprechend. <SUP class="Rec">6</SUP>Der Arbeitgeber hat seinen Antrag zu begründen und die Lohnsteuer-Anmeldung (§ 41a Absatz 1 Satz 1) zu berichtigen.</P><P>(4) <SUP class="Rec">1</SUP>Der Arbeitgeber hat die Fälle, in denen er die Lohnsteuer nach Absatz 1 nicht nachträglich einbehält oder die Lohnsteuer nicht nachträglich einbehalten kann, weil <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Arbeitnehmer vom Arbeitgeber Arbeitslohn nicht mehr bezieht oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Arbeitgeber nach Ablauf des Kalenderjahres bereits die Lohnsteuerbescheinigung übermittelt oder ausgeschrieben hat,</LA></DD></DL>dem Betriebsstättenfinanzamt unverzüglich elektronisch anzuzeigen. <SUP class="Rec">2</SUP>Das Finanzamt hat die zu wenig erhobene Lohnsteuer vom Arbeitnehmer nachzufordern, wenn der nachzufordernde Betrag 10 Euro übersteigt. <SUP class="Rec">3</SUP>§ 42d bleibt unberührt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 41c Abs. 4 Satz 2** (Nachforderung der zu wenig erhobenen Lohnsteuer durch das Finanzamt, wenn der nachzufordernde Betrag 10 Euro übersteigt). The trigger is the set of cases described in **Abs. 4 Satz 1**, to which Satz 2 refers with `die zu wenig erhobene Lohnsteuer`. Satz 1 (the employer's duty to report these cases) is an obligation and is not modelled as an element. Abs. 1, Abs. 2, Abs. 3, Satz 3 of Abs. 4 (`§ 42d bleibt unberührt`) and all other subsections are out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `faelle_abs4_satz1` (trigger) | BOOL | `Der Arbeitgeber hat die Fälle, in denen er die Lohnsteuer nach Absatz 1 nicht nachträglich einbehält oder die Lohnsteuer nicht nachträglich einbehalten kann, weil` … `der Arbeitnehmer vom Arbeitgeber Arbeitslohn nicht mehr bezieht oder` (Nr. 1) … `der Arbeitgeber nach Ablauf des Kalenderjahres bereits die Lohnsteuerbescheinigung übermittelt oder ausgeschrieben hat` (Nr. 2) | `faelleAbs4Satz1` |
| `nachzufordernder_betrag_cents` | EUR_CENTS (0 to 100000000) | `wenn der nachzufordernde Betrag 10 Euro übersteigt` (threshold 10 Euro = 1000 cents, strict) | `nachzufordernderBetragCents` |

The two alternatives of Abs. 4 Satz 1 (Nummer 1 and Nummer 2) are combined in the single trigger element `faelle_abs4_satz1`, as the statute states them as one case set. The threshold is strict (`übersteigt`), so `1000` cents does not satisfy the condition and `1001` cents does. The integer thresholds are the only numbers used, and both are stated in the slice.

The consequence (`hat ... nachzufordern`) is not an input element. `Holds` means that the consequence of Satz 2 applies.

## Verdict rule

- **`Silent`:** the trigger fails. No case of Abs. 4 Satz 1 is present, so Satz 2 is not engaged.
- **`Holds`:** the trigger holds and `nachzufordernder_betrag_cents` is strictly greater than 1000 cents (`holds` = `all` of the trigger and `gt(nachzufordernder_betrag_cents, 1000)`).
- **`Negated`:** the trigger holds but the amount is at most 1000 cents.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS41c`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with 1001 cents gives `Holds`, and with 1000 cents gives `Negated`. Only the amount differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and an amount strictly above 1000 cents.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same two core fields: `seats/finanzamt.json` (Betriebsstättenfinanzamt) and `seats/arbeitnehmer.json` (Arbeitnehmer). Both seat questions for the trigger cover both alternatives, number 1 and number 2. `tests/mirror_cases.json` holds six cases: `Holds` above the threshold (1001) and for a large amount, `Negated` at the threshold (1000) and at zero, and `Silent` with no case (for amounts 1001 and 0). The isolated flips from the `Holds` vector `(true, 1001)` are `(false, 1001)`, which gives `Silent`, and `(true, 1000)`, which gives `Negated`.

## Scope and limits

The verdict only states whether the conditions of § 41c Abs. 4 Satz 2 are met in the input facts. It does not model the employer's reporting duty in Satz 1, the amount of the reclaim, the procedure against the employee, or the rule that § 42d remains unaffected.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
