# EStG § 64 — Zusammentreffen mehrerer Ansprüche

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 64, 1335002, 1336645, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) Für jedes Kind wird nur einem Berechtigten Kindergeld gezahlt.</P><P>(2) <SUP class="Rec">1</SUP>Bei mehreren Berechtigten wird das Kindergeld demjenigen gezahlt, der das Kind in seinen Haushalt aufgenommen hat. <SUP class="Rec">2</SUP>Ist ein Kind in den gemeinsamen Haushalt von Eltern, einem Elternteil und dessen Ehegatten, Pflegeeltern oder Großeltern aufgenommen worden, so bestimmen diese untereinander den Berechtigten. <SUP class="Rec">3</SUP>Wird eine Bestimmung nicht getroffen, so bestimmt das Familiengericht auf Antrag den Berechtigten. <SUP class="Rec">4</SUP>Den Antrag kann stellen, wer ein berechtigtes Interesse an der Zahlung des Kindergeldes hat. <SUP class="Rec">5</SUP>Lebt ein Kind im gemeinsamen Haushalt von Eltern und Großeltern, so wird das Kindergeld vorrangig einem Elternteil gezahlt; es wird an einen Großelternteil gezahlt, wenn der Elternteil gegenüber der zuständigen Stelle auf seinen Vorrang schriftlich verzichtet hat.</P><P>(3) <SUP class="Rec">1</SUP>Ist das Kind nicht in den Haushalt eines Berechtigten aufgenommen, so erhält das Kindergeld derjenige, der dem Kind eine Unterhaltsrente zahlt. <SUP class="Rec">2</SUP>Zahlen mehrere Berechtigte dem Kind Unterhaltsrenten, so erhält das Kindergeld derjenige, der dem Kind die höchste Unterhaltsrente zahlt. <SUP class="Rec">3</SUP>Werden gleich hohe Unterhaltsrenten gezahlt oder zahlt keiner der Berechtigten dem Kind Unterhalt, so bestimmen die Berechtigten untereinander, wer das Kindergeld erhalten soll. <SUP class="Rec">4</SUP>Wird eine Bestimmung nicht getroffen, so gilt Absatz 2 Satz 3 und 4 entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 64 Abs. 3 Satz 1 und 2** (Kindergeld bei Unterhaltsrenten, wenn das Kind nicht in den Haushalt eines Berechtigten aufgenommen ist). Sentence 1 supplies the trigger and the rule (`derjenige, der dem Kind eine Unterhaltsrente zahlt`). Sentence 2 (`die höchste Unterhaltsrente`) supplies the comparison with the other entitled persons. Sentence 3 (`gleich hohe Unterhaltsrenten` or no pension paid) is modelled only as the exclusion from the trigger, because it hands the decision to the entitled persons and is not a rule of Satz 1 or 2. Sentence 4 is a cross-reference to Abs. 2 Satz 3 and 4 and is not modelled.

Out of scope: Abs. 1 (`nur einem Berechtigten`, a restatement of the one-entitlement principle without an if-then rule), Abs. 2 (the household rule, the agreement among parents, the Familiengericht and the Großeltern priority; the household rule of Abs. 2 Satz 1 is a separate sinneinheit), the Abs. 3 Satz 3 procedure, and Abs. 3 Satz 4.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `child_outside_household` (trigger, part) | BOOL | `Ist das Kind nicht in den Haushalt eines Berechtigten aufgenommen` (Satz 1) | `childOutsideHousehold` |
| `own_rente_cents` | EUR_CENTS (0 to 100000000) | `derjenige, der dem Kind eine Unterhaltsrente zahlt` (Satz 1), amount of this person's pension, 0 if none | `ownRenteCents` |
| `highest_other_rente_cents` | EUR_CENTS (0 to 100000000) | `die höchste Unterhaltsrente` (Satz 2), highest pension paid by any other entitled person, 0 if none | `highestOtherRenteCents` |

The amounts are facts about the case, not thresholds from the slice; the slice states no euro amount. The consequence (`erhält das Kindergeld`) is not an input element. `Holds` means that this person is the one who receives the Kindergeld under this rule.

Trigger: `child_outside_household` AND NOT (`own_rente_cents` = `highest_other_rente_cents`). The second part excludes the equal-amount case of Satz 3, so that the trigger is false exactly when Satz 1 and 2 do not decide the matter. Holds: `own_rente_cents` > `highest_other_rente_cents`. With the trigger true the two amounts differ, so `>` is the same as the strict "höchste" comparison of Satz 2; a single payer (other amount 0) with a pension above 0 also holds, consistent with Satz 1.

## Verdict rule

- **`Holds`:** the trigger holds and `own_rente_cents` is strictly greater than `highest_other_rente_cents`.
- **`Negated`:** the trigger holds and `own_rente_cents` is strictly less than `highest_other_rente_cents`. Another entitled person pays the higher pension.
- **`Silent`:** the child is in an entitled person's household, or both amounts are equal (including both 0). Then Abs. 3 Satz 1 and 2 are not engaged and Satz 3 governs.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS64`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: this person's pension of 30000 against an other pension of 30000 is `Silent` (equal amounts); raising this person's pension by one cent to 30001 gives `Holds`. Only `own_rente_cents` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger part `child_outside_household` and a strictly higher own pension than the highest other pension.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/party_a.json` (Berechtigte Person A) and `seats/party_b.json` (Berechtigte Person B). Each seat asks for the own pension and the highest pension of the other entitled persons, in EUR cents. `tests/mirror_cases.json` holds eleven cases: `Holds` (base and sole payer), `Negated` (outbid, lower own pension, higher other pension, one cent below, only the other pays), `Silent` (child in household, equal amounts, nobody pays), and one isolated change per element from the `Holds` vector (child flip gives `Silent`, own pension lowered gives `Negated`, other pension raised gives `Negated`).

## Scope and limits

The verdict states only whether the comparison of Abs. 3 Satz 1 and 2 decides the Kindergeld recipient in the input facts. It does not model the household rule of Abs. 2, the agreement among persons under Abs. 2 Satz 2, the Familiengericht decision of Abs. 2 Satz 3, the equal-amount case of Abs. 3 Satz 3 (it appears only as `Silent`), or the entitlement itself under §§ 62 ff. EStG. The amount of the pensions is taken as a given fact and is not checked against the Unterhaltsrecht.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
