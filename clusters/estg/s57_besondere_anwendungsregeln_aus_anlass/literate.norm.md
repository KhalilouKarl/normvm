# EStG § 57 — Besondere Anwendungsregeln aus Anlass der Herstellung der Einheit Deutschlands

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 57, 1321650, 1323181, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) Die §§ 7c, 7f, 7g, 7k und 10e dieses Gesetzes, die §§ 76, 78, 82a und 82f der Einkommensteuer-Durchführungsverordnung sowie die §§ 7 und 12 Absatz 3 des Schutzbaugesetzes sind auf Tatbestände anzuwenden, die in dem in Artikel 3 des Einigungsvertrages genannten Gebiet nach dem 31. Dezember 1990 verwirklicht worden sind.</P><P>(2) Die §§ 7b und 7d dieses Gesetzes sowie die §§ 81, 82d, 82g und 82i der Einkommensteuer-Durchführungsverordnung sind nicht auf Tatbestände anzuwenden, die in dem in Artikel 3 des Einigungsvertrages genannten Gebiet verwirklicht worden sind.</P><P>(3) (weggefallen)</P><P>(4) <SUP class="Rec">1</SUP>§ 10d Absatz 1 ist mit der Maßgabe anzuwenden, dass der Sonderausgabenabzug erstmals von dem für die zweite Hälfte des Veranlagungszeitraums 1990 ermittelten Gesamtbetrag der Einkünfte vorzunehmen ist. <SUP class="Rec">2</SUP>§ 10d Absatz 2 und 3 ist auch für Verluste anzuwenden, die in dem in Artikel 3 des Einigungsvertrages genannten Gebiet im Veranlagungszeitraum 1990 entstanden sind.</P><P>(5) § 22 Nummer 4 ist auf vergleichbare Bezüge anzuwenden, die auf Grund des Gesetzes über Rechtsverhältnisse der Abgeordneten der Volkskammer der Deutschen Demokratischen Republik vom 31. Mai 1990 (GBl. I Nr. 30 S. 274) gezahlt worden sind.</P><P>(6) § 34f Absatz 3 Satz 3 ist erstmals auf die in dem in Artikel 3 des Einigungsvertrags genannten Gebiet für die zweite Hälfte des Veranlagungszeitraums 1990 festgesetzte Einkommensteuer anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 57 Abs. 1**. It states that the listed provisions (`§§ 7c, 7f, 7g, 7k und 10e dieses Gesetzes`, `§§ 76, 78, 82a und 82f der Einkommensteuer-Durchführungsverordnung`, `§§ 7 und 12 Absatz 3 des Schutzbaugesetzes`) `sind auf Tatbestände anzuwenden, die in dem in Artikel 3 des Einigungsvertrages genannten Gebiet nach dem 31. Dezember 1990 verwirklicht worden sind`. The rule has three conditions: the provision belongs to the listed group (trigger), the territorial condition, and the time condition.

Out of scope: Abs. 2 (exclusion of §§ 7b, 7d and of §§ 81, 82d, 82g, 82i), Abs. 3 (`weggefallen`), Abs. 4 (Maßgabe for § 10d and losses of 1990), Abs. 5 (§ 22 Nummer 4 and the Volkskammer remuneration), Abs. 6 (first application of § 34f Absatz 3 Satz 3). Their content is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `concerns_listed_provision` (trigger) | BOOL | `Die §§ 7c, 7f, 7g, 7k und 10e dieses Gesetzes, die §§ 76, 78, 82a und 82f der Einkommensteuer-Durchführungsverordnung sowie die §§ 7 und 12 Absatz 3 des Schutzbaugesetzes` (one alternative group, one element) | `concernsListedProvision` |
| `realized_in_gebiet` | BOOL | `in dem in Artikel 3 des Einigungsvertrages genannten Gebiet` ... `verwirklicht worden sind` | `realizedInGebiet` |
| `realized_date` | ISO_DATE (YYYYMMDD, min 19000101, max 29991231) | `nach dem 31. Dezember 1990` ... `verwirklicht worden sind` | `realizedDate` |

No amount, rate or day count is stated in Abs. 1, so no EUR_CENTS, BPS or DAYS element is used. The date threshold `31. Dezember 1990` is the only number taken from the slice, written as 19901231. The consequence (`anzuwenden`) is not an input element. `Holds` means that the listed provision applies to the Tatbestand.

## Verdict rule

- **`Holds`:** `concerns_listed_provision` holds, `realized_in_gebiet` holds, and `realized_date` is greater than 19901231 (`holds` = `all` of the first two and `gt(realized_date, 19901231)`).
- **`Negated`:** the trigger holds but the territorial condition fails or the date is not after 31 December 1990.
- **`Silent`:** the trigger fails. The provision concerned is not one of those listed in Abs. 1, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS57`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same listed provision and territory with the realization date 31 December 1990 (`Negated`) versus 1 January 1991 (`Holds`). Only `realizedDate` differs. The protocol sweep also checks the integer neighbours 19901230 and 19901232 of the literal 19901231.
- `holds_requires_all_elements`: `Holds` forces the trigger, the territorial condition and a date greater than 19901231.
- `silent_requires_unlisted`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtige.json` (Steuerpflichtige Person) and `seats/finanzamt.json` (Finanzamt). Each seat question for `concerns_listed_provision` names every alternative of the listed group (§§ 7c, 7f, 7g, 7k, 10e EStG; §§ 76, 78, 82a, 82f EStDV; §§ 7, 12 Absatz 3 SchutzbauG).

`tests/mirror_cases.json` holds nine cases: three base cases for `Holds`, `Negated` and `Silent`, two boundary cases at 31 December 1990 and 1 January 1991, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; territory and date flips give `Negated`).

## Scope and limits

The verdict states only whether the three conditions of Abs. 1 are met in the input facts. It does not decide which Tatbestand is realized in the area, when it is realized, or whether any of the listed provisions would otherwise apply. It does not model the other subsections of § 57, nor the content of the listed provisions. A split in the literature or the courts about the Abs. 1 conditions is not recorded here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
