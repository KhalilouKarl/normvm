# ZVG § 50 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zvg, § 50, 52659, 53733, 110d2037c571f5ce3fe1fde1b1328e3ed4c809d89cb3967b09a18acc0fe2f167) -->
```xml-slice
<Content><P>(1) Soweit eine bei der Feststellung des geringsten Gebots berücksichtigte Hypothek, Grundschuld oder Rentenschuld nicht besteht, hat der Ersteher außer dem Bargebot auch den Betrag des berücksichtigten Kapitals zu zahlen. In Ansehung der Verzinslichkeit, des Zinssatzes, der Zahlungszeit, der Kündigung und des Zahlungsorts bleiben die für das berücksichtigte Recht getroffenen Bestimmungen maßgebend.</P><P>(2) Das gleiche gilt: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn das Recht bedingt ist und die aufschiebende Bedingung ausfällt oder die auflösende Bedingung eintritt;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">wenn das Recht noch an einem anderen Grundstück besteht und an dem versteigerten Grundstück nach den besonderen Vorschriften über die Gesamthypothek erlischt.</LA></DD> </DL> </P><P>(3) Haftet der Ersteher im Falle des Absatzes 2 Nr. 2 zugleich persönlich, so ist die Erhöhung des zu zahlenden Betrags ausgeschlossen, soweit der Ersteher nicht bereichert ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 50 Abs. 2**. Abs. 2 begins with "Das gleiche gilt:" and lists two numbered cases. Its consequence is the one stated in Abs. 1 (the Ersteher pays the amount of the considered capital) and is not an input element. The trigger is the presupposition of Abs. 2 that a "bei der Feststellung des geringsten Gebots berücksichtigte Hypothek, Grundschuld oder Rentenschuld" exists (the first sentence of Abs. 1).

Why Abs. 2 and not Abs. 1: Abs. 1 has only one condition beyond the trigger (the right "nicht besteht"). Two Boolean elements give fewer than six distinct test vectors, so Abs. 1 would require invented elements. Abs. 2 gives three elements and the eight distinct vectors required by the protocol.

Out of scope: Abs. 1 (Nichtbestehen des berücksichtigten Rechts, Zinsregelung), Abs. 3 (persönliche Haftung des Erstehers und Bereicherung). The two numbered cases of Abs. 2 are modelled as alternatives, read from the introduction "Das gleiche gilt:".

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `considered_in_minimum_bid` (trigger) | BOOL | "bei der Feststellung des geringsten Gebots berücksichtigte Hypothek, Grundschuld oder Rentenschuld" (Abs. 1, presupposed by Abs. 2) | `consideredInMinimumBid` |
| `conditional_right_condition_fails` | BOOL | "wenn das Recht bedingt ist und die aufschiebende Bedingung ausfällt oder die auflösende Bedingung eintritt" (Abs. 2 Nr. 1) | `conditionalRightConditionFails` |
| `gesamthypothek_extinction` | BOOL | "wenn das Recht noch an einem anderen Grundstück besteht und an dem versteigerten Grundstück nach den besonderen Vorschriften über die Gesamthypothek erlischt" (Abs. 2 Nr. 2) | `gesamthypothekExtinction` |

No element is an integer: the slice states no amount, period or rate that a condition of Abs. 2 compares against.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of the two numbered cases holds (`all` of the trigger and `any` of the two cases).
- **`Negated`:** the trigger holds but neither numbered case holds.
- **`Silent`:** the trigger fails. No berücksichtigtes Recht exists, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZvgS50`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: a considered right with Nr. 1 applying (`Holds`) versus the same right with Nr. 1 not applying (`Negated`). Only `conditional_right_condition_fails` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and at least one numbered case.
- `silent_requires_no_considered`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/ersteher.json` (Ersteher) and `seats/glaeubiger.json` (Gläubiger des berücksichtigten Rechts). Each seat question covers both numbered cases of Abs. 2 (the suspensive or resolutive condition in Nr. 1, and the Gesamthypothek extinction in Nr. 2).

`tests/mirror_cases.json` holds eight cases, one for every distinct input vector: `Holds` with both cases, `Holds` with Nr. 1 only, `Holds` with Nr. 2 only, `Negated` (no numbered case), and four `Silent` vectors (trigger absent). Isolated flips: C2 to C4 and C3 to C4 (each numbered case is decisive in one Holds vector), and C1 to C5 (trigger).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts of the auction are established, the calculation of the geringste Gebot, the content of the berücksichtigte Recht, or the personal liability and enrichment rules of Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
