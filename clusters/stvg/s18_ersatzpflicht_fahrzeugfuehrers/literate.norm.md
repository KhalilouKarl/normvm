# StVG § 18 — Ersatzpflicht des Fahrzeugführers

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stvg, § 18, 168506, 169196, 9a48cadb30ae28793d7f0658422bedaeba03788517a90807d23977439c51e7c2) -->
```xml-slice
<Content><P>(1) In den Fällen des § 7 Abs. 1 ist auch der Führer des Kraftfahrzeugs zum Ersatz des Schadens nach den Vorschriften der §§ 8 bis 15 verpflichtet. Die Ersatzpflicht ist ausgeschlossen, wenn der Schaden nicht durch ein Verschulden des Führers verursacht ist.</P><P>(2) Die Vorschrift des § 16 findet entsprechende Anwendung.</P><P>(3) Ist in den Fällen des § 17 auch der Führer eines Kraftfahrzeugs zum Ersatz des Schadens verpflichtet, so sind auf diese Verpflichtung in seinem Verhältnis zu den Haltern und Führern der anderen beteiligten Kraftfahrzeuge, zu dem Tierhalter oder Eisenbahnunternehmer die Vorschriften des § 17 entsprechend anzuwenden.</P></Content>
```

## Modelled subsection

Modelled: § 18 **Abs. 1** (Satz 1 Ersatzpflicht und Satz 2 Ausschluss). Out of scope: § 18 Abs. 2 (Verweis auf § 16) and § 18 Abs. 3 (Ausgleichsverhältnis nach § 17). The verdict below concerns Abs. 1 only.

## Tatbestand → elements

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `case_par7_abs1` | BOOL | „In den Fällen des § 7 Abs. 1" | trigger (E1) |
| `fuehrer_des_kraftfahrzeugs` | BOOL | „der Führer des Kraftfahrzeugs" | condition (E2) |
| `verschulden_des_fuehrers` | BOOL | „durch ein Verschulden des Führers verursacht" | condition (E3), the fault requirement of Satz 2 in positive form |

Satz 2 states that the Ersatzpflicht is excluded when the damage is not caused by fault of the driver. The element `verschulden_des_fuehrers` records the positive condition; its negation is the exclusion.

## Verdict rule

- **`Silent`:** E1 (`case_par7_abs1`) is false. § 18 Abs. 1 is not engaged.
- **`Holds`:** E1, E2 and E3 all hold. The consequence of Abs. 1 Satz 1 applies under the modelled conditions.
- **`Negated`:** E1 holds but E2 or E3 fails.

The verdict is computed by `section18Verdict` in `core.lean` and by `evalVerdict` in `export.lean`; both use the same logic as `manifest.json` `tatbestand.trigger` and `tatbestand.holds`.

## Verified witnesses

`core.lean`:
- `silent_witness`, `negated_witness`, `holds_witness`, decided by kernel evaluation.
- `boundary_witness`: the inputs `factsHolds` and `factsNoFault` differ only in `verschuldenDesFuehrers` and give `Holds` and `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Seats and tests

Two seats: `seats/geschaedigter.json` (injured party) and `seats/fahrzeugfuehrer.json` (driver). Both map the three core element ids. `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` and `Silent` base cases, plus one isolated flip per element from the `Holds` vector.

## Scope limits

- Only § 18 Abs. 1 is modelled. Abs. 2 and Abs. 3 are not encoded.
- The consequence (Ersatzpflicht) is not an input element. `Holds` means the consequence of Abs. 1 applies.
- The elements are Boolean facts supplied by the caller. The kernel does not decide whether a fault or a driver status is established.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
