# MiLoG § 1 — Mindestlohn

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(milog, § 1, 7660, 8438, f9133387b010444d85b54e6473e3f5d57aab3553cc2125422aa2da49cbde51f3) -->
```xml-slice
<Content><P>(1) Jede Arbeitnehmerin und jeder Arbeitnehmer hat Anspruch auf Zahlung eines Arbeitsentgelts mindestens in Höhe des Mindestlohns durch den Arbeitgeber.</P><P>(2) Die Höhe des Mindestlohns beträgt ab dem 1. Oktober 2022 brutto 12 Euro je Zeitstunde. Die Höhe des Mindestlohns kann auf Vorschlag einer ständigen Kommission der Tarifpartner (Mindestlohnkommission) durch Rechtsverordnung der Bundesregierung geändert werden.</P><P>(3) Die Regelungen des Arbeitnehmer-Entsendegesetzes, des Arbeitnehmerüberlassungsgesetzes und der auf ihrer Grundlage erlassenen Rechtsverordnungen gehen den Regelungen dieses Gesetzes vor, soweit die Höhe der auf ihrer Grundlage festgesetzten Branchenmindestlöhne die Höhe des Mindestlohns nicht unterschreitet.</P></Content>
```

## Modelled subsection

This cluster models **§ 1 Abs. 3**: rules of the AEntG and AÜG and ordinances based on them take precedence over the MiLoG insofar as the sector minimum wage set under them does not fall below the statutory minimum wage in force (Abs. 2 Satz 1 as adjusted by ordinance under Abs. 2 Satz 2). Abs. 1 and the ordinance power are left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("gehen den Regelungen dieses Gesetzes vor") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `entsende_ueberlassungsrecht` (trigger) | BOOL | "Die Regelungen des Arbeitnehmer-Entsendegesetzes, des Arbeitnehmerüberlassungsgesetzes und der auf ihrer Grundlage erlassenen Rechtsverordnungen" | A sector minimum wage exists under those rules. If false the verdict is `Silent`. |
| `branchenlohn_cents` | EUR_CENTS (0 to 100000) | "die Höhe der auf ihrer Grundlage festgesetzten Branchenmindestlöhne die Höhe des Mindestlohns nicht unterschreitet" | Sector minimum wage per hour in cents. It must not fall below the minimum wage in force (difference `ge 0`, a workaround for comparing two amounts). |
| `mindestlohn_cents` | EUR_CENTS (0 to 100000) | "die Höhe des Mindestlohns" | Statutory minimum wage in force at the relevant time: Abs. 2 Satz 1 (EUR 12 = 1200 cents) as adjusted by ordinance under Abs. 2 Satz 2. |

## Verdict rule

- **`Silent`:** the trigger `entsende_ueberlassungsrecht` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and `branchenlohn_cents` - `mindestlohn_cents` ≥ 0 is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `boundary_witness` shows that moving `mindestlohn_cents` from 0 to 1, with all other elements equal, turns `Holds` into `Negated`. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/arbeitgeber.json` (Employer) and `seats/arbeitnehmer.json` (Employee) map the same 3 core fields.

## Scope limits

- Only Abs. 3 is modelled.
- The minimum wage in force (Abs. 2 including adjustments by ordinance) is an input.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
