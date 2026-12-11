# VwGO § 6 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 6, 13163, 14459, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Die Kammer soll in der Regel den Rechtsstreit einem ihrer Mitglieder als Einzelrichter zur Entscheidung übertragen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Sache keine besonderen Schwierigkeiten tatsächlicher oder rechtlicher Art aufweist und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Rechtssache keine grundsätzliche Bedeutung hat.</LA></DD></DL>Ein Richter auf Probe darf im ersten Jahr nach seiner Ernennung nicht Einzelrichter sein.</P><P>(2) Der Rechtsstreit darf dem Einzelrichter nicht übertragen werden, wenn bereits vor der Kammer mündlich verhandelt worden ist, es sei denn, daß inzwischen ein Vorbehalts-, Teil- oder Zwischenurteil ergangen ist.</P><P>(3) Der Einzelrichter kann nach Anhörung der Beteiligten den Rechtsstreit auf die Kammer zurückübertragen, wenn sich aus einer wesentlichen Änderung der Prozeßlage ergibt, daß die Rechtssache grundsätzliche Bedeutung hat oder die Sache besondere Schwierigkeiten tatsächlicher oder rechtlicher Art aufweist. Eine erneute Übertragung auf den Einzelrichter ist ausgeschlossen.</P><P>(4) Beschlüsse nach den Absätzen 1 und 3 sind unanfechtbar. Auf eine unterlassene Übertragung kann ein Rechtsbehelf nicht gestützt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 6 Abs. 1 Satz 1** (Übertragung des Rechtsstreits auf einen Einzelrichter durch die Kammer). The conditions are the two Nummern of Satz 1 joined by `und`; Satz 2 (probationary judge in the first year) is modelled as an exclusion element. Abs. 2 (no transfer after oral hearing), Abs. 3 (transfer back to the chamber) and Abs. 4 (unanfechtbarkeit of the decisions) are out of scope. The "soll ... in der Regel" wording of Satz 1 is not modelled as a binding duty; the verdict states only whether the conditions of Abs. 1 are met in the input facts.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `rechtsstreit_vor_kammer` (trigger) | BOOL | `Die Kammer ... den Rechtsstreit einem ihrer Mitglieder als Einzelrichter zur Entscheidung übertragen` (the lawsuit is before the chamber) | `rechtsstreitVorKammer` |
| `sache_ohne_besondere_schwierigkeiten` | BOOL | `die Sache keine besonderen Schwierigkeiten tatsächlicher oder rechtlicher Art aufweist` (Nr. 1) | `sacheOhneBesondereSchwierigkeiten` |
| `rechtssache_ohne_grundsaetzliche_bedeutung` | BOOL | `die Rechtssache keine grundsätzliche Bedeutung hat` (Nr. 2) | `rechtssacheOhneGrundsaetzlicheBedeutung` |
| `designee_probation_first_year` | BOOL | `Ein Richter auf Probe darf im ersten Jahr nach seiner Ernennung nicht Einzelrichter sein` (Satz 2, exclusion) | `designeeProbationFirstYear` |

No element is an integer: the slice states no day, amount or count. The period `im ersten Jahr nach seiner Ernennung` is a period in years and is therefore a BOOL element. The consequence (`übertragen`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `sache_ohne_besondere_schwierigkeiten` and `rechtssache_ohne_grundsaetzliche_bedeutung` hold, and `designee_probation_first_year` does not hold (`holds` = `all` of the three positive elements and `not` of the exclusion).
- **`Negated`:** the trigger holds but at least one condition fails or the exclusion applies.
- **`Silent`:** the trigger fails. The lawsuit is not before the chamber, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS6`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same lawsuit with all conditions met, `Holds`, versus the same lawsuit with the probationary-judge exclusion present, `Negated`. Only `designee_probation_first_year` differs.
- `holds_requires_all_elements`: `Holds` forces every condition and the absence of the exclusion.
- `silent_requires_no_chamber`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). The question for Nr. 1 covers both statutory alternatives (`tatsächlicher oder rechtlicher Art`). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (all false), a trigger flip from the `Holds` vector (`Silent`), and isolated flips of the three remaining elements from the `Holds` vector (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, how the chamber weighs `soll ... in der Regel`, or the rules of Abs. 2 to Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
