# BGB § 307 — Inhaltskontrolle

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 307, 315969, 317132, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Bestimmungen in Allgemeinen Geschäftsbedingungen sind unwirksam, wenn sie den Vertragspartner des Verwenders entgegen den Geboten von Treu und Glauben unangemessen benachteiligen. Eine unangemessene Benachteiligung kann sich auch daraus ergeben, dass die Bestimmung nicht klar und verständlich ist.</P><P>(2) Eine unangemessene Benachteiligung ist im Zweifel anzunehmen, wenn eine Bestimmung <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">mit wesentlichen Grundgedanken der gesetzlichen Regelung, von der abgewichen wird, nicht zu vereinbaren ist oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">wesentliche Rechte oder Pflichten, die sich aus der Natur des Vertrags ergeben, so einschränkt, dass die Erreichung des Vertragszwecks gefährdet ist.</LA></DD> </DL> </P><P>(3) Die Absätze 1 und 2 sowie die §§ 308 und 309 gelten nur für Bestimmungen in Allgemeinen Geschäftsbedingungen, durch die von Rechtsvorschriften abweichende oder diese ergänzende Regelungen vereinbart werden. Andere Bestimmungen können nach Absatz 1 Satz 2 in Verbindung mit Absatz 1 Satz 1 unwirksam sein.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 307 Abs. 1 (Satz 1 und Satz 2)**. Abs. 2 (Zweifelsvermutung mit Nr. 1 und Nr. 2) and Abs. 3 (Anwendungsbereich) are out of scope of this cluster.

| Element | Statutory words (slice) | Lean field |
|---|---|---|
| E1 `agb_clause` (trigger) | „Bestimmungen in Allgemeinen Geschäftsbedingungen" (Abs. 1 Satz 1) | `agbClause` |
| E2 `unangemessen_treu_glauben` | „entgegen den Geboten von Treu und Glauben unangemessen benachteiligen" (Abs. 1 Satz 1) | `unangemessen` |
| E3 `nicht_klar_verstaendlich` | „nicht klar und verständlich" (Abs. 1 Satz 2) | `unklar` |

## Verdict rule

- **`Silent`:** E1 fails. The provision is not a standard-terms provision in the sense of Abs. 1, so § 307 Abs. 1 is not engaged (`trigger` false).
- **`Holds`:** E1 holds and at least one of E2 or E3 holds (`holds` = `all [E1, any [E2, E3]]`). Abs. 1 Satz 2 states that an unreasonable disadvantage may also follow from a lack of clarity.
- **`Negated`:** E1 holds but neither E2 nor E3 holds.

The consequence in the statute (the provision is „unwirksam") is not an input element. `Holds` only records that the Abs. 1 condition is met.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by evaluation).
- `boundary_witness`: the inputs differ only in E3. Without clarity defect the verdict is Negated; with it, Holds.
- `holds_requires_clause_and_disadvantage` and `silent_requires_no_clause` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope limits

- Only Abs. 1 is modelled. Abs. 2 (presumption „im Zweifel" with the two Nummern) is not an element of this cluster.
- Abs. 3 (which provisions are covered) is not modelled. Its scope wording is not an input here.
- The §§ 308 and 309 are not part of this cluster.
- The elements are Boolean. The slice states no numeric threshold, so no integer element is declared.
- „Treu und Glauben" (E2) and „klar und verständlich" (E3) are treated as given facts about the provision. No case-law standard is encoded.

## Opposing seats

`seats/verwender.json` (user of the standard terms) and `seats/vertragspartner.json` (contract partner) map the same three core fields.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
