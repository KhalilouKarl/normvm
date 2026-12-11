# OWiG 1968 § 17 — Höhe der Geldbuße

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(owig_1968, § 17, 97939, 98853, 35ff3c067e04e0eb6adeb7d468b60faf31ffed7d6ecbf9634b757e529ce5a6cc) -->
```xml-slice
<Content><P>(1) Die Geldbuße beträgt mindestens fünf Euro und, wenn das Gesetz nichts anderes bestimmt, höchstens eintausend Euro.</P><P>(2) Droht das Gesetz für vorsätzliches und fahrlässiges Handeln Geldbuße an, ohne im Höchstmaß zu unterscheiden, so kann fahrlässiges Handeln im Höchstmaß nur mit der Hälfte des angedrohten Höchstbetrages der Geldbuße geahndet werden.</P><P>(3) Grundlage für die Zumessung der Geldbuße sind die Bedeutung der Ordnungswidrigkeit und der Vorwurf, der den Täter trifft. Auch die wirtschaftlichen Verhältnisse des Täters kommen in Betracht; bei geringfügigen Ordnungswidrigkeiten bleiben sie jedoch in der Regel unberücksichtigt.</P><P>(4) Die Geldbuße soll den wirtschaftlichen Vorteil, den der Täter aus der Ordnungswidrigkeit gezogen hat, übersteigen. Reicht das gesetzliche Höchstmaß hierzu nicht aus, so kann es überschritten werden.</P></Content>
```

## Modelled subsection

This cluster models **§ 17 Abs. 4 Satz 2** with the context of Satz 1: if the offender gained an economic benefit and the statutory maximum does not suffice to exceed it, the maximum may be exceeded. Abs. 1 to 3 are left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("so kann es überschritten werden") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `vorteil_cent` (trigger) | EUR_CENTS (0 to 100000000000) | "den wirtschaftlichen Vorteil" | Economic benefit in cents. The maximum does not suffice if it is below the benefit (`ge` of benefit minus maximum, 0). If it is 0 the verdict is `Silent`. |
| `hoechstmass_cent` | EUR_CENTS (0 to 100000000000) | "das gesetzliche Höchstmaß" | Applicable statutory maximum, i.e. Abs. 1 or the special statute, halved for negligence under Abs. 2. |

## Verdict rule

- **`Silent`:** the trigger `vorteil_cent` > 0 is false. The norm is not engaged.
- **`Holds`:** the trigger is true and `vorteil_cent` - `hoechstmass_cent` ≥ 0 is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/behoerde.json` (Prosecuting authority) and `seats/betroffener.json` (Person concerned (offender)) map the same 2 core fields.

## Scope limits

- Only Abs. 4 is modelled; Abs. 1 to 3 are out of scope.
- The maximum does not suffice when the benefit is at least as large as the maximum, since the fine is meant to exceed the benefit.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
