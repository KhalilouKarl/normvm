# BGB § 29 — Notbestellung durch Amtsgericht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 29, 58631, 58936, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>Soweit die erforderlichen Mitglieder des Vorstands fehlen, sind sie in dringenden Fällen für die Zeit bis zur Behebung des Mangels auf Antrag eines Beteiligten von dem Amtsgericht zu bestellen, das für den Bezirk, in dem der Verein seinen Sitz hat, das Vereinsregister führt.</P></Content>
```

## Modelled subsection

This cluster models **§ 29**: where required board members are missing, the local court appoints them in urgent cases on application of a party concerned. The court's local competence is left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("sind sie ... von dem Amtsgericht zu bestellen") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `vorstand_fehlt` (trigger) | BOOL | "Soweit die erforderlichen Mitglieder des Vorstands fehlen" | Required board members are missing. If false the verdict is `Silent`. |
| `dringender_fall` | BOOL | "in dringenden Fällen" | The case is urgent. |
| `antrag_beteiligter` | BOOL | "auf Antrag eines Beteiligten" | A party concerned has filed an application. |

## Verdict rule

- **`Silent`:** the trigger `vorstand_fehlt` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`dringender_fall` and `antrag_beteiligter`) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `holds_requires_each_condition`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/beteiligter.json` (Party concerned) and `seats/amtsgericht.json` (Local court) map the same 3 core fields.

## Scope limits

- The court's local competence (register court of the seat) is not modelled.
- Whether members are in fact required is not decided.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
