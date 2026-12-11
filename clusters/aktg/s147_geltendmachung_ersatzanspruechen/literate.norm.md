# AktG § 147 — Geltendmachung von Ersatzansprüchen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 147, 352237, 353831, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Ersatzansprüche der Gesellschaft aus der Gründung gegen die nach den §§ 46 bis 48, 53 verpflichteten Personen oder aus der Geschäftsführung gegen die Mitglieder des Vorstands und des Aufsichtsrats oder aus § 117 müssen geltend gemacht werden, wenn es die Hauptversammlung mit einfacher Stimmenmehrheit beschließt. Der Ersatzanspruch soll binnen sechs Monaten seit dem Tage der Hauptversammlung geltend gemacht werden.</P><P>(2) Zur Geltendmachung des Ersatzanspruchs kann die Hauptversammlung besondere Vertreter bestellen. Das Gericht (§ 14) hat auf Antrag von Aktionären, deren Anteile zusammen den zehnten Teil des Grundkapitals oder den anteiligen Betrag von einer Million Euro erreichen, als Vertreter der Gesellschaft zur Geltendmachung des Ersatzanspruchs andere als die nach den §§ 78, 112 oder nach Satz 1 zur Vertretung der Gesellschaft berufenen Personen zu bestellen, wenn ihm dies für eine gehörige Geltendmachung zweckmäßig erscheint. Gibt das Gericht dem Antrag statt, so trägt die Gesellschaft die Gerichtskosten. Gegen die Entscheidung ist die Beschwerde zulässig. Die gerichtlich bestellten Vertreter können von der Gesellschaft den Ersatz angemessener barer Auslagen und eine Vergütung für ihre Tätigkeit verlangen. Die Auslagen und die Vergütung setzt das Gericht fest. Gegen die Entscheidung ist die Beschwerde zulässig; die Rechtsbeschwerde ist ausgeschlossen. Aus der rechtskräftigen Entscheidung findet die Zwangsvollstreckung nach der Zivilprozeßordnung statt.</P><P>(3) (weggefallen)</P><P>(4) (weggefallen)</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 147 Abs. 2 Satz 2** (Bestellung eines Vertreters zur Geltendmachung des Ersatzanspruchs durch das Gericht auf Antrag von Aktionären). The norm's conditions are: `Das Gericht (§ 14) hat auf Antrag von Aktionären, deren Anteile zusammen den zehnten Teil des Grundkapitals oder den anteiligen Betrag von einer Million Euro erreichen, … zu bestellen, wenn ihm dies für eine gehörige Geltendmachung zweckmäßig erscheint.` The appointment itself (`als Vertreter … zu bestellen`) is the consequence and is not an input element.

Out of scope: Abs. 1 (Pflicht zur Geltendmachung durch Hauptversammlungsbeschluss und Sechsmonatsfrist), Abs. 2 Satz 1 (Bestellung durch die Hauptversammlung), Abs. 2 Satz 3 to 7 (Gerichtskosten, Auslagen, Vergütung, Beschwerde, Rechtsbeschwerde, Zwangsvollstreckung), and Abs. 3 and 4, which are marked `(weggefallen)`. The cross-referenced sections (`§ 14`, `§§ 46 bis 48, 53`, `§ 117`, `§§ 78, 112`) are not modelled.

| Element id | Kind | Words of the slice | Lean argument |
|---|---|---|---|
| `application_by_shareholders` (trigger) | BOOL | `auf Antrag von Aktionären` | `applicationByShareholders` |
| `shareholding_bps` | BPS (0 to 10000) | `Anteile zusammen den zehnten Teil des Grundkapitals` (threshold 1000 basis points, which is one tenth) | `shareholdingBps` |
| `shareholding_nominal_cents` | EUR_CENTS (0 to 10000000000) | `oder den anteiligen Betrag von einer Million Euro` (threshold 100000000 cents) | `shareholdingNominalCents` |
| `appointment_expedient` | BOOL | `wenn ihm dies für eine gehörige Geltendmachung zweckmäßig erscheint` | `appointmentExpedient` |

Both integer thresholds are read from the slice. The tenth of the share capital is expressed as 1000 of 10000 basis points, and the million euro as 100000000 euro cents. The `oder` is modelled as `any` over the two integer comparisons, so the rule holds when either alternative is reached. The threshold elements are BPS and EUR_CENTS because the first is a share of the capital and the second is a nominal amount in euro.

## Verdict rule

- **`Holds`:** the trigger holds, at least one of the two thresholds is reached (`shareholding_bps >= 1000` or `shareholding_nominal_cents >= 100000000`), and `appointment_expedient` holds.
- **`Negated`:** the trigger holds but no threshold is reached, or the appointment is not considered expedient. Example: `Negated` with `appointment_expedient` false.
- **`Silent`:** the trigger fails. No application by shareholders is made, so Satz 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS147`):
- `silent_witness`, `negated_witness`, `holds_witness`, `holds_nominal_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application with the holding at 1000 basis points (`Holds`) versus 999 basis points (`Negated`). Only `shareholding_bps` differs.
- `holds_requires_application` and `holds_requires_threshold`: `Holds` forces the application by shareholders and one of the two thresholds.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller_aktionaere.json` (applicant shareholders) and `seats/gesellschaft.json` (the company). Each seat asks about both threshold alternatives separately (one tenth of the capital and the one million euro nominal amount). `tests/mirror_cases.json` holds eight cases: two `Holds` vectors (one per alternative), `Silent` with the trigger flipped and with all inputs zero, `Negated` for the flipped expedience element, for each threshold boundary (999 basis points and 99999999 cents), and for both thresholds missed.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 2 are met in the input facts. It does not model how the shareholdings are established, whether the court takes the application, the costs of the proceedings, or the remuneration of the appointed representative.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
