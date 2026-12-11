# EStG § 39f — Faktorverfahren anstelle Steuerklassenkombination III/V

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 39f, 883977, 887234, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Bei Ehegatten, die in die Steuerklasse IV gehören (§ 38b Absatz 1 Satz 2 Nummer 4 erster Halbsatz), hat das Finanzamt auf Antrag beider Ehegatten nach § 39a anstelle der Steuerklassenkombination III/V (§ 38b Absatz 1 Satz 2 Nummer 5) als Lohnsteuerabzugsmerkmal jeweils die Steuerklasse IV in Verbindung mit einem Faktor zur Ermittlung der Lohnsteuer zu bilden, wenn der Faktor kleiner als 1 ist. <SUP class="Rec">2</SUP>Der Faktor ist Y : X und vom Finanzamt mit drei Nachkommastellen ohne Rundung zu berechnen. <SUP class="Rec">3</SUP>„Y“ ist die voraussichtliche Einkommensteuer für beide Ehegatten nach dem Splittingverfahren (§ 32a Absatz 5) unter Berücksichtigung der in § 39b Absatz 2 genannten Abzugsbeträge. <SUP class="Rec">4</SUP>„X“ ist die Summe der voraussichtlichen Lohnsteuer bei Anwendung der Steuerklasse IV für jeden Ehegatten. <SUP class="Rec">5</SUP>Maßgeblich sind die Steuerbeträge des Kalenderjahres, für das der Faktor erstmals gelten soll.<SUP class="Rec">6</SUP>In die Bemessungsgrundlage für Y werden jeweils neben den Jahresarbeitslöhnen der ersten Dienstverhältnisse zusätzlich nur Beträge einbezogen, die nach § 39a Absatz 1 Satz 1 Nummer 1 bis 6 als Freibetrag ermittelt und als Lohnsteuerabzugsmerkmal gebildet werden könnten; Freibeträge werden neben dem Faktor nicht als Lohnsteuerabzugsmerkmal gebildet. <SUP class="Rec">7</SUP>In den Fällen des § 39a Absatz 1 Satz 1 Nummer 7 sind bei der Ermittlung von Y und X die Hinzurechnungsbeträge zu berücksichtigen; die Hinzurechnungsbeträge sind zusätzlich als Lohnsteuerabzugsmerkmal für das erste Dienstverhältnis zu bilden. <SUP class="Rec">8</SUP>Arbeitslöhne aus zweiten und weiteren Dienstverhältnissen (Steuerklasse VI) sind im Faktorverfahren nicht zu berücksichtigen. <SUP class="Rec">9</SUP>Der nach Satz 1 gebildete Faktor gilt bis zum Ablauf des Kalenderjahres, das auf das Kalenderjahr folgt, in dem der Faktor erstmals gilt oder zuletzt geändert worden ist. <SUP class="Rec">10</SUP>Die Ehegatten können eine Änderung des Faktors beantragen, wenn sich die für die Ermittlung des Faktors maßgeblichen Jahresarbeitslöhne im Sinne des Satzes 6 ändern. <SUP class="Rec">11</SUP>Besteht eine Anzeigepflicht nach § 39a Absatz 1 Satz 5 oder wird eine Änderung des Freibetrags nach § 39a Absatz 1 Satz 4 beantragt, gilt die Anzeige oder der Antrag auf Änderung des Freibetrags zugleich als Antrag auf Anpassung des Faktors.</P><P>(2) Für die Einbehaltung der Lohnsteuer vom Arbeitslohn hat der Arbeitgeber Steuerklasse IV und den Faktor anzuwenden.</P><P>(3) <SUP class="Rec">1</SUP>§ 39 Absatz 6 Satz 3 und 5 gilt mit der Maßgabe, dass die Änderungen nach Absatz 1 Satz 10 und 11 keine Änderungen im Sinne des § 39 Absatz 6 Satz 3 sind. <SUP class="Rec">2</SUP>§ 39a ist anzuwenden mit der Maßgabe, dass ein Antrag nach amtlich vorgeschriebenem Vordruck (§ 39a Absatz 2) nur erforderlich ist, wenn bei der Faktorermittlung zugleich Beträge nach § 39a Absatz 1 Satz 1 Nummer 1 bis 6 berücksichtigt werden sollen.</P><P>(4) Das Faktorverfahren ist im Programmablaufplan für die maschinelle Berechnung der Lohnsteuer (§ 39b Absatz 6) zu berücksichtigen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 39f Abs. 1** (Faktorverfahren für Ehegatten in Steuerklasse IV). Sentence 1 carries the conditions and the trigger. Sentence 2 defines the factor as `Y : X`. Sentences 3 and 4 define `Y` and `X`. Sentence 1 ends with `wenn der Faktor kleiner als 1 ist`, which is modelled as `Y < X`.

