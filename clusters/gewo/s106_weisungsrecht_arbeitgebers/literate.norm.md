# GewO § 106 — Weisungsrecht des Arbeitgebers

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(gewo, § 106, 336782, 337298, 7fc53f8e2dedec00f9f43c8b71e0d043615d0e2be20463c56d5b360846f64bdb) -->
```xml-slice
<Content><P>Der Arbeitgeber kann Inhalt, Ort und Zeit der Arbeitsleistung nach billigem Ermessen näher bestimmen, soweit diese Arbeitsbedingungen nicht durch den Arbeitsvertrag, Bestimmungen einer Betriebsvereinbarung, eines anwendbaren Tarifvertrages oder gesetzliche Vorschriften festgelegt sind. Dies gilt auch hinsichtlich der Ordnung und des Verhaltens der Arbeitnehmer im Betrieb. Bei der Ausübung des Ermessens hat der Arbeitgeber auch auf Behinderungen des Arbeitnehmers Rücksicht zu nehmen.</P></Content>
```

## Scope of the modelled subsection

The slice is one paragraph without an Absatz number. This cluster models its first sentence (Satz 1): the employer's power to specify content, place and time of the work at reasonable discretion, subject to the statutory and contractual limits. The second sentence (order and conduct of employees in the establishment) and the third sentence (consideration of disabilities when exercising discretion) are out of scope and are not modelled.

## Tatbestand → elements

| Element id | Statutory words in the slice | Role |
|---|---|---|
| `bestimmung_inhalt_ort_zeit` | "Der Arbeitgeber kann Inhalt, Ort und Zeit der Arbeitsleistung ... näher bestimmen" | trigger |
| `nicht_im_arbeitsvertrag` | "soweit diese Arbeitsbedingungen nicht durch den Arbeitsvertrag ... festgelegt sind" | condition |
| `nicht_in_bv_tv_oder_gesetz` | "nicht durch ... Bestimmungen einer Betriebsvereinbarung, eines anwendbaren Tarifvertrages oder gesetzliche Vorschriften festgelegt sind" | condition |
| `nach_billigem_ermessen` | "nach billigem Ermessen" | condition |

All four elements are BOOL. The slice states no number, so no integer element and no threshold is modelled.

## Verdict rule

- **Silent:** `bestimmung_inhalt_ort_zeit` is false. No determination of content, place or time is made, so Satz 1 is not engaged.
- **Holds:** `bestimmung_inhalt_ort_zeit` is true and all of `nicht_im_arbeitsvertrag`, `nicht_in_bv_tv_oder_gesetz`, `nach_billigem_ermessen` are true.
- **Negated:** `bestimmung_inhalt_ort_zeit` is true and at least one of the three conditions is false.

## Witnesses (`core.lean`)

- `silent_witness`, `negated_witness`, `holds_witness`: non-empty, decided by kernel evaluation.
- `boundary_witness`: `factsHolds` and `factsNegated` differ only in `nicht_im_arbeitsvertrag`; the verdict flips from Holds to Negated.
- `holds_requires_all_elements` and `silent_requires_no_determination` as general lemmas.

`export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/arbeitgeber.json` (employer) and `seats/arbeitnehmer.json` (employee) both map the four core fields. Each seat question covers every statutory alternative of its element (content, place or time; Betriebsvereinbarung, Tarifvertrag or Gesetz).

## Scope limits

- Only Satz 1 is modelled. Satz 2 (Ordnung und Verhalten der Arbeitnehmer im Betrieb) and Satz 3 (Rücksichtnahme auf Behinderungen) are out of scope.
- The elements are conditions only. The legal consequence (the power to specify) is represented by the verdict `Holds`, not by an input.
- No statement is made on how far the discretion reaches in a given case; `nach_billigem_ermessen` is an input that the user sets.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
