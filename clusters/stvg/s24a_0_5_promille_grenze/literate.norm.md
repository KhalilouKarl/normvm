# StVG § 24a — 0,5 Promille-Grenze, Tetrahydrocannabinol-Grenzwert

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stvg, § 24a, 186961, 189147, 9a48cadb30ae28793d7f0658422bedaeba03788517a90807d23977439c51e7c2) -->
```xml-slice
<Content><P>(1) Ordnungswidrig handelt, wer vorsätzlich oder fahrlässig im Straßenverkehr ein Kraftfahrzeug führt, obwohl er 0,25 mg/l oder mehr Alkohol in der Atemluft oder 0,5 Promille oder mehr Alkohol im Blut oder eine Alkoholmenge im Körper hat, die zu einer solchen Atem- oder Blutalkoholkonzentration führt.</P><P>(1a) Ordnungswidrig handelt, wer vorsätzlich oder fahrlässig im Straßenverkehr ein Kraftfahrzeug führt, obwohl er 3,5 ng/ml oder mehr Tetrahydrocannabinol im Blutserum hat.</P><P>(2) Ordnungswidrig handelt, wer vorsätzlich oder fahrlässig unter der Wirkung eines in der Anlage zu dieser Vorschrift genannten berauschenden Mittels im Straßenverkehr ein Kraftfahrzeug führt. Eine solche Wirkung liegt vor, wenn eine in dieser Anlage genannte Substanz im Blutserum nachgewiesen wird.</P><P>(2a) Ordnungswidrig handelt, wer vorsätzlich oder fahrlässig eine in Absatz 1a genannte Handlung begeht und <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">ein alkoholisches Getränk zu sich nimmt oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Fahrt antritt, obwohl er unter der Wirkung eines alkoholischen Getränks steht.</LA></DD></DL></P><P>(3) Die Ordnungswidrigkeit kann in den Fällen der Absätze 1, 1a und 2 Satz 1 mit einer Geldbuße bis zu dreitausend Euro und in den Fällen des Absatzes 2a mit einer Geldbuße bis zu fünftausend Euro geahndet werden.</P><P>(4) Die Absätze 1a, 2 Satz 1 und Absatz 2a sind nicht anzuwenden, wenn eine dort oder in der Anlage zu dieser Vorschrift genannte Substanz aus der bestimmungsgemäßen Einnahme eines für einen konkreten Krankheitsfall verschriebenen Arzneimittels herrührt.</P><P>(5) Das Bundesministerium für Verkehr wird ermächtigt, durch Rechtsverordnung im Einvernehmen mit dem Bundesministerium für Gesundheit und dem Bundesministerium der Justiz und für Verbraucherschutz mit Zustimmung des Bundesrates die Liste der berauschenden Mittel und Substanzen in der Anlage zu dieser Vorschrift zu ändern oder zu ergänzen, wenn dies nach wissenschaftlicher Erkenntnis im Hinblick auf die Sicherheit des Straßenverkehrs erforderlich ist.</P></Content>
```

## Modelled subsection

Modelled: `§ 24a Abs. 1a` (Tetrahydrocannabinol-Grenzwert, 3,5 ng/ml im Blutserum). The other subsections are out of scope: `Abs. 1` (0,25 mg/l Atemluft, 0,5 Promille Blut), `Abs. 2` and `Abs. 2 Satz 1` (berauschende Mittel nach der Anlage), `Abs. 2a` (alkoholisches Getränk), `Abs. 3` (Geldbuße), `Abs. 4` (Ausnahme bei verschriebenem Arzneimittel) and `Abs. 5` (Verordnungsermächtigung). Abs. 4 in particular is not modelled, so a `Holds` verdict here does not test the Arzneimittel exception.

## Tatbestand → elements

| Element id | Statutory words (from the slice) | Kind | Role |
|---|---|---|---|
| `drives_motor_vehicle_in_road_traffic` (E1) | "im Straßenverkehr ein Kraftfahrzeug führt" | BOOL | trigger |
| `acts_intentionally_or_negligently` (E2) | "vorsätzlich oder fahrlässig" | BOOL | condition |
| `thc_in_blood_serum_at_least_3_5_ng_ml` (E3) | "3,5 ng/ml oder mehr Tetrahydrocannabinol im Blutserum hat" | BOOL | condition |

The consequence "Ordnungswidrig handelt" is not an element. `Holds` means that the consequence applies under the modelled condition.

E3 is a numeric threshold stated in the slice. The manifest kinds available to the protocol (`EUR_CENTS`, `BPS`, `DAYS`, `ISO_DATE`, `ENUM`) do not carry a concentration in ng/ml, so E3 is modelled as a BOOL that states whether the threshold is reached. The threshold boundary is tested by flipping E3 alone from the `Holds` vector (case C4).

## Verdict rule

- `Silent`: E1 is false. No motor vehicle is driven in road traffic, so § 24a Abs. 1a is not engaged.
- `Holds`: E1, E2 and E3 are all true.
- `Negated`: E1 is true and at least one of E2 or E3 is false.

Trigger: `drives_motor_vehicle_in_road_traffic`. Holds: `all` of the three elements.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: two conditions met and E3 missing (`Negated`) versus all three met (`Holds`), with the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_driving` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

Test fixtures in `tests/mirror_cases.json`: six cases. C1 is the `Holds` vector. C2 flips the trigger (`Silent`). C3 and C4 flip E2 and E3 alone (`Negated`). C5 is the all-absent `Silent` vector. C6 is a further `Negated` vector.

## Opposing seats

`seats/behoerde.json` (enforcement authority) and `seats/fahrzeugfuehrer.json` (driver) map the same three core fields. Each E2 question names both alternatives of "vorsätzlich oder fahrlässig".

## Scope and context

No fields for the Arzneimittel exception (Abs. 4), the substance list in the Anlage (Abs. 2), or the Geldbuße (Abs. 3) are modelled. The verdict does not decide whether a fine is imposed.

## Contested doctrine (*Streitstand*)

None recorded for this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
