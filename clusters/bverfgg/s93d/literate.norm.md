# BVerfGG § 93d Abs. 3 Satz 2 — Annahme durch den Senat

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bverfgg, § 93d, 113008, 113804, 0cbb366d1d53f56d566ad5551b56d6acad2baea32d5a73996bece29b7667ec49) -->
```xml-slice
<Content><P>(1) Die Entscheidung nach § 93b und § 93c ergeht ohne mündliche Verhandlung. Sie ist unanfechtbar. Die Ablehnung der Annahme der Verfassungsbeschwerde bedarf keiner Begründung.</P><P>(2) Solange und soweit der Senat nicht über die Annahme der Verfassungsbeschwerde entschieden hat, kann die Kammer alle das Verfassungsbeschwerdeverfahren betreffenden Entscheidungen erlassen. Eine einstweilige Anordnung, mit der die Anwendung eines Gesetzes ganz oder teilweise ausgesetzt wird, kann nur der Senat treffen; § 32 Abs. 7 bleibt unberührt. Der Senat entscheidet auch in den Fällen des § 32 Abs. 3.</P><P>(3) Die Entscheidungen der Kammer ergehen durch einstimmigen Beschluß. Die Annahme durch den Senat ist beschlossen, wenn mindestens drei Richter ihr zustimmen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 93d Abs. 3 Satz 2** (the Senate decides acceptance when at least three judges consent). Out of scope: § 93d Abs. 1 (decision without oral hearing, unappealability, no reasons required), § 93d Abs. 2 (chamber powers, interim orders reserved to the Senate), and § 93d Abs. 3 Satz 1 (unanimous chamber decisions).

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `senate_acceptance` | BOOL | „Die Annahme durch den Senat ist beschlossen“ | trigger (E1): the Senate's acceptance decision is at issue; Silent when false |
| `consenting_judges` | ENUM (integer count, 0 to 9) | „wenn mindestens drei Richter ihr zustimmen“ | E2: number of consenting judges, threshold 3 |

The kind `ENUM` is used here only as the integer carrier for a count of judges; no month or year is counted.

## Verdict rule

- **Silent:** `senate_acceptance` is false. The norm is not engaged.
- **Holds:** `senate_acceptance` is true and `consenting_judges` is at least 3 (`ge`, threshold written in the slice).
- **Negated:** `senate_acceptance` is true and `consenting_judges` is below 3.

The legal consequence phrase („ist beschlossen“) is not an input; `Holds` stands for the consequence applying.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`, decided by kernel evaluation):
- `holds_witness`: 3 consenting judges (threshold) → Holds.
- `negated_witness`: 2 consenting judges → Negated.
- `silent_witness`: no Senate acceptance decision → Silent.
- `boundary_witness`: 2 versus 3 consenting judges, verdict flips from Negated to Holds, the count rises by exactly one.
- `holds_requires_each`: Holds implies the trigger and at least three consenting judges.
- `silent_requires_no_trigger`: Silent implies the trigger is absent.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds six cases: Holds at the threshold (3) and above (5), Negated at the boundary (2) and at zero consent, and Silent with and without consent. Each element is also flipped in isolation from the Holds vector (count 3 to 2 gives Negated; trigger true to false gives Silent).

## Opposing seats

- `seats/beschwerdefuehrer.json` (complaint filer): asks whether an acceptance decision by the Senate is pending and how many judges consent.
- `seats/bverfg_senat.json` (Senate): asks whether the Senate decides on acceptance and how many judges have consented.

Both seats map exactly the two element ids.

## Scope and limits

- Only the Senate acceptance rule of Abs. 3 Satz 2 is formalized. The chamber, interim-order and unanimity rules of Abs. 1 to 3 are not modelled.
- The verdict says nothing about whether a constitutional complaint is admissible or well-founded; it only evaluates the two stated conditions.
- The Senate acceptance threshold is the only numeric condition used; no other figures are introduced.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