Out of scope: Abs. 1 Satz 5 to 11 (Gültigkeitsdauer, Änderungsantrag, Anzeigepflicht, Bemessungsgrundlage details of Satz 6 and 7, Satz 8 on Steuerklasse VI), Abs. 2 (Anwendung durch den Arbeitgeber), Abs. 3 (Verfahrensmaßgaben) and Abs. 4 (Programmablaufplan). Sentence 1 cross-references (§ 38b, § 39a, § 32a Absatz 5, § 39b Absatz 2) are not modelled; the amounts `Y` and `X` are taken as given inputs.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `steuerklasse_iv_ehegatten` (trigger) | BOOL | `Bei Ehegatten, die in die Steuerklasse IV gehören` | `steuerklasseIvEhegatten` |
| `antrag_beider_ehegatten` | BOOL | `auf Antrag beider Ehegatten` | `antragBeiderEhegatten` |
| `y_einkommensteuer_cents` | EUR_CENTS | `„Y“ ist die voraussichtliche Einkommensteuer für beide Ehegatten nach dem Splittingverfahren` (Satz 3) | `yEinkommensteuerCents` (Int, cents) |
| `x_lohnsteuer_summe_cents` | EUR_CENTS | `„X“ ist die Summe der voraussichtlichen Lohnsteuer bei Anwendung der Steuerklasse IV für jeden Ehegatten` (Satz 4) | `xLohnsteuerSummeCents` (Int, cents) |

The statutory thresholds are not numbers: the slice states `kleiner als 1` for the factor, which is modelled as the integer comparison `Y < X` (the factor `Y : X` is below 1 exactly when `Y < X` for a positive `X`). The consequence (`hat das Finanzamt ... als Lohnsteuerabzugsmerkmal ... zu bilden`) and the factor value itself are not input elements. The factor is computed by the tax office (Satz 2) and is not an input.

## Verdict rule

- **`Holds`:** the trigger holds, `antrag_beider_ehegatten` holds, and `y_einkommensteuer_cents < x_lohnsteuer_summe_cents` (`holds` = `all` of the trigger, the application and `lt(Y, X)`).
- **`Negated`:** the trigger holds but the application of both spouses is missing or `Y` is not strictly below `X`. Example: `Negated` with `Y = X` (`factsEqualX`).
- **`Silent`:** the trigger fails. The couple is not in Steuerklasse IV, so § 39f Abs. 1 is not engaged.

Open point: the text defines the factor as `Y : X` without stating that `X` is positive. For `X = 0` the factor is not defined. The model returns `Negated` in that case, because `Y` is restricted to non-negative cents, so `Y < 0` cannot hold. This is not decided by the slice; it is recorded here as an unresolved point.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS39f`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `Y` one cent below `X` gives `Holds` (`factsBelowX`); `Y` equal to `X` gives `Negated` (`factsEqualX`). Only `Y` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the application of both spouses and `Y < X`.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/finanzamt.json` (Finanzamt) and `seats/ehegatte.json` (Ehegatte). `tests/mirror_cases.json` holds eight cases: `Holds` (base case and the one-cent boundary below `X`), `Negated` (`Y = X`, missing application, `X = Y`, multiple failures), and `Silent` (not in Steuerklasse IV, and the all-zero vector). The isolated flips from the `Holds` vector are: trigger flipped gives `Silent`, application flipped gives `Negated`, `Y` raised to `X` gives `Negated`, `X` lowered to `Y` gives `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met for the input amounts. It does not compute `Y` or `X` from income data, does not model the Bemessungsgrundlage rules of Satz 6 and 7, and does not model the procedural consequences of the factor.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
