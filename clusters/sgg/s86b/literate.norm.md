# SGG § 86b — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 86b, 127061, 129107, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Das Gericht der Hauptsache kann auf Antrag <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">in den Fällen, in denen Widerspruch oder Anfechtungsklage aufschiebende Wirkung haben, die sofortige Vollziehung ganz oder teilweise anordnen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">in den Fällen, in denen Widerspruch oder Anfechtungsklage keine aufschiebende Wirkung haben, die aufschiebende Wirkung ganz oder teilweise anordnen,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">in den Fällen des § 86a Abs. 3 die sofortige Vollziehung ganz oder teilweise wiederherstellen.</LA></DD></DL>Ist der Verwaltungsakt im Zeitpunkt der Entscheidung schon vollzogen oder befolgt worden, kann das Gericht die Aufhebung der Vollziehung anordnen. Die Wiederherstellung der aufschiebenden Wirkung oder die Anordnung der sofortigen Vollziehung kann mit Auflagen versehen oder befristet werden. Das Gericht der Hauptsache kann auf Antrag die Maßnahmen jederzeit ändern oder aufheben.</P><P>(2) Soweit ein Fall des Absatzes 1 nicht vorliegt, kann das Gericht der Hauptsache auf Antrag eine einstweilige Anordnung in Bezug auf den Streitgegenstand treffen, wenn die Gefahr besteht, dass durch eine Veränderung des bestehenden Zustands die Verwirklichung eines Rechts des Antragstellers vereitelt oder wesentlich erschwert werden könnte. Einstweilige Anordnungen sind auch zur Regelung eines vorläufigen Zustands in Bezug auf ein streitiges Rechtsverhältnis zulässig, wenn eine solche Regelung zur Abwendung wesentlicher Nachteile nötig erscheint. Das Gericht der Hauptsache ist das Gericht des ersten Rechtszugs und, wenn die Hauptsache im Berufungsverfahren anhängig ist, das Berufungsgericht. Die §§ 920, 921, 923, 926, 928, 929 Absatz 1 und 3, die §§ 930 bis 932, 938, 939 und 945 der Zivilprozessordnung gelten entsprechend.</P><P>(3) Die Anträge nach den Absätzen 1 und 2 sind schon vor Klageerhebung zulässig.</P><P>(4) Das Gericht entscheidet durch Beschluss.</P></Content>
```

## Tatbestand → elements

Formal specification of `SGG § 86b Abs. 1 Satz 1` (Nr. 1 bis 3) in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides three conjunctive conditions of the court's power to order, or restore, immediate enforcement and suspensive effect on application.

### Modelled subsection

Only **Abs. 1 Satz 1, Nr. 1 bis 3** is modelled. Out of scope: Abs. 1 Satz 2 (Aufhebung der Vollziehung, Auflagen, Befristung, Änderung), Abs. 2 (einstweilige Anordnung), Abs. 3 (Antrag vor Klageerhebung) and Abs. 4 (Beschluss).

### Element mapping (slice words → element id)

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `case_nr_1_to_3` | BOOL | "in den Fällen, in denen Widerspruch oder Anfechtungsklage aufschiebende Wirkung haben" (Nr. 1); "in den Fällen, in denen Widerspruch oder Anfechtungsklage keine aufschiebende Wirkung haben" (Nr. 2); "in den Fällen des § 86a Abs. 3" (Nr. 3) | E1, trigger |
| `application_filed` | BOOL | "auf Antrag" | E2 |
| `main_proceedings_court` | BOOL | "Das Gericht der Hauptsache kann" | E3 |

No integer element is declared. The modelled sentence states no numeric threshold, only section and paragraph references.

### Verdict rule

- **`Silent`:** E1 (`case_nr_1_to_3`) is false. None of Nr. 1 to 3 applies, so Abs. 1 is not engaged.
- **`Holds`:** E1, E2 and E3 all hold.
- **`Negated`:** E1 holds but at least one of E2 or E3 fails.

`Holds` records that the conditions of Abs. 1 Satz 1 are met. The discretion expressed by "kann" is not modelled.

### Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: E2 flipped from false to true with E1 and E3 unchanged, moving the verdict from `Negated` to `Holds`.
- `holds_requires_all_elements` and `silent_requires_no_case` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

### Mirror cases and opposing seats

`tests/mirror_cases.json` holds six fixtures. Three isolated boundary cases flip exactly one element of the Holds vector: C2 flips E1 (Silent), C3 flips E2 (Negated), C4 flips E3 (Negated). C1 is the Holds vector, C5 is the all-false vector and C6 is a Negated vector with E2 and E3 both false.

Two seats project onto the same three core fields: `seats/antragsteller.json` and `seats/antragsgegner.json`. The E1 question lists all three alternatives of the slice (Nr. 1, Nr. 2 and Nr. 3).

### Scope limits

- Only the three conditions above are inputs. The consequence "anordnen" or "wiederherstellen" is not an input; `Holds` means it applies.
- The Abs. 1 power is a discretionary "kann" power; the verdict does not decide its exercise.
- The cross-reference to § 86a Abs. 3 is taken as the label of Nr. 3 and is not itself modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
