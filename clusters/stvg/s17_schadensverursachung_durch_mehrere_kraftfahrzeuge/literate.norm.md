# StVG § 17 — Schadensverursachung durch mehrere Kraftfahrzeuge

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stvg, § 17, 166871, 168243, 9a48cadb30ae28793d7f0658422bedaeba03788517a90807d23977439c51e7c2) -->
```xml-slice
<Content><P>(1) Wird ein Schaden durch mehrere Kraftfahrzeuge verursacht und sind die beteiligten Fahrzeughalter einem Dritten kraft Gesetzes zum Ersatz des Schadens verpflichtet, so hängt im Verhältnis der Fahrzeughalter zueinander die Verpflichtung zum Ersatz sowie der Umfang des zu leistenden Ersatzes von den Umständen, insbesondere davon ab, inwieweit der Schaden vorwiegend von dem einen oder dem anderen Teil verursacht worden ist.</P><P>(2) Wenn der Schaden einem der beteiligten Fahrzeughalter entstanden ist, gilt Absatz 1 auch für die Haftung der Fahrzeughalter untereinander.</P><P>(3) Die Verpflichtung zum Ersatz nach den Absätzen 1 und 2 ist ausgeschlossen, wenn der Unfall durch ein unabwendbares Ereignis verursacht wird, das weder auf einem Fehler in der Beschaffenheit des Kraftfahrzeugs noch auf einem Versagen seiner Vorrichtungen beruht. Als unabwendbar gilt ein Ereignis nur dann, wenn sowohl der Halter als auch der Führer des Kraftfahrzeugs jede nach den Umständen des Falles gebotene Sorgfalt beobachtet hat. Der Ausschluss gilt auch für die Ersatzpflicht gegenüber dem Eigentümer eines Kraftfahrzeugs, der nicht Halter ist.</P><P>(4) Die Vorschriften der Absätze 1 bis 3 sind entsprechend anzuwenden, wenn der Schaden durch ein Kraftfahrzeug und ein Tier oder durch ein Kraftfahrzeug und eine Eisenbahn verursacht wird.</P></Content>
```

## Modelled subsection

Modelled: **Absatz 3** (unabwendbares Ereignis). Absatz 3 is the subsection with the most separate conditions and a clear consequence-free test: whether the exclusion condition set is met.

Absätze 1 und 2 enter only as the trigger: the trigger encodes the precondition that Absatz 3 refers to ("die Verpflichtung zum Ersatz nach den Absätzen 1 und 2"). The division rule in Absatz 1 (Verhältnis der Fahrzeughalter zueinander, Umfang des Ersatzes) is not modelled.

Out of scope: Absatz 1 division rule, Absatz 2 (Schaden an einem beteiligten Halter), Absatz 3 Satz 3 (Ersatzpflicht gegenüber dem Eigentümer, der nicht Halter ist), and Absatz 4 (Kraftfahrzeug und Tier oder Eisenbahn).

## Tatbestand → elements

| Element id | Kind | Statute words (verbatim fragments) | Role |
|---|---|---|---|
| `multi_vehicle_damage` (E1) | BOOL | "Wird ein Schaden durch mehrere Kraftfahrzeuge verursacht" | trigger |
| `holders_liable_to_third_party` (E2) | BOOL | "die beteiligten Fahrzeughalter einem Dritten kraft Gesetzes zum Ersatz des Schadens verpflichtet" | trigger |
| `unavoidable_event` (E3) | BOOL | "wenn der Unfall durch ein unabwendbares Ereignis verursacht wird" | holds |
| `not_vehicle_defect_based` (E4) | BOOL | "das weder auf einem Fehler in der Beschaffenheit des Kraftfahrzeugs noch auf einem Versagen seiner Vorrichtungen beruht" | holds |
| `due_care_observed_both` (E5) | BOOL | "sowohl der Halter als auch der Führer des Kraftfahrzeugs jede nach den Umständen des Falles gebotene Sorgfalt beobachtet hat" | holds |

No element is an integer: the slice states no number, period or amount for Absatz 3.

The consequence of Absatz 3 ("ist ausgeschlossen") is not an element. `Holds` means that the exclusion applies.

## Verdict rule

- **`Silent`:** trigger false, that is E1 or E2 fails. The Verpflichtung of Absätze 1 und 2 is not engaged, so Absatz 3 has nothing to exclude.
- **`Holds`:** trigger true and E3, E4 and E5 all hold. The Verpflichtung to Ersatz is excluded.
- **`Negated`:** trigger true and at least one of E3, E4, E5 fails. The exclusion does not apply.

Manifest: `trigger` = all(E1, E2); `holds` = all(E3, E4, E5).

## Witnesses (core.lean, export.lean)

- `silent_witness`: E1 false (no damage by several vehicles).
- `negated_witness`: E3 false, trigger true (accident not an unavoidable event).
- `holds_witness`: all five true.
- `boundary_witness`: `factsHolds` and `factsNotUnavoidable` differ only in E3; the verdict flips from Holds to Negated.
- `holds_requires_exclusion_elements` and `silent_requires_no_trigger` as general lemmas.

`export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Seats

Two opposing seats map onto the same five core fields:

- `seats/klaeger.json`: anspruchstellender Fahrzeughalter (Kläger).
- `seats/beklagter.json`: ersatzpflichtiger Fahrzeughalter (Beklagter).

Each seat question covers every statutory alternative of its element. E4 asks both alternatives ("Fehler in der Beschaffenheit" and "Versagen seiner Vorrichtungen"). E5 asks both Halter and Führer.

## Tests

`tests/mirror_cases.json` holds eight cases: three base cases (Holds, Silent, Negated with two failures) and one isolated boundary case per element, each flipping one element of the Holds vector. Input vectors are pairwise distinct.

## Open points

- Domain chosen: `transport_health_misc`. The statute is traffic liability law, which could also fit `civil_commercial`. Flagged for review.
- Whether the Absatz 3 exclusion also covers the Ersatzpflicht from a case of Absatz 2 (damage to a holder) is not modelled: the trigger uses the Absatz 1 precondition only.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
