# ZPO § 711 — Abwendungsbefugnis

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 711, 761636, 762143, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>In den Fällen des § 708 Nr. 4 bis 11 hat das Gericht auszusprechen, dass der Schuldner die Vollstreckung durch Sicherheitsleistung oder Hinterlegung abwenden darf, wenn nicht der Gläubiger vor der Vollstreckung Sicherheit leistet. § 709 Satz 2 gilt entsprechend, für den Schuldner jedoch mit der Maßgabe, dass Sicherheit in einem bestimmten Verhältnis zur Höhe des auf Grund des Urteils vollstreckbaren Betrages zu leisten ist. Für den Gläubiger gilt § 710 entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: the slice has no Absatz numbering. It contains one operative sentence, the court's declaration that the debtor may avert enforcement. This cluster models that sentence (the first sentence of the slice). The second sentence (`§ 709 Satz 2` entsprechend, security in a fixed ratio to the enforceable amount) and the third sentence (`§ 710` entsprechend for the creditor) are out of scope and are not modelled.

| Element | Words of the slice | Kind |
|---|---|---|
| `case_under_708_nr_4_to_11` | "In den Fällen des § 708 Nr. 4 bis 11" | BOOL (trigger) |
| `creditor_provided_security` | "wenn nicht der Gläubiger vor der Vollstreckung Sicherheit leistet" (the condition is that the creditor has provided security before enforcement) | BOOL |

The slice states no amount, day count or ratio that the model would need as an integer, so no integer element is declared. The ratio in the second sentence is not modelled.

## Verdict rule

- **`Silent`:** `case_under_708_nr_4_to_11` is false. The sentence does not apply.
- **`Holds`:** the case falls under § 708 Nr. 4 to 11 and the creditor has not provided security before enforcement. The condition of the sentence is met.
- **`Negated`:** the case falls under § 708 Nr. 4 to 11 and the creditor has provided security before enforcement. The condition of the sentence is not met.

Formally: `trigger = case_under_708_nr_4_to_11`, `holds = all [case_under_708_nr_4_to_11, not creditor_provided_security]`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: flipping one element changes the verdict. Holds to Negated when the creditor's security flag is set. Holds to Silent when the case flag is cleared.
- `holds_requires_case_and_no_security` and `silent_requires_no_case` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and mirror invariance

Two seats project onto the same two core fields: `seats/glaeubiger.json` (creditor) and `seats/schuldner.json` (debtor). Both map the same two elements under distinct terminology.

`tests/mirror_cases.json` holds seven fixtures covering Holds, Negated and Silent, including single-element flips between them.

## Scope limits

- § 708 Nr. 4 to 11 is taken as one membership flag. The model does not separate the individual Nummern and does not check which Nummer applies.
- The security ratio in `§ 709 Satz 2` and the rule for the creditor in `§ 710` are not modelled.
- No Streitstand is recorded in `registers/forks.json`, because the slice raises no doctrinal split that this cluster decides.


> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
