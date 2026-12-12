# EntgFG § 3 — Anspruch auf Entgeltfortzahlung im Krankheitsfall

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(entgfg, § 3, 2929, 4585, 84c1be84ada9a2589fb0c494582580ea904ef16ab782b87e2f153b77365f108f) -->
```xml-slice
<Content><P>(1) Wird ein Arbeitnehmer durch Arbeitsunfähigkeit infolge Krankheit an seiner Arbeitsleistung verhindert, ohne daß ihn ein Verschulden trifft, so hat er Anspruch auf Entgeltfortzahlung im Krankheitsfall durch den Arbeitgeber für die Zeit der Arbeitsunfähigkeit bis zur Dauer von sechs Wochen. Wird der Arbeitnehmer infolge derselben Krankheit erneut arbeitsunfähig, so verliert er wegen der erneuten Arbeitsunfähigkeit den Anspruch nach Satz 1 für einen weiteren Zeitraum von höchstens sechs Wochen nicht, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">er vor der erneuten Arbeitsunfähigkeit mindestens sechs Monate nicht infolge derselben Krankheit arbeitsunfähig war oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">seit Beginn der ersten Arbeitsunfähigkeit infolge derselben Krankheit eine Frist von zwölf Monaten abgelaufen ist.</LA></DD> </DL> </P><P>(2) Als unverschuldete Arbeitsunfähigkeit im Sinne des Absatzes 1 gilt auch eine Arbeitsverhinderung, die infolge einer nicht rechtswidrigen Sterilisation oder eines nicht rechtswidrigen Abbruchs der Schwangerschaft eintritt. Dasselbe gilt für einen Abbruch der Schwangerschaft, wenn die Schwangerschaft innerhalb von zwölf Wochen nach der Empfängnis durch einen Arzt abgebrochen wird, die schwangere Frau den Abbruch verlangt und dem Arzt durch eine Bescheinigung nachgewiesen hat, daß sie sich mindestens drei Tage vor dem Eingriff von einer anerkannten Beratungsstelle hat beraten lassen.</P><P>(3) Der Anspruch nach Absatz 1 entsteht nach vierwöchiger ununterbrochener Dauer des Arbeitsverhältnisses.</P></Content>
```

## Modelled subsection

This cluster models **§ 3 Abs. 1 Satz 1 and 2** together with the waiting period of **Abs. 3**: an employee prevented from working by illness-related incapacity, without fault, is entitled to continued pay once the employment has lasted four weeks; a renewed incapacity from the same illness opens a new claim only under Satz 2 Nr. 1 or Nr. 2. The verdict concerns the claim as such, not its six-week duration.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("hat er Anspruch auf Entgeltfortzahlung im Krankheitsfall durch den Arbeitgeber") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `verhindert_krankheit` (trigger) | BOOL | "Wird ein Arbeitnehmer durch Arbeitsunfähigkeit infolge Krankheit an seiner Arbeitsleistung verhindert" | The employee is prevented from working by illness-related incapacity. If false the verdict is `Silent`. |
| `verschulden` | BOOL | "ohne daß ihn ein Verschulden trifft" | The incapacity is the employee's own fault. Must be false for the entitlement. A lawful sterilisation or termination of pregnancy counts as incapacity without fault (Abs. 2); answer false in those cases. |
| `dauer_tage` | DAYS (0 to 36500) | "nach vierwöchiger ununterbrochener Dauer des Arbeitsverhältnisses" | Days of uninterrupted employment; four weeks = 28 days (threshold `ge 28`). |
| `fortsetzungserkrankung_ausgeschoepft` | BOOL | "Wird der Arbeitnehmer infolge derselben Krankheit erneut arbeitsunfähig" | Abs. 1 Satz 2: without Nr. 1 or Nr. 2 the renewed incapacity does not open a new claim. |
| `sechs_monate_frei` | BOOL | "mindestens sechs Monate nicht infolge derselben Krankheit arbeitsunfähig war" | Counter-exception of Abs. 1 Satz 2 Nr. 1. |
| `zwoelf_monate_abgelaufen` | BOOL | "seit Beginn der ersten Arbeitsunfähigkeit infolge derselben Krankheit eine Frist von zwölf Monaten abgelaufen ist" | Counter-exception of Abs. 1 Satz 2 Nr. 2. |

## Verdict rule

- **`Silent`:** the trigger `verhindert_krankheit` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (not `verschulden` and `dauer_tage` ≥ 28 and (not `fortsetzungserkrankung_ausgeschoepft` or `sechs_monate_frei` or `zwoelf_monate_abgelaufen`)) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `holds_requires_each_condition`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `boundary_witness` shows that moving `dauer_tage` from 28 to 27, with all other elements equal, turns `Holds` into `Negated`. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 11 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/arbeitnehmer.json` (Employee) and `seats/arbeitgeber.json` (Employer) map the same 6 core fields.

## Scope limits

- Abs. 1 Satz 1 and 2 and the waiting period of Abs. 3 are modelled; the six-week duration itself is not computed.
- Abs. 2 is reflected only in the meaning of the fault input.
- The verdict does not decide whether the incapacity is in fact illness-related.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
