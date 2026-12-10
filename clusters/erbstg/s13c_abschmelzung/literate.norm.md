# ErbStG §§ 13a, 13c — Business Relief Abschmelzung & €90M Cliff

Formal verification of `§ 13c Abs. 1 ErbStG` interacting with `§ 13a Abs. 1, 10 ErbStG`, proving a discontinuous `+€4,050,030` tax jump upon `+€1` acquisition value increase (`€89,999,999 -> €90,000,000`) when full-exemption relief drops from `15%` to `0%`.

## Official Statutory Text (`§ 5 UrhG`)

### § 13c Abs. 1 ErbStG — Gradual Tapering & €90M Elimination Threshold
<!-- @ref(erbstg_1974, § 13c Abs. 1, 111076, 111695, 0be82e8e1b128bfb91f002b18612b7e7d1fd7eddf96908b6afb0cc0d1a7f1794) -->
```xml-slice
<P>(1) Überschreitet der Erwerb von begünstigtem Vermögen im Sinne des § 13b Absatz 2 die Grenze des § 13a Absatz 1 Satz 1 von 26 Millionen Euro, verringert sich auf Antrag des Erwerbers der Verschonungsabschlag nach § 13a Absatz 1 oder Absatz 10 um jeweils einen Prozentpunkt für jede vollen 750 000 Euro, die der Wert des begünstigten Vermögens im Sinne des § 13b Absatz 2 den Betrag von 26 Millionen Euro übersteigt. Im Fall des § 13a Absatz 10 wird ab einem Erwerb von begünstigtem Vermögen im Sinne des § 13b Absatz 2 in Höhe von 90 Millionen Euro ein Verschonungsabschlag nicht mehr gewährt.</P>
```

### § 13a Abs. 1 ErbStG — 26-Million-Euro Threshold & 10-Year Aggregation
<!-- @ref(erbstg_1974, § 13a Abs. 1, 71440, 72500, 0be82e8e1b128bfb91f002b18612b7e7d1fd7eddf96908b6afb0cc0d1a7f1794) -->
```xml-slice
<P>(1) Begünstigtes Vermögen im Sinne des § 13b Absatz 2 bleibt vorbehaltlich der folgenden Absätze zu 85 Prozent steuerfrei (Verschonungsabschlag), wenn der Erwerb begünstigten Vermögens im Sinne des § 13b Absatz 2 zuzüglich der Erwerbe im Sinne des Satzes 2 insgesamt 26 Millionen Euro nicht übersteigt. Bei mehreren Erwerben begünstigten Vermögens im Sinne des § 13b Absatz 2 von derselben Person innerhalb von zehn Jahren werden bei der Anwendung des Satzes 1 die früheren Erwerbe nach ihrem früheren Wert dem letzten Erwerb hinzugerechnet. Wird die Grenze von 26 Millionen Euro durch mehrere innerhalb von zehn Jahren von derselben Person anfallende Erwerbe überschritten, entfällt die Steuerbefreiung für die bis dahin nach Satz 1 oder Absatz 10 als steuerfrei behandelten früheren Erwerbe mit Wirkung für die Vergangenheit. Die Festsetzungsfrist für die Steuer der früheren Erwerbe endet nicht vor dem Ablauf des vierten Jahres, nachdem das für die Erbschaftsteuer zuständige Finanzamt von dem letzten Erwerb Kenntnis erlangt.</P>
```

## Three-Valued Verdict & Verified Witnesses
- **`Holds`:** Relief under `§ 13a / § 13c` applies (`verschonung_bps > 0`) for acquisitions strictly below `€90,000,000` (option) passing the 90% administrative asset gate.
- **`Negated`:** Zero business relief (`verschonung_bps = 0`) applies at `>= €90,000,000` (`§ 13c Abs. 1 S. 2`) or upon failing the 90% test (`§ 13b Abs. 2 S. 2`).
- **`Silent`:** Section 13c tapering does not trigger where net favored business assets equal zero (`beguenstigtes_vermoegen_cents = 0`).

> **Verification Notice (`§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB`):** Scientific *research artifact* providing **no legal or tax advice** and creating no confidentiality obligation under `§ 203 StGB`. Verbatim statutory slices quoted under `§ 5 UrhG`.
