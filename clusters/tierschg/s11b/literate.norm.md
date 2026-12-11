# TierSchG § 11b — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tierschg, § 11b, 88741, 91033, 97f1c4bf8cf136d3e5646dfa27a911e8d8df0e7dce8729f48e4642db90b93c1c) -->
```xml-slice
<Content><P>(1) Es ist verboten, Wirbeltiere zu züchten oder durch biotechnische Maßnahmen zu verändern, soweit im Falle der Züchtung züchterische Erkenntnisse oder im Falle der Veränderung Erkenntnisse, die Veränderungen durch biotechnische Maßnahmen betreffen, erwarten lassen, dass als Folge der Zucht oder Veränderung <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei der Nachzucht, den biotechnisch veränderten Tieren selbst oder deren Nachkommen erblich bedingt Körperteile oder Organe für den artgemäßen Gebrauch fehlen oder untauglich oder umgestaltet sind und hierdurch Schmerzen, Leiden oder Schäden auftreten oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">bei den Nachkommen <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">mit Leiden verbundene erblich bedingte Verhaltensstörungen auftreten,</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">jeder artgemäße Kontakt mit Artgenossen bei ihnen selbst oder einem Artgenossen zu Schmerzen oder vermeidbaren Leiden oder Schäden führt oder</LA></DD><DT>c)</DT><DD Font="normal"><LA Size="normal">die Haltung nur unter Schmerzen oder vermeidbaren Leiden möglich ist oder zu Schäden führt.</LA></DD></DL></LA></DD></DL></P><P>(2) Die zuständige Behörde kann das Unfruchtbarmachen von Wirbeltieren anordnen, soweit züchterische Erkenntnisse oder Erkenntnisse, die Veränderungen durch biotechnische Maßnahmen betreffen, erwarten lassen, dass deren Nachkommen Störungen oder Veränderungen im Sinne des Absatzes 1 zeigen werden.</P><P>(3) Die Absätze 1 und 2 gelten nicht für durch Züchtung oder biotechnische Maßnahmen veränderte Wirbeltiere, die für wissenschaftliche Zwecke notwendig sind.</P><P>(4) Das Bundesministerium wird ermächtigt, durch Rechtsverordnung mit Zustimmung des Bundesrates <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die erblich bedingten Veränderungen und Verhaltensstörungen nach Absatz 1 näher zu bestimmen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">das Züchten mit Wirbeltieren bestimmter Arten, Rassen und Linien zu verbieten oder zu beschränken, wenn dieses Züchten zu Verstößen gegen Absatz 1 führen kann.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 11b Abs. 1** (Verbot der Zucht und der biotechnischen Veränderung von Wirbeltieren, soweit bestimmte erblich bedingte Folgen erwartet werden). Sentence structure of Abs. 1: the conduct (`Wirbeltiere zu züchten oder durch biotechnische Maßnahmen zu verändern`), the expectation qualifier (`soweit ... erwarten lassen, dass als Folge der Zucht oder Veränderung`), and the two alternatives Nr. 1 and Nr. 2 (with a, b, c). The qualifier `erwarten lassen` is carried into the labels of the two expectation elements. The prohibition (`ist verboten`) is the legal consequence and is not an input element.

Out of scope: Abs. 2 (ordering of sterilisation by the competent authority), Abs. 4 (ordinance powers of the Bundesministerium). Abs. 3 is consulted only for its exception to Abs. 1 (`Die Absätze 1 und 2 gelten nicht ... die für wissenschaftliche Zwecke notwendig sind`); the Abs. 2 part of that sentence is not modelled.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `breeding_or_modification` (trigger) | BOOL | `Wirbeltiere zu züchten oder durch biotechnische Maßnahmen zu verändern` | `trigger` |
| `nr1_bodily_defect` | BOOL | `bei der Nachzucht, den biotechnisch veränderten Tieren selbst oder deren Nachkommen erblich bedingt Körperteile oder Organe für den artgemäßen Gebrauch fehlen oder untauglich oder umgestaltet sind und hierdurch Schmerzen, Leiden oder Schäden auftreten` (Nr. 1), within `soweit ... erwarten lassen` | disjunct in `holds` |
| `nr2_offspring_defect` | BOOL | `bei den Nachkommen` with a) `mit Leiden verbundene erblich bedingte Verhaltensstörungen auftreten`, b) `jeder artgemäße Kontakt mit Artgenossen ... zu Schmerzen oder vermeidbaren Leiden oder Schäden führt`, c) `die Haltung nur unter Schmerzen oder vermeidbaren Leiden möglich ist oder zu Schäden führt` (Nr. 2 a-c, one element with three alternatives) | disjunct in `holds` |
| `scientific_purpose_exception` | BOOL | `Die Absätze 1 und 2 gelten nicht für ... Wirbeltiere, die für wissenschaftliche Zwecke notwendig sind` (Abs. 3) | negated in `holds` |

No element is an integer: the slice states no amount, period or count for Abs. 1. The alternatives of Nr. 2 (a, b, c) are kept in one BOOL element, because they are alternatives of one expected offspring condition; each alternative is asked in the seat questions.

## Verdict rule

- **`Holds`:** `breeding_or_modification` holds, at least one of `nr1_bodily_defect` or `nr2_offspring_defect` holds, and `scientific_purpose_exception` does not hold (`holds` = `all` of the trigger, `any` of the two expectation elements, and `not` of the exception).
- **`Negated`:** the trigger holds but no expected defect is affirmed, or the exception applies.
- **`Silent`:** the trigger fails. No breeding or modification takes place, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.TierschgS11b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same breeding with a Nr. 1 expectation, `Holds`, versus the same case with the Abs. 3 scientific-purpose exception present, `Negated`. Only `scientific_purpose_exception` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, at least one expectation element, and the absence of the exception.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/zuechter.json` (Züchter oder Veränderer) and `seats/behoerde.json` (Zuständige Behörde). Each seat question for Nr. 2 names all three alternatives a, b and c. `tests/mirror_cases.json` holds seven cases: three `Holds` (Nr. 1 only, Nr. 2 only, both), two `Silent` (trigger absent, and the trigger flip from the Nr. 1 `Holds` vector), and two `Negated` (no expected defect, and the Abs. 3 exception present).

Isolated flips from the Nr. 1 `Holds` vector: flipping the trigger gives `Silent` (case C6); flipping `nr1_bodily_defect` gives `Negated` (case C4); flipping `scientific_purpose_exception` gives `Negated` (case C5). Flipping `nr2_offspring_defect` from `false` to `true` gives `Holds` (case C3), not `Negated`, because `nr1_bodily_defect` or `nr2_offspring_defect` each suffice under the `any` in `holds`; this is the same vector as case C3 and is not duplicated.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, whether an expectation is justified, which hereditary changes are specified by ordinance under Abs. 4, or any administrative order under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
