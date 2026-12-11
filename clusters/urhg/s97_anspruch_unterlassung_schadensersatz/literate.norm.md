# UrhG § 97 — Anspruch auf Unterlassung und Schadensersatz

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(urhg, § 97, 298688, 299830, 50f77a2baa181d3cb9c4c17ba2a18f8ebe0757a13058f69b77fd4ef1cde08455) -->
```xml-slice
<Content><P>(1) Wer das Urheberrecht oder ein anderes nach diesem Gesetz geschütztes Recht widerrechtlich verletzt, kann von dem Verletzten auf Beseitigung der Beeinträchtigung, bei Wiederholungsgefahr auf Unterlassung in Anspruch genommen werden. Der Anspruch auf Unterlassung besteht auch dann, wenn eine Zuwiderhandlung erstmalig droht.</P><P>(2) Wer die Handlung vorsätzlich oder fahrlässig vornimmt, ist dem Verletzten zum Ersatz des daraus entstehenden Schadens verpflichtet. Bei der Bemessung des Schadensersatzes kann auch der Gewinn, den der Verletzer durch die Verletzung des Rechts erzielt hat, berücksichtigt werden. Der Schadensersatzanspruch kann auch auf der Grundlage des Betrages berechnet werden, den der Verletzer als angemessene Vergütung hätte entrichten müssen, wenn er die Erlaubnis zur Nutzung des verletzten Rechts eingeholt hätte. Urheber, Verfasser wissenschaftlicher Ausgaben (§ 70), Lichtbildner (§ 72) und ausübende Künstler (§ 73) können auch wegen des Schadens, der nicht Vermögensschaden ist, eine Entschädigung in Geld verlangen, wenn und soweit dies der Billigkeit entspricht.</P></Content>
```

## Tatbestand → elements

This cluster models **§ 97 Abs. 1 Satz 1 und 2** (the Unterlassung limb only). The Beseitigung alternative in Abs. 1 Satz 1, all of Abs. 2 (Verschulden, Schadensersatz, Gewinn, Lizenzanalogie, Entschädigung in Geld) are out of scope and are not encoded.

Four Boolean conditions. No integer element is used, because the modelled text states no number.

| Element id | Statutory words in the slice (Abs. 1) | Role |
|---|---|---|
| `unlawful_infringement` | „Wer das Urheberrecht oder ein anderes nach diesem Gesetz geschütztes Recht widerrechtlich verletzt" | trigger (E1) |
| `injured_party_claimant` | „kann von dem Verletzten … in Anspruch genommen werden" (the claimant is the injured party) | condition (E2) |
| `repetition_danger` | „bei Wiederholungsgefahr auf Unterlassung" | alternative (E3) |
| `first_threatened_infringement` | „Der Anspruch auf Unterlassung besteht auch dann, wenn eine Zuwiderhandlung erstmalig droht" | alternative (E4) |

**Verdict rule** (matches `manifest.json` `tatbestand` and `export.lean`):
- `Silent`: `unlawful_infringement` is false (trigger; § 97 Abs. 1 not engaged).
- `Holds`: `unlawful_infringement` and `injured_party_claimant` and (`repetition_danger` or `first_threatened_infringement`).
- `Negated`: otherwise.

The consequence words („in Anspruch genommen werden", „besteht") are not elements. `Holds` means the condition set of the Unterlassung limb is met.

**Witnesses** (`core.lean`, decided by kernel evaluation): `silent_witness`, `negated_witness`, `holds_witness`, `boundary_witness` (flipping `repetition_danger` from Holds to Negated), `holds_requires_each_element`, `silent_requires_no_infringement`. `export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

**Tests** (`tests/mirror_cases.json`): C1 and C2 Holds per danger alternative, C3 Holds with both alternatives, C4 isolated trigger flip (Silent), C5 isolated `injured_party_claimant` flip (Negated), C6 isolated flip of the danger alternatives (Negated). The isolated flips of `repetition_danger` (from C1) and `first_threatened_infringement` (from C2) produce the same input vector, so one case C6 covers both and no vector is duplicated. C7 is the all-false Silent vector.

**Opposing seats:** `seats/klaeger.json` (Kläger, the injured party) and `seats/beklagter.json` (Beklagter, the alleged infringer). Each maps all four core fields, one question per element and per danger alternative.

**Doctrinal notes:** the boundary between Wiederholungsgefahr and erstmalig drohende Zuwiderhandlung is not decided here. Both are Boolean inputs. No `registers/forks.json` entry is made.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
