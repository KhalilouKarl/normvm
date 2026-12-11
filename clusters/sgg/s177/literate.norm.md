# SGG § 177 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 177, 212801, 213104, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>Entscheidungen des Landessozialgerichts, seines Vorsitzenden oder des Berichterstatters können vorbehaltlich des § 160a Abs. 1 dieses Gesetzes und des § 17a Abs. 4 Satz 4 des Gerichtsverfassungsgesetzes nicht mit der Beschwerde an das Bundessozialgericht angefochten werden.</P></Content>
```

## Modelled rule

The slice is a single sentence without Absatz numbering. The whole sentence is the one operative rule that is modelled. It states that decisions of the Landessozialgericht, its Vorsitzender or its Berichterstatter cannot be challenged by Beschwerde to the Bundessozialgericht, subject to two reservations.

## Tatbestand → elements

| Element id | Words of the slice | Kind |
|---|---|---|
| `lsg_entscheidung` (E1, trigger) | "Entscheidungen des Landessozialgerichts, seines Vorsitzenden oder des Berichterstatters" | BOOL |
| `beschwerde_an_bsg` (E2) | "nicht mit der Beschwerde an das Bundessozialgericht angefochten werden" | BOOL |
| `vorbehalt_160a_abs1` (E3) | "vorbehaltlich des § 160a Abs. 1 dieses Gesetzes" | BOOL |
| `vorbehalt_17a_abs4_satz4_gvg` (E4) | "und des § 17a Abs. 4 Satz 4 des Gerichtsverfassungsgesetzes" | BOOL |

No integer elements are used, because the slice states no numbers that act as thresholds.

E2 is modelled as the condition that the challenge is a Beschwerde to the Bundessozialgericht. The bar in the norm applies only to that kind of challenge. E3 and E4 record whether the case falls under one of the reservations named in the sentence.

## Verdict rule

- **`Silent`:** E1 does not hold. The LSG, its Vorsitzender or its Berichterstatter has not issued the decision, so § 177 is not engaged (`trigger` false).
- **`Holds`:** E1 holds, E2 holds, and neither E3 nor E4 holds. The consequence named in the norm applies: the decision is not challenged by Beschwerde to the Bundessozialgericht.
- **`Negated`:** E1 holds, but E2 fails, or E3 holds, or E4 holds. The bar in the norm does not apply to this challenge.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the base case (no reservation, `Holds`) versus the same case with the reservation of § 160a Abs. 1 (`Negated`), differing in E3 only.
- `holds_requires_elements` and `silent_requires_no_lsg_decision` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

Two seats project onto the same `sgg_s177` record: `seats/klaeger.json` (complainant) and `seats/beklagter.json` (opposing party). Each seat maps the four core fields. Each question covers every alternative named in the element it maps to: E1 asks about the Landessozialgericht, its Vorsitzender and its Berichterstatter.

`tests/mirror_cases.json` holds seven cases. These are the Holds base case, the all-false Silent case, one isolated flip per element (E1 gives Silent, E2, E3 and E4 give Negated), and a case with both reservations set (Negated).

## Scope limits

- Only the one sentence of § 177 SGG is modelled. Other sections of the SGG are out of scope.
- The content of § 160a Abs. 1 SGG and of § 17a Abs. 4 Satz 4 GVG is not modelled. Both appear here only as named reservations, represented by the BOOL elements E3 and E4.
- The model does not decide whether a particular challenge is a Beschwerde or another remedy. E2 takes that classification as an input.
- No doctrinal split (*Streitstand*) was identified in this sentence, so no entry was made in `registers/forks.json`.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
