# BauNVO § 15 — Allgemeine Voraussetzungen für die Zulässigkeit baulicher und sonstiger Anlagen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 15, 47152, 48011, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Die in den §§ 2 bis 14 aufgeführten baulichen und sonstigen Anlagen sind im Einzelfall unzulässig, wenn sie nach Anzahl, Lage, Umfang oder Zweckbestimmung der Eigenart des Baugebiets widersprechen. Sie sind auch unzulässig, wenn von ihnen Belästigungen oder Störungen ausgehen können, die nach der Eigenart des Baugebiets im Baugebiet selbst oder in dessen Umgebung unzumutbar sind, oder wenn sie solchen Belästigungen oder Störungen ausgesetzt werden.</P><P>(2) Die Anwendung des Absatzes 1 hat nach den städtebaulichen Zielen und Grundsätzen des § 1 Absatz 5 des Baugesetzbuchs zu erfolgen.</P><P>(3) Die Zulässigkeit der Anlagen in den Baugebieten ist nicht allein nach den verfahrensrechtlichen Einordnungen des Bundes-Immissionsschutzgesetzes und der auf seiner Grundlage erlassenen Verordnungen zu beurteilen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: § 15 Abs. 1 (Satz 1 and Satz 2 together). Out of scope: Abs. 2 (Anwendung nach den Zielen des § 1 Abs. 5 BauGB) and Abs. 3 (verfahrensrechtliche Einordnung nach BImSchG). Neither is an element here.

The slice states no numbers, periods or amounts, so all four elements are BOOL. No integer element is used.

| Element id | Kind | Statutory words in the slice | Role |
|---|---|---|---|
| `in_sections_2_to_14` | BOOL | "Die in den §§ 2 bis 14 aufgeführten baulichen und sonstigen Anlagen" | trigger (E1) |
| `widerspricht_eigenart` | BOOL | "wenn sie nach Anzahl, Lage, Umfang oder Zweckbestimmung der Eigenart des Baugebiets widersprechen" | alternative (E2) |
| `belaestigung_oder_stoerung_bezug` | BOOL | "wenn von ihnen Belästigungen oder Störungen ausgehen können" and "oder wenn sie solchen Belästigungen oder Störungen ausgesetzt werden" | alternative part (E3) |
| `unzumutbar_nach_eigenart` | BOOL | "Belästigungen oder Störungen, die nach der Eigenart des Baugebiets im Baugebiet selbst oder in dessen Umgebung unzumutbar sind" | alternative part (E4) |

The second route of Satz 1 is a conjunction: a nuisance route (E3) with unreasonable nuisances (E4). E3 covers both the emitting and the exposed variant as one condition.

The consequence "unzulässig" is not an element. The `holds` expression already means that the consequence applies.

## Verdict rule

- `Silent`: E1 is false. The norm is not engaged.
- `Holds`: E1 is true and (E2 is true, or E4 and E3 are both true).
- `Negated`: E1 is true and neither route of E2 or (E3 and E4) is satisfied.

Manifest `holds`: `all [ in_sections_2_to_14, any [ widerspricht_eigenart, all [ unzumutbar_nach_eigenart, belaestigung_oder_stoerung_bezug ] ] ]`.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: installation outside §§ 2 to 14 (`Silent`).
- `negated_witness`: in §§ 2 to 14, nuisances present but not unreasonable (`Negated`).
- `holds_witness`: in §§ 2 to 14 and contradicting the Eigenart (`Holds`).
- `boundary_witness`: the same installation with nuisances unreasonable (`Holds`) versus reasonable (`Negated`). Only E4 differs.
- `holds_requires_scope` and `silent_requires_out_of_scope`: structural lemmas over all Boolean inputs.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness` for `evalVerdict`.

## Mirror cases

`tests/mirror_cases.json` holds eight fixtures: three `Holds`, two `Silent` and three `Negated`. Each element has one isolated flip from a `Holds` vector (C4 for E1, C6 for E2, C8 for E3, C7 for E4). C6 and C7 and C8 differ from their bases in one element only.

## Opposing seats

`seats/behoerde.json` (Bauaufsichtsbehörde) and `seats/bauherr.json` (Bauherr) map the same four core fields under distinct wording. The E3 question in both seats covers both statutory variants, "ausgehen können" and "ausgesetzt werden". The E2 question covers all four alternatives, Anzahl, Lage, Umfang and Zweckbestimmung. The E4 question covers both places, Baugebiet selbst and Umgebung.

## Scope limits

- Abs. 2 and Abs. 3 are not modelled.
- Whether an installation is in §§ 2 to 14 is taken as a Boolean input. The kernel does not check the content of those sections.
- The notions "Eigenart des Baugebiets" and "unzumutbar" are Boolean inputs. The slice gives no measurable threshold for them.
- Satz 2 ("sind auch unzulässig") is modelled as the second route of the disjunction, not as a separate rule.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
