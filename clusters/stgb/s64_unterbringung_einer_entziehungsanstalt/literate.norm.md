# StGB § 64 — Unterbringung in einer Entziehungsanstalt

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 64, 184797, 185926, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>Hat eine Person den Hang, alkoholische Getränke oder andere berauschende Mittel im Übermaß zu sich zu nehmen, und wird sie wegen einer rechtswidrigen Tat, die überwiegend auf ihren Hang zurückgeht, verurteilt oder nur deshalb nicht verurteilt, weil ihre Schuldunfähigkeit erwiesen oder nicht auszuschließen ist, so soll das Gericht die Unterbringung in einer Entziehungsanstalt anordnen, wenn die Gefahr besteht, dass sie infolge ihres Hanges erhebliche rechtswidrige Taten begehen wird; der Hang erfordert eine Substanzkonsumstörung, infolge derer eine dauernde und schwerwiegende Beeinträchtigung der Lebensgestaltung, der Gesundheit, der Arbeits- oder der Leistungsfähigkeit eingetreten ist und fortdauert. Die Anordnung ergeht nur, wenn aufgrund tatsächlicher Anhaltspunkte zu erwarten ist, die Person durch die Behandlung in einer Entziehungsanstalt innerhalb der Frist nach § 67d Absatz 1 Satz 1 oder 3 zu heilen oder über eine erhebliche Zeit vor dem Rückfall in den Hang zu bewahren und von der Begehung erheblicher rechtswidriger Taten abzuhalten, die auf ihren Hang zurückgehen.</P></Content>
```

## Tatbestand → elements

This cluster models the single unnumbered paragraph of the pinned slice. The slice contains no further Absatz, and nothing outside it is modelled. The modelled part is the set of conditions in that paragraph (Anordnungsvoraussetzungen). The consequence stated in the paragraph is not an element.

| Element id | Statutory words (from the slice) | Kind |
|---|---|---|
| `hang_intoxicants` (E1) | „den Hang, alkoholische Getränke oder andere berauschende Mittel im Übermaß zu sich zu nehmen" | BOOL |
| `substance_disorder_impairment` (E2) | „der Hang erfordert eine Substanzkonsumstörung, infolge derer eine dauernde und schwerwiegende Beeinträchtigung der Lebensgestaltung, der Gesundheit, der Arbeits- oder der Leistungsfähigkeit eingetreten ist und fortdauert" | BOOL |
| `offence_due_to_hang` (E3) | „einer rechtswidrigen Tat, die überwiegend auf ihren Hang zurückgeht" | BOOL |
| `convicted_or_incapacity` (E4, trigger) | „verurteilt oder nur deshalb nicht verurteilt, weil ihre Schuldunfähigkeit erwiesen oder nicht auszuschließen ist" | BOOL |
| `danger_further_offences` (E5) | „wenn die Gefahr besteht, dass sie infolge ihres Hanges erhebliche rechtswidrige Taten begehen wird" | BOOL |
| `treatment_prospect` (E6) | „Die Anordnung ergeht nur, wenn aufgrund tatsächlicher Anhaltspunkte zu erwarten ist, die Person durch die Behandlung in einer Entziehungsanstalt innerhalb der Frist nach § 67d Absatz 1 Satz 1 oder 3 zu heilen oder über eine erhebliche Zeit vor dem Rückfall in den Hang zu bewahren und von der Begehung erheblicher rechtswidriger Taten abzuhalten, die auf ihren Hang zurückgehen" | BOOL |

No element is an integer. The slice states no number of days, months, years or euro amounts. The „Frist nach § 67d Absatz 1 Satz 1 oder 3" is cited by reference only, and its length is not in the slice. It is therefore not modelled as a number, and it is carried inside E6 as a BOOL condition.

## Verdict rule

- **`Silent`:** E4 fails. No conviction and no incapacity-based non-conviction is present, so § 64 is not engaged.
- **`Holds`:** E4 holds and E1 to E6 all hold. The condition set of the paragraph is met.
- **`Negated`:** E4 holds and at least one of E1 to E3, E5 or E6 fails.

The manifest encodes this as `trigger = convicted_or_incapacity` and `holds = all(E1..E6)`. `export.lean` and `core.lean` implement the same rule.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: E4 absent, all other conditions present.
- `negated_witness`: E4 present, E5 absent (danger), all other conditions present.
- `holds_witness`: all six conditions present.
- `boundary_witness`: the Holds vector and the Negated vector differ in exactly one element, E5 (`dangerFurtherOffences`).
- `holds_requires_all_elements` and `silent_requires_no_conviction` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds eight cases: the Holds vector, one isolated flip per element (five Negated flips, and one Silent flip for the trigger E4), and the all-absent vector (Silent).

## Opposing seats

Two seats project onto the same six core fields: `seats/staatsanwaltschaft.json` (prosecution) and `seats/verteidigung.json` (defence). Each seat question covers every statutory alternative of its element, including „verurteilt oder nur deshalb nicht verurteilt" for E4, the four areas of impairment for E2, and „zu heilen oder ... zu bewahren ... und ... abzuhalten" for E6.

## Scope and limits

- Only the conditions of the slice are modelled. The consequence sentence („soll das Gericht die Unterbringung ... anordnen") is not an input.
- Factual findings (the existence of the Hang, causation, danger, prognosis) are Boolean inputs. The cluster does not decide them.
- The cluster does not model the period under § 67d, any other section, or the procedural path to a judgment.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
