# PStG § 48 — Berichtigung auf Anordnung des Gerichts

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(pstg, § 48, 100087, 100459, 747253b1b7c3774ad3ae5afd15859cdb3120efb50ca9b541e75ddf502b8a4c1e) -->
```xml-slice
<Content><P>(1) Außer in den Fällen des § 47 darf ein abgeschlossener Registereintrag nur auf Anordnung des Gerichts berichtigt werden. Die Anordnung kann auch Fälle des § 47 umfassen.</P><P>(2) Den Antrag auf Anordnung der Berichtigung können alle Beteiligten, das Standesamt und die Aufsichtsbehörde stellen. Sie sind vor der Entscheidung zu hören.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 48 Abs. 1 Satz 1** (Berichtigung eines abgeschlossenen Registereintrags nur auf Anordnung des Gerichts, außer in den Fällen des § 47). The other parts are out of scope: § 48 Abs. 1 Satz 2 (Anordnung kann auch Fälle des § 47 umfassen) and § 48 Abs. 2 (Antragsrecht und Anhörung). The legal consequence of Satz 1 (die Berichtigung darf nur auf Anordnung des Gerichts erfolgen) is not an element; `Holds` means that the consequence applies.

Abs. 2 was considered and not modelled: its only conditions are the Antragsrecht (one element) and the Anhörung, which is a duty of the decision-maker and therefore not an input. That gives too few conditions for six distinct test vectors.

Abs. 1 was modelled with the § 47 exception as a carve-out in the trigger, not as a disjunction in `holds`. A disjunction (`any`: § 47 case or court order) would make a single-element flip from the Holds vector unable to yield Negated in both directions.

| Element id | Words of the slice (Abs. 1 Satz 1) | Kind | Role |
|---|---|---|---|
| `abgeschlossener_registereintrag` | „ein abgeschlossener Registereintrag“ („berichtigt werden“) | BOOL | `trigger` (part), condition in `holds` |
| `fall_des_47` | „Außer in den Fällen des § 47“ | BOOL | `trigger` (negated, carve-out), condition in `holds` (negated) |
| `gerichtsanordnung` | „nur auf Anordnung des Gerichts“ | BOOL | condition in `holds` |

The slice states no number in Abs. 1 Satz 1, so no integer element is used.

## Verdict rule

- **`Silent`:** the rule is not engaged. That is the case when no closed register entry is to be corrected (`abgeschlossener_registereintrag` false), or when the case falls under § 47 (`fall_des_47` true).
- **`Holds`:** the trigger is true (closed entry, not a § 47 case), and `gerichtsanordnung` is true.
- **`Negated`:** the trigger is true, and `gerichtsanordnung` is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, one Negated (which is also the isolated flip of `gerichtsanordnung`), two Silent from trigger and carve-out, one isolated flip of the trigger element, and one isolated flip of `fall_des_47` from the Holds vector. The flip of `fall_des_47` gives Silent, not Negated, because the § 47 element sits in the trigger.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `gerichtsanordnung` set to false, which gives Negated.
- `carve_out_boundary_witness`: the Holds case with only `fall_des_47` set to true, which gives Silent.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/beteiligte_person.json` (Berichtigungsbegehren) and `seats/standesamt.json` (Registerführung) map the same three core fields. The § 47 question on both seats names the case of § 47 as the only alternative of the carve-out. The court-order question asks about the existing order (Anordnung des Gerichts), not about the Antrag.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
