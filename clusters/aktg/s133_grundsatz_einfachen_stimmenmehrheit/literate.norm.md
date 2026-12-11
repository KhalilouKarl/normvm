# AktG § 133 — Grundsatz der einfachen Stimmenmehrheit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 133, 310316, 310620, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Beschlüsse der Hauptversammlung bedürfen der Mehrheit der abgegebenen Stimmen (einfache Stimmenmehrheit), soweit nicht Gesetz oder Satzung eine größere Mehrheit oder weitere Erfordernisse bestimmen.</P><P>(2) Für Wahlen kann die Satzung andere Bestimmungen treffen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 133 Abs. 1 Satz 1** (Mehrheitserfordernis für Beschlüsse der Hauptversammlung). The rule is: `Die Beschlüsse der Hauptversammlung bedürfen der Mehrheit der abgegebenen Stimmen (einfache Stimmenmehrheit), soweit nicht Gesetz oder Satzung eine größere Mehrheit oder weitere Erfordernisse bestimmen.`

Out of scope: **Abs. 2** (`Für Wahlen kann die Satzung andere Bestimmungen treffen.`). The slice gives no amount, quorum percentage or period, so no integer element is modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `hv_resolution` (trigger) | BOOL | `Die Beschlüsse der Hauptversammlung` (Abs. 1 Satz 1, presupposed by `bedürfen`) | `hvResolution` |
| `majority_of_votes_cast` | BOOL | `bedürfen der Mehrheit der abgegebenen Stimmen (einfache Stimmenmehrheit)` | `majorityOfVotesCast` |
| `higher_requirement_set` | BOOL | `soweit nicht Gesetz oder Satzung eine größere Mehrheit oder weitere Erfordernisse bestimmen` (exception) | `higherRequirementSet` |

The consequence (`bedürfen der Mehrheit`) is not an input element. `Holds` means that the simple majority of votes cast standard of Abs. 1 Satz 1 is met.

## Verdict rule

- **`Holds`:** `hv_resolution` holds, `majority_of_votes_cast` holds, and `higher_requirement_set` does not hold (`holds` = `all` of the two positive elements and `not` of the exception).
- **`Negated`:** the trigger holds but the majority of votes cast is not obtained, or the exception applies (law or the articles set a larger majority or further requirements, so the simple-majority rule of Abs. 1 Satz 1 does not govern the resolution).
- **`Silent`:** the trigger fails. No resolution of the general meeting is to be passed, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS133`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same resolution with the majority of votes cast obtained, `Holds`, versus the same resolution without that majority, `Negated`. Only `majority_of_votes_cast` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the majority of votes cast and the absence of a higher requirement.
- `silent_requires_no_resolution`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller, the party putting the resolution to the general meeting) and `seats/anfechtungsklaeger.json` (Anfechtungskläger, a challenging shareholder). The `higher_requirement_set` question in each seat names both alternatives of the exception, Gesetz and Satzung, and both alternatives of its consequence, größere Mehrheit and weitere Erfordernisse.

`tests/mirror_cases.json` holds seven cases with pairwise distinct input vectors: `Holds`, two `Negated` (no majority; higher requirement with majority obtained), one multi-failure `Negated`, three `Silent` (no resolution, with and without other conditions). Isolated flips from the `Holds` vector: trigger flip gives `Silent` (C4), majority flip gives `Negated` (C5), exception flip gives `Negated` (C6).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the votes are counted, which votes count as abgegeben, the quorum, or the content of any articles of association or statute that sets a higher requirement. Abs. 2 is out of scope.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
