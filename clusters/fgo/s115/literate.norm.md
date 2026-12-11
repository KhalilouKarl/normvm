# FGO § 115 Abs. 2 — Zulassung der Revision (Formal Specification)

Formal specification of the operative sentence of `FGO § 115 Abs. 2` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. Modelled subsection: Abs. 2 only. Abs. 1 (Revision against a Finanzgericht judgment) and Abs. 3 (binding effect of the admission) are out of scope for this cluster.

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(fgo, § 115, 132059, 132904, 0ca08cc0abd790da04ce3d8f7707950c8e837234a28a50669a02118729abcafe) -->
```xml-slice
<Content><P>(1) Gegen das Urteil des Finanzgerichts (§ 36 Nr. 1) steht den Beteiligten die Revision an den Bundesfinanzhof zu, wenn das Finanzgericht oder auf Beschwerde gegen die Nichtzulassung der Bundesfinanzhof sie zugelassen hat.</P><P>(2) Die Revision ist nur zuzulassen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Rechtssache grundsätzliche Bedeutung hat,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Fortbildung des Rechts oder die Sicherung einer einheitlichen Rechtsprechung eine Entscheidung des Bundesfinanzhofs erfordert oder</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">ein Verfahrensmangel geltend gemacht wird und vorliegt, auf dem die Entscheidung beruhen kann.</LA></DD> </DL> </P><P>(3) Der Bundesfinanzhof ist an die Zulassung gebunden.</P></Content>
```

## Tatbestand → elements

The operative sentence of Abs. 2 is "Die Revision ist nur zuzulassen, wenn" followed by the three numbered alternatives in the slice. The kernel decides four elements.

| Element id | Statutory words (from the slice) | Kind |
|---|---|---|
| `revision_zulassungsfrage` (trigger) | "Die Revision ist nur zuzulassen" (Abs. 2 Satz 1: the admission question is engaged) | BOOL |
| `grundsaetzliche_bedeutung` | Nr. 1: "die Rechtssache grundsätzliche Bedeutung hat" | BOOL |
| `fortbildung_oder_einheitlichkeit` | Nr. 2: "die Fortbildung des Rechts oder die Sicherung einer einheitlichen Rechtsprechung eine Entscheidung des Bundesfinanzhofs erfordert" | BOOL |
| `verfahrensmangel` | Nr. 3: "ein Verfahrensmangel geltend gemacht wird und vorliegt, auf dem die Entscheidung beruhen kann" | BOOL |

No element is an integer: the slice states no amount, day count or other threshold. The numerals 1 to 3 are list labels, not quantities, so no integer kind is used.

Reading note: the slice lists Nr. 1 and Nr. 2 separated by commas and Nr. 3 after "oder". This cluster reads the three numbered alternatives as disjunctive (any one suffices). This reading is recorded as an open point in the report, not settled here.

Abs. 1 (the Revision right itself) and Abs. 3 (binding effect of the admission on the Bundesfinanzhof) are not modelled.

## Verdict rule

- `trigger`: `revision_zulassungsfrage`. If false, the verdict is **Silent** (the admission question is not engaged).
- `holds`: `revision_zulassungsfrage` **and** (`grundsaetzliche_bedeutung` **or** `fortbildung_oder_einheitlichkeit` **or** `verfahrensmangel`).
- Otherwise: **Negated** (the admission question is engaged and no numbered ground is met).

The verdict is the decision the kernel computes; the `Holds` label means the condition set of Abs. 2 is met. It is not a ruling on any concrete admission decision.

## Witnesses (`core.lean`)

- `silent_witness`: admission question not engaged.
- `negated_witness`: question engaged, Nr. 1 to Nr. 3 all false.
- `holds_witness`: question engaged, Nr. 1 true.
- `boundary_witness`: flipping only Nr. 1 from false to true moves the verdict from Negated to Holds.
- `holds_requires_zulassungsfrage` and `holds_requires_some_ground`: structural lemmas.

`export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope limits

- Only Abs. 2 is modelled. Abs. 1 and Abs. 3 are out of scope.
- The four elements are conditions. The legal consequence of Abs. 2 is not an input.
- The seats `revisionsfuehrer` and `bundesfinanzhof` project the same four elements. They use different wording but identical core fields.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
