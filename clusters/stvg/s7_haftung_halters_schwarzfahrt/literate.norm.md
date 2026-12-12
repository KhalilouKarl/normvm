# StVG § 7 — Haftung des Halters, Schwarzfahrt

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stvg, § 7, 153503, 154365, 9a48cadb30ae28793d7f0658422bedaeba03788517a90807d23977439c51e7c2) -->
```xml-slice
<Content><P>(1) Wird bei dem Betrieb eines Kraftfahrzeugs ein Mensch getötet, der Körper oder die Gesundheit eines Menschen verletzt oder eine Sache beschädigt, so ist der Halter verpflichtet, dem Verletzten den daraus entstehenden Schaden zu ersetzen.</P><P>(2) Die Ersatzpflicht ist ausgeschlossen, wenn der Unfall durch höhere Gewalt verursacht wird.</P><P>(3) Benutzt jemand das Kraftfahrzeug ohne Wissen und Willen des Fahrzeughalters, so ist er anstelle des Halters zum Ersatz des Schadens verpflichtet; daneben bleibt der Halter zum Ersatz des Schadens verpflichtet, wenn die Benutzung des Kraftfahrzeugs durch sein Verschulden ermöglicht worden ist. Satz 1 findet keine Anwendung, wenn der Benutzer vom Fahrzeughalter für den Betrieb des Kraftfahrzeugs angestellt ist oder wenn ihm das Kraftfahrzeug vom Halter überlassen worden ist.</P></Content>
```

## Modelled subsection

This cluster models **§ 7 Abs. 1** with the exclusion in **Abs. 2** and the unauthorised-use rule of **Abs. 3**: the keeper must compensate harm caused by the operation of a motor vehicle unless the accident was caused by force majeure, or the vehicle was used without the keeper's knowledge and will and the keeper did not make that use possible by fault.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("ist der Halter verpflichtet, dem Verletzten den daraus entstehenden Schaden zu ersetzen") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `betrieb_kfz` (trigger) | BOOL | "Wird bei dem Betrieb eines Kraftfahrzeugs" | The harm occurs during the operation of a motor vehicle. Part of the trigger; if the trigger is false the verdict is `Silent`. |
| `mensch_getoetet` (trigger) | BOOL | "ein Mensch getötet" | A person is killed. Part of the trigger; if the trigger is false the verdict is `Silent`. |
| `koerper_gesundheit_verletzt` (trigger) | BOOL | "der Körper oder die Gesundheit eines Menschen verletzt" | Body or health of a person is injured. Part of the trigger; if the trigger is false the verdict is `Silent`. |
| `sache_beschaedigt` (trigger) | BOOL | "eine Sache beschädigt" | A thing is damaged. Part of the trigger; if the trigger is false the verdict is `Silent`. |
| `ist_halter` (trigger) | BOOL | "der Halter" | The person addressed is the keeper of the vehicle. If false the verdict is `Silent`. |
| `hoehere_gewalt` | BOOL | "wenn der Unfall durch höhere Gewalt verursacht wird" | Exception of Abs. 2: the accident was caused by force majeure. |
| `schwarzfahrt` | BOOL | "Benutzt jemand das Kraftfahrzeug ohne Wissen und Willen des Fahrzeughalters" | Abs. 3 Satz 1 and 2: the user is liable instead of the keeper. |
| `ermoeglicht_durch_verschulden` | BOOL | "wenn die Benutzung des Kraftfahrzeugs durch sein Verschulden ermöglicht worden ist" | Counter-exception of Abs. 3 Satz 1: the keeper remains liable. |

## Verdict rule

- **`Silent`:** the trigger (`betrieb_kfz` and (`mensch_getoetet` or `koerper_gesundheit_verletzt` or `sache_beschaedigt`) and `ist_halter`) is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (not `hoehere_gewalt` and (not `schwarzfahrt` or `ermoeglicht_durch_verschulden`)) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `holds_requires_each_condition`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 10 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/halter.json` (Keeper) and `seats/verletzter.json` (Injured party) map the same 8 core fields.

## Scope limits

- Abs. 1 to 3 are modelled; the user's own liability under Abs. 3 is not modelled.
- The exclusions of § 8 StVG are out of scope.
- Causation between operation and harm is taken as given by the trigger inputs.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
