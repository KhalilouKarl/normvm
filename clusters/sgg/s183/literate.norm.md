# SGG § 183 — Kostenfreiheit im Verfahren der Sozialgerichtsbarkeit (Formal Specification)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 183, 222516, 223451, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>Das Verfahren vor den Gerichten der Sozialgerichtsbarkeit ist für Versicherte, Leistungsempfänger einschließlich Hinterbliebenenleistungsempfänger, Menschen mit Behinderungen oder deren Sonderrechtsnachfolger nach § 56 des Ersten Buches Sozialgesetzbuch kostenfrei, soweit sie in dieser jeweiligen Eigenschaft als Kläger oder Beklagte beteiligt sind. Nimmt ein sonstiger Rechtsnachfolger das Verfahren auf, bleibt das Verfahren in dem Rechtszug kostenfrei. Den in Satz 1 und 2 genannten Personen steht gleich, wer im Falle des Obsiegens zu diesen Personen gehören würde. Leistungsempfängern nach Satz 1 stehen Antragsteller nach § 55a Absatz 2 Satz 1 zweite Alternative gleich. § 93 Satz 3, § 109 Abs. 1 Satz 2, § 120 Absatz 1 Satz 2 und § 192 bleiben unberührt. Die Kostenfreiheit nach dieser Vorschrift gilt nicht in einem Verfahren wegen eines überlangen Gerichtsverfahrens (§ 202 Satz 2).</P></Content>
```

## Modelled subsection and scope

The slice carries no subsection label. The modelled rule is the operative sentence 1 of the slice (Kostenfreiheit for the listed persons, limited to their capacity as Kläger or Beklagte), read together with the equating sentences 3 and 4 and the exclusion for overlong-proceeding cases at the end of the slice.

Out of scope: the successor rule (the sentence that begins with `Nimmt ein sonstiger Rechtsnachfolger`, which keeps the proceeding cost-free within the same Rechtszug), the sentence that leaves `§ 93 Satz 3, § 109 Abs. 1 Satz 2, § 120 Absatz 1 Satz 2 und § 192` unaffected, and every other section of the SGG or the SGB I cited in the slice. Their content is not modelled here.

## Tatbestand → elements

| Element id | Statutory words of the slice (verbatim) | Kind |
|---|---|---|
| `sgg_proceeding` (trigger, E1) | `Das Verfahren vor den Gerichten der Sozialgerichtsbarkeit ist` | BOOL |
| `listed_person` (E2) | `Versicherte, Leistungsempfänger einschließlich Hinterbliebenenleistungsempfänger, Menschen mit Behinderungen oder deren Sonderrechtsnachfolger nach § 56 des Ersten Buches Sozialgesetzbuch` | BOOL |
| `equated_person` (E3) | `Den in Satz 1 und 2 genannten Personen steht gleich, wer im Falle des Obsiegens zu diesen Personen gehören würde.` and `Leistungsempfängern nach Satz 1 stehen Antragsteller nach § 55a Absatz 2 Satz 1 zweite Alternative gleich.` | BOOL |
| `party_capacity` (E4) | `soweit sie in dieser jeweiligen Eigenschaft als Kläger oder Beklagte beteiligt sind` | BOOL |
| `overlong_proceeding` (E5) | `Verfahren wegen eines überlangen Gerichtsverfahrens (§ 202 Satz 2)` | BOOL |

No integer element is used. The slice states no amount, day count, rate or period, so none is invented.

Element notes:
- `listed_person` is one disjunctive condition over the four alternatives named in sentence 1: Versicherte, Leistungsempfänger (incl. Hinterbliebenenleistungsempfänger), Menschen mit Behinderungen, deren Sonderrechtsnachfolger nach § 56 SGB I.
- `equated_person` covers the two equating sentences as alternatives. The first is the person who would belong to the listed group in case of success. The second is the applicant under § 55a Absatz 2 Satz 1 zweite Alternative, which the slice equates to a Leistungsempfänger under sentence 1.
- `party_capacity` covers both alternatives named in the slice: Kläger and Beklagte.
- `overlong_proceeding` is the condition of the exclusion. It is a condition, not the consequence. The consequence (Kostenfreiheit does not apply) is expressed by `Negated`.

## Verdict rule

- `Silent`: `sgg_proceeding` is false. The norm is not engaged.
- `Holds`: `sgg_proceeding` and `party_capacity` hold, `listed_person` or `equated_person` holds, and `overlong_proceeding` does not hold.
- `Negated`: `sgg_proceeding` holds, but at least one of the other required conditions fails.

The kernel holds expression is `all[sgg_proceeding, any[listed_person, equated_person], party_capacity, not overlong_proceeding]`. The Lean `evalVerdict` in `export.lean` uses the same logic.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no proceeding before the SGG courts.
- `negated_witness`: an otherwise cost-free proceeding with `overlong_proceeding` set to true.
- `holds_witness`: a listed person in a proceeding with party capacity and no overlong-proceeding element.
- `boundary_witness`: two facts that differ only in `overlong_proceeding` (false versus true), with verdicts Holds and Negated.
- `holds_requires_elements` and `silent_requires_no_proceeding`: general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

- `seats/klaeger.json`: Kläger/in (Versicherte/r or Leistungsempfänger/in). Each element has one question. The `listed_person` and `equated_person` questions name all alternatives from the slice.
- `seats/beklagte.json`: Beklagte/r (Behörde or Träger). The same five elements, phrased about the claimant.

`tests/mirror_cases.json` holds nine cases: Holds, Negated and Silent, including the boundary pair and one isolated flip per element. Where a flip of an `any` alternative lands on the same vector from both bases, the vector appears once.

## Contested points

The reach of the equating sentences 3 and 4 is modelled as one disjunctive element. Whether sentence 4 applies to an applicant who is not also a Leistungsempfänger is not decided by this cluster. No entry is added to `registers/forks.json`.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
