# ZPO § 543 — Zulassungsrevision

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 543, 648985, 649779, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Die Revision findet nur statt, wenn sie <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">das Berufungsgericht in dem Urteil oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">das Revisionsgericht auf Beschwerde gegen die Nichtzulassung</LA></DD> </DL>zugelassen hat.</P><P>(2) Die Revision ist zuzulassen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Rechtssache grundsätzliche Bedeutung hat oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Fortbildung des Rechts oder die Sicherung einer einheitlichen Rechtsprechung eine Entscheidung des Revisionsgerichts erfordert.</LA></DD> </DL>Das Revisionsgericht ist an die Zulassung durch das Berufungsgericht gebunden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **Abs. 1** (Zulassung der Revision durch das Berufungsgericht im Urteil oder durch das Revisionsgericht auf Beschwerde). Abs. 2 (Zulassungsgründe, grundsätzliche Bedeutung und Fortbildung des Rechts) and the binding effect in the last sentence of Abs. 2 are out of scope and are not modelled here.

### Element-by-element mapping

| Element id | Kind | Words of the slice (Abs. 1) | Role |
|---|---|---|---|
| `revision_in_question` | BOOL | "Die Revision findet nur statt, wenn sie" | `trigger` (E1) |
| `berufungsgericht_zugelassen` | BOOL | Nr. 1: "das Berufungsgericht in dem Urteil oder" … "zugelassen hat." | `holds` (E2) |
| `revisionsgericht_zugelassen` | BOOL | Nr. 2: "das Revisionsgericht auf Beschwerde gegen die Nichtzulassung" … "zugelassen hat." | `holds` (E3) |

- `revision_in_question` is the condition that the Revision is the subject of the rule. When it is false, the rule is not engaged and the verdict is Silent.
- `berufungsgericht_zugelassen` is true when the appellate court admitted the Revision in its judgment (Nr. 1).
- `revisionsgericht_zugelassen` is true when the Revision court admitted the Revision on complaint against non-admission (Nr. 2).
- The text joins Nr. 1 and Nr. 2 with "oder" (either one suffices). The holds rule therefore uses `any` over the two admission elements.

### Verdict rule

- **`Silent`:** `revision_in_question` is false. The rule is not engaged.
- **`Holds`:** `revision_in_question` is true and at least one of `berufungsgericht_zugelassen` and `revisionsgericht_zugelassen` is true.
- **`Negated`:** `revision_in_question` is true and neither admission element is true.

### Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS543`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with the Nr. 2 admission absent (Negated) and present (Holds), differing in one element.
- `holds_requires_revision_and_admission` and `silent_requires_no_revision` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

### Scope limits

- Only Abs. 1 is modelled. Abs. 2 is out of scope.
- The elements are conditions of Abs. 1 only. The legal consequence ("findet statt") is not an input element. `Holds` already means that the consequence applies.
- The model does not decide whether a court has admitted the Revision in fact. Each element is a Boolean input for one case.
- No numeric thresholds appear in Abs. 1, so no integer elements are used.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
