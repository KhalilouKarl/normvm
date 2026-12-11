# EStG § 39c — Einbehaltung der Lohnsteuer ohne Lohnsteuerabzugsmerkmale

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 39c, 864833, 867195, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Solange der Arbeitnehmer dem Arbeitgeber zum Zweck des Abrufs der elektronischen Lohnsteuerabzugsmerkmale (§ 39e Absatz 4 Satz 1) die ihm zugeteilte Identifikationsnummer sowie den Tag der Geburt schuldhaft nicht mitteilt oder das Bundeszentralamt für Steuern die Mitteilung elektronischer Lohnsteuerabzugsmerkmale ablehnt, hat der Arbeitgeber die Lohnsteuer nach Steuerklasse VI zu ermitteln. <SUP class="Rec">2</SUP>Kann der Arbeitgeber die elektronischen Lohnsteuerabzugsmerkmale wegen technischer Störungen nicht abrufen oder hat der Arbeitnehmer die fehlende Mitteilung der ihm zuzuteilenden Identifikationsnummer nicht zu vertreten, hat der Arbeitgeber für die Lohnsteuerberechnung die voraussichtlichen Lohnsteuerabzugsmerkmale im Sinne des § 38b längstens für die Dauer von drei Kalendermonaten zu Grunde zu legen. <SUP class="Rec">3</SUP>Hat nach Ablauf der drei Kalendermonate der Arbeitnehmer die Identifikationsnummer sowie den Tag der Geburt nicht mitgeteilt, ist rückwirkend Satz 1 anzuwenden. <SUP class="Rec">4</SUP>Sobald dem Arbeitgeber in den Fällen des Satzes 2 die elektronischen Lohnsteuerabzugsmerkmale vorliegen, sind die Lohnsteuerermittlungen für die vorangegangenen Monate zu überprüfen und, falls erforderlich, zu ändern. <SUP class="Rec">5</SUP>Die zu wenig oder zu viel einbehaltene Lohnsteuer ist jeweils bei der nächsten Lohnabrechnung auszugleichen.</P><P>(2) <SUP class="Rec">1</SUP>Ist ein Antrag nach § 39 Absatz 3 Satz 1 oder § 39e Absatz 8 nicht gestellt, hat der Arbeitgeber die Lohnsteuer nach Steuerklasse VI zu ermitteln. <SUP class="Rec">2</SUP>Legt der Arbeitnehmer binnen sechs Wochen nach Eintritt in das Dienstverhältnis oder nach Beginn des Kalenderjahres eine Bescheinigung für den Lohnsteuerabzug vor, ist Absatz 1 Satz 4 und 5 sinngemäß anzuwenden.</P><P>(3) <SUP class="Rec">1</SUP>In den Fällen des § 38 Absatz 3a Satz 1 kann der Dritte die Lohnsteuer für einen sonstigen Bezug mit 20 Prozent unabhängig von den Lohnsteuerabzugsmerkmalen des Arbeitnehmers ermitteln, wenn der maßgebende Jahresarbeitslohn nach § 39b Absatz 3 zuzüglich des sonstigen Bezugs 10 000 Euro nicht übersteigt. <SUP class="Rec">2</SUP>Bei der Feststellung des maßgebenden Jahresarbeitslohns sind nur die Lohnzahlungen des Dritten zu berücksichtigen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 39c Abs. 3 Satz 1** (Lohnsteuer für einen sonstigen Bezug mit 20 Prozent durch den Dritten). The rule (`In den Fällen des § 38 Absatz 3a Satz 1 kann der Dritte die Lohnsteuer für einen sonstigen Bezug mit 20 Prozent … ermitteln, wenn … 10 000 Euro nicht übersteigt.`) has two conditions: the case of § 38 Absatz 3a Satz 1 and the amount limit of 10 000 Euro. The amount is given in cents (`EUR_CENTS`), so the limit is 1000000 cents.

Out of scope: Abs. 1 and Abs. 2 (Steuerklasse VI, Identifikationsnummer, Antrag, Bescheinigung), and Abs. 3 Satz 2 (`Bei der Feststellung des maßgebenden Jahresarbeitslohns sind nur die Lohnzahlungen des Dritten zu berücksichtigen.`). Satz 2 governs how the amount is determined and is not modelled; the input is the amount already determined under § 39b Absatz 3 plus the sonstiger Bezug. The 20 Prozent rate is the consequence and is not an input.

| Element id | Kind | Words of the slice | Lean parameter |
|---|---|---|---|
| `fall_38_abs3a_satz1` (trigger) | BOOL | `In den Fällen des § 38 Absatz 3a Satz 1` | `fall38Abs3aSatz1` |
| `jahresarbeitslohn_plus_bezug_cents` | EUR_CENTS (0 to 100000000) | `der maßgebende Jahresarbeitslohn nach § 39b Absatz 3 zuzüglich des sonstigen Bezugs 10 000 Euro nicht übersteigt` | `jahresarbeitslohnPlusBezugCents` |

The statute does not state the element `fall_38_abs3a_satz1` further; its content is defined in § 38 Absatz 3a, which is outside this slice and not quoted here.

## Verdict rule

- **`Holds`:** the trigger holds and `jahresarbeitslohn_plus_bezug_cents` is less than or equal to 1000000 (`holds` = `all` of the trigger and `le(jahresarbeitslohn_plus_bezug_cents, 1000000)`).
- **`Negated`:** the trigger holds but the amount is above 1000000 cents.
- **`Silent`:** the trigger fails. § 39c Abs. 3 Satz 1 is not engaged.

Boundary: 1000000 cents (10 000 Euro) is `Holds`; 1000001 cents is `Negated`.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS39c`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case at 1000000 cents (`Holds`) versus 1000001 cents (`Negated`). Only the amount differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and an amount not above 1000000 cents.
- `silent_requires_no_case`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same two core fields: `seats/dritter.json` (Dritter, who pays the sonstiger Bezug) and `seats/finanzbehoerde.json` (Finanzbehörde). `tests/mirror_cases.json` holds six cases: two `Holds` (below and at the threshold), two `Negated` (one cent over, and far over), and two `Silent` (trigger absent). The isolated flip of the trigger from the `Holds` vector gives `Silent` (case C5). The isolated flip of the amount from the `Holds` vector gives `Negated` (case C3).

## Scope and limits

The verdict only states whether the conditions of § 39c Abs. 3 Satz 1 are met for the input facts. It does not model the determination of the annual wage under § 39b Absatz 3, the restriction in Satz 2 to the third party's payments, the content of § 38 Absatz 3a, or the Lohnsteuer computation itself.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
