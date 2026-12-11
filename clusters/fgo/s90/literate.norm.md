# FGO § 90 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(fgo, § 90, 107929, 108256, 0ca08cc0abd790da04ce3d8f7707950c8e837234a28a50669a02118729abcafe) -->
```xml-slice
<Content><P>(1) Das Gericht entscheidet, soweit nichts anderes bestimmt ist, auf Grund mündlicher Verhandlung. Entscheidungen des Gerichts, die nicht Urteile sind, können ohne mündliche Verhandlung ergehen.</P><P>(2) Mit Einverständnis der Beteiligten kann das Gericht ohne mündliche Verhandlung entscheiden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 90 Abs. 1** (Satz 1 and Satz 2), together with the consent exception in **§ 90 Abs. 2**, which is part of the same test. The modelled rule is that the court decides on the basis of an oral hearing (`mündliche Verhandlung`), unless another provision determines otherwise. Out of scope: the wording of Abs. 2 beyond the consent element, and all other provisions of the FGO.

| Element | Words of the slice | Kind | Lean field |
|---|---|---|---|
| E1 `gericht_entscheidet` (trigger) | „Das Gericht entscheidet“ (Abs. 1 Satz 1) | BOOL | `gerichtEntscheidet` |
| E2 `nichts_anderes_bestimmt` | „soweit nichts anderes bestimmt ist“ (Abs. 1 Satz 1) | BOOL | `nichtsAnderesBestimmt` |
| E3 `ist_urteil` | „Entscheidungen des Gerichts, die nicht Urteile sind“ (Abs. 1 Satz 2), negated for the judgment case | BOOL | `istUrteil` |
| E4 `einverstaendnis_beteiligte` | „Mit Einverständnis der Beteiligten“ (Abs. 2) | BOOL | `einverstaendnis` |

No element is an integer. The slice states no amount, period or count, so no thresholds are modelled.

The legal consequence (the oral-hearing basis applies) is not an element. It is the `Holds` verdict.

## Verdict rule

- **Silent:** E1 fails. The court does not decide, so § 90 is not engaged.
- **Holds:** E1 holds, E2 holds, E3 holds (the decision is a Urteil), and E4 does not hold (no consent). The oral-hearing basis of Abs. 1 Satz 1 applies to the decision.
- **Negated:** E1 holds, but at least one of E2, E3 or E4 is not in the Holds combination. Examples: another provision determines otherwise (E2 fails); a decision that is not a Urteil (E3 fails), which Abs. 1 Satz 2 allows without oral hearing; consent of the parties (E4 holds), which Abs. 2 allows.

The trigger is E1. The `holds` expression is `all(E1, E2, E3, not E4)`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds vector and the Holds vector with E4 flipped to true. The verdict changes from Holds to Negated, and the other three elements are equal.
- `holds_requires_conditions` and `silent_requires_no_decision` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json`: seven cases. C1 Holds; C2 Silent (E1 flipped); C3 Negated (E2 flipped); C4 Negated (E3 flipped); C5 Negated (E4 flipped); C6 Silent (all false); C7 Negated (E2, E3 and E4 varied).

## Opposing seats

Two seats map the same four core fields: `seats/klaeger.json` (Kläger) and `seats/beklagte.json` (Beklagte, the authority). Each seat asks for all four elements, and the questions keep both alternatives of E1 (Urteil or another decision) and E3 (Urteil versus another decision).

## Scope limits

- Only § 90 Abs. 1 and the consent element of Abs. 2 are modelled. Abs. 1 Satz 2 is represented only through E3.
- The modelled verdict does not decide whether the court chooses an oral hearing where Abs. 1 Satz 2 or Abs. 2 permits it without one. Those are `can` provisions, and the cluster records only whether the oral-hearing basis is engaged.
- "Urteil" is taken as a Boolean input and not defined here.
- Other procedural provisions that might determine otherwise are represented only by E2.

## Contested points

- Whether a non-judgment decision under Abs. 1 Satz 2 is read as excluded from the oral-hearing basis, or as a case where the court may choose. This cluster takes it as a Boolean input (E3) and does not decide it.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
