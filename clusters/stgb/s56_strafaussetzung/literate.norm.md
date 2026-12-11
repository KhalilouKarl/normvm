# StGB § 56 — Strafaussetzung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 56, 158222, 159638, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>(1) Bei der Verurteilung zu Freiheitsstrafe von nicht mehr als einem Jahr setzt das Gericht die Vollstreckung der Strafe zur Bewährung aus, wenn zu erwarten ist, daß der Verurteilte sich schon die Verurteilung zur Warnung dienen lassen und künftig auch ohne die Einwirkung des Strafvollzugs keine Straftaten mehr begehen wird. Dabei sind namentlich die Persönlichkeit des Verurteilten, sein Vorleben, die Umstände seiner Tat, sein Verhalten nach der Tat, seine Lebensverhältnisse und die Wirkungen zu berücksichtigen, die von der Aussetzung für ihn zu erwarten sind.</P><P>(2) Das Gericht kann unter den Voraussetzungen des Absatzes 1 auch die Vollstreckung einer höheren Freiheitsstrafe, die zwei Jahre nicht übersteigt, zur Bewährung aussetzen, wenn nach der Gesamtwürdigung von Tat und Persönlichkeit des Verurteilten besondere Umstände vorliegen. Bei der Entscheidung ist namentlich auch das Bemühen des Verurteilten, den durch die Tat verursachten Schaden wiedergutzumachen, zu berücksichtigen.</P><P>(3) Bei der Verurteilung zu Freiheitsstrafe von mindestens sechs Monaten wird die Vollstreckung nicht ausgesetzt, wenn die Verteidigung der Rechtsordnung sie gebietet.</P><P>(4) Die Strafaussetzung kann nicht auf einen Teil der Strafe beschränkt werden. Sie wird durch eine Anrechnung von Untersuchungshaft oder einer anderen Freiheitsentziehung nicht ausgeschlossen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 56 Abs. 1 Satz 1** (Strafaussetzung bei Freiheitsstrafe von nicht mehr als einem Jahr). Abs. 2, Abs. 3 and Abs. 4 are out of scope and are not modelled in this cluster.

The Abs. 1 condition sentence is split into four elements. Each element is one condition; the consequence (Aussetzung der Vollstreckung zur Bewährung) is not an element. `Holds` means the consequence applies.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `verurteilung_freiheitsstrafe` | BOOL | "Bei der Verurteilung zu Freiheitsstrafe" | trigger |
| `hoechstens_ein_jahr` | BOOL | "von nicht mehr als einem Jahr" | condition |
| `prognose_warnung` | BOOL | "wenn zu erwarten ist, daß der Verurteilte sich schon die Verurteilung zur Warnung dienen lassen" | condition (prognosis, part 1) |
| `prognose_keine_straftaten` | BOOL | "und künftig auch ohne die Einwirkung des Strafvollzugs keine Straftaten mehr begehen wird" | condition (prognosis, part 2) |

Kind choice: the one-year bound is a period in years, so it is a BOOL element ("nicht mehr als einem Jahr" holds or does not hold). No integer element is used, because the slice states no day, EUR or basis-point amount in Abs. 1. The prognosis conditions are qualitative and are BOOL.

Not modelled as separate elements: the list of factors "Persönlichkeit des Verurteilten, sein Vorleben, ..." that the court takes into account in Abs. 1 Satz 2. These are weighing factors rather than a yes/no condition in the slice.

## Verdict rule

- **`trigger`**: `verurteilung_freiheitsstrafe`. If false, the verdict is `Silent` (Abs. 1 is not engaged).
- **`holds`**: `all` of `verurteilung_freiheitsstrafe`, `hoechstens_ein_jahr`, `prognose_warnung`, `prognose_keine_straftaten`.
- Trigger true and at least one condition false: `Negated`.

`core.lean` and `export.lean` implement the same rule as `section56Verdict` and `evalVerdict`. `scripts/verify_tatbestand.py` checks the Rust kernel against the Lean export on an exhaustive Boolean sweep.

## Witnesses

- `holds_witness`: all four conditions true, verdict `Holds`.
- `negated_witness`: a sentence above one year (`hoechstens_ein_jahr` false, others true), verdict `Negated`.
- `silent_witness`: no imprisonment sentence, verdict `Silent`.
- `boundary_witness`: the same conviction with `hoechstens_ein_jahr` true (`Holds`) and false (`Negated`). The only difference is the one-year condition.
- `holds_requires_all_elements` and `silent_requires_no_sentence` as general lemmas.

`tests/mirror_cases.json` holds seven cases: C1 Holds (all true), C2 Silent (trigger flipped alone), C3 to C5 Negated (each condition flipped alone), C6 Silent (all false), C7 Negated (one-year condition and both prognosis conditions false).

## Opposing seats

- `seats/party_a.json`: Staatsanwaltschaft (prosecution). Four questions, one per element.
- `seats/party_b.json`: verurteilte Person (convicted person). Four questions, one per element, with the same element coverage.

Both seats map exactly the four element ids in `field_mappings`.

## Scope and limits

- Only Abs. 1 Satz 1 is modelled. The verdict says nothing about Abs. 2 (höhere Freiheitsstrafe bis zwei Jahre bei besonderen Umständen), Abs. 3 (Ausschluss bei mindestens sechs Monaten, wenn die Verteidigung der Rechtsordnung es gebietet) or Abs. 4 (Teilaussetzung und Anrechnung).
- A `Holds` verdict means only that the four modelled Abs. 1 conditions are met as Boolean inputs. It does not decide the court's weighing of the Abs. 1 Satz 2 factors, nor whether a suspension is granted in a given case.
- Facts such as the prognosis are inputs. The cluster does not decide how a court establishes them.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
