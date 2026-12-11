# StGB § 49 — Besondere gesetzliche Milderungsgründe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 49, 149946, 151228, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>(1) Ist eine Milderung nach dieser Vorschrift vorgeschrieben oder zugelassen, so gilt für die Milderung folgendes: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">An die Stelle von lebenslanger Freiheitsstrafe tritt Freiheitsstrafe nicht unter drei Jahren.</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">Bei zeitiger Freiheitsstrafe darf höchstens auf drei Viertel des angedrohten Höchstmaßes erkannt werden. Bei Geldstrafe gilt dasselbe für die Höchstzahl der Tagessätze.</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">Das erhöhte Mindestmaß einer Freiheitsstrafe ermäßigt sich</LA><LA Size="normal">im Falle eines Mindestmaßes von zehn oder fünf Jahren auf zwei Jahre,</LA><LA Size="normal">im Falle eines Mindestmaßes von drei oder zwei Jahren auf sechs Monate,</LA><LA Size="normal">im Falle eines Mindestmaßes von einem Jahr auf drei Monate,</LA><LA Size="normal">im übrigen auf das gesetzliche Mindestmaß.</LA></DD>     </DL> </P><P>(2) Darf das Gericht nach einem Gesetz, das auf diese Vorschrift verweist, die Strafe nach seinem Ermessen mildern, so kann es bis zum gesetzlichen Mindestmaß der angedrohten Strafe herabgehen oder statt auf Freiheitsstrafe auf Geldstrafe erkennen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 49 Abs. 1 Satz 1 Nr. 3, first case** (the raised minimum term of imprisonment of ten or five years is reduced to two years, as quoted in the slice: "im Falle eines Mindestmaßes von zehn oder fünf Jahren auf zwei Jahre"). All other parts of § 49 are out of scope: Abs. 1 Nr. 1 (lebenslange Freiheitsstrafe), Abs. 1 Nr. 2 (zeitige Freiheitsstrafe and Geldstrafe), Abs. 1 Nr. 3 further cases (three or two years, one year, other minima) and Abs. 2 (court discretion). The consequence words ("ermäßigt sich", "auf zwei Jahre") are not elements; `Holds` means that the consequence applies.

| Element id | Statutory words in the slice | Kind |
|---|---|---|
| `milderung_engaged` (trigger) | "Ist eine Milderung nach dieser Vorschrift vorgeschrieben oder zugelassen" | BOOL |
| `erhoehtes_mindestmass` | "Das erhöhte Mindestmaß einer Freiheitsstrafe" | BOOL |
| `mindestmass_zehn_oder_fuenf_jahre` | "im Falle eines Mindestmaßes von zehn oder fünf Jahren" | BOOL |

Periods in years are modelled as BOOL conditions, not as integers, because the slice states them as years and the brief forbids ENUM or integer counting of years. The alternative "zehn oder fünf" is kept inside one element and both alternatives are covered by the seat questions.

## Verdict rule

- **Silent:** `milderung_engaged` is false. § 49 Abs. 1 is not engaged.
- **Holds:** `milderung_engaged`, `erhoehtes_mindestmass` and `mindestmass_zehn_oder_fuenf_jahre` are all true.
- **Negated:** `milderung_engaged` is true, but at least one of the two raised-minimum conditions is false.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves `silent_witness`, `negated_witness` and `holds_witness` by `decide`. `boundary_witness` compares the Holds vector with the Negated vector, which differ only in `mindestmass_zehn_oder_fuenf_jahre`. Structural theorems: `holds_requires_all_elements` and `silent_requires_no_mitigation`.

`export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and test vectors

Two seats project onto the same three core fields: `seats/staatsanwaltschaft.json` (prosecution) and `seats/verteidigung.json` (defence). `tests/mirror_cases.json` holds six distinct vectors: Holds, three Negated and two Silent. Each element has one isolated flip from the Holds vector (Silent for the trigger, Negated for the two conditions).

## Scope limits

The slice quoted here is the full text of § 49 Abs. 1 and Abs. 2. The model covers only the reduction in the first case of Nr. 3. Whether a particular mitigation provision refers to § 49 (the words "nach dieser Vorschrift") is taken as a Boolean input and is not decided here. The raised minimum of the offence itself is also an input and is not derived from the Besonderer Teil of the StGB.

## Contested doctrine (*Streitstand*)

No contested point is recorded for this subsection. `registers/forks.json` is not edited.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
