# ZPO § 701 — Wegfall der Wirkung des Mahnbescheids

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 701, 744538, 744912, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Ist Widerspruch nicht erhoben und beantragt der Antragsteller den Erlass des Vollstreckungsbescheids nicht binnen einer sechsmonatigen Frist, die mit der Zustellung des Mahnbescheids beginnt, so fällt die Wirkung des Mahnbescheids weg. Dasselbe gilt, wenn der Vollstreckungsbescheid rechtzeitig beantragt ist, der Antrag aber zurückgewiesen wird.</P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 701** in its single paragraph, both sentences of the slice above. Sentence 1 sets the rule (`Ist Widerspruch nicht erhoben und beantragt der Antragsteller den Erlass des Vollstreckungsbescheids nicht binnen einer sechsmonatigen Frist ... so fällt die Wirkung des Mahnbescheids weg.`). Sentence 2 (`Dasselbe gilt, wenn der Vollstreckungsbescheid rechtzeitig beantragt ist, der Antrag aber zurückgewiesen wird.`) is a second case with the same consequence and is modelled as the alternative in `holds`. The consequence (`fällt die Wirkung des Mahnbescheids weg`) is not an input element.

Out of scope: the start of the six-month period (`die mit der Zustellung des Mahnbescheids beginnt`), which is not modelled as a separate element, and the procedural content of the Vollstreckungsbescheid and the Widerspruch.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `widerspruch_nicht_erhoben` (trigger) | BOOL | `Ist Widerspruch nicht erhoben` | `widerspruchNichtErhoben` |
| `antrag_binnen_sechs_monaten` | BOOL | `beantragt der Antragsteller den Erlass des Vollstreckungsbescheids nicht binnen einer sechsmonatigen Frist` (negated in `holds`) | `antragBinnenSechsMonaten` |
| `antrag_zurueckgewiesen` | BOOL | `rechtzeitig beantragt ist, der Antrag aber zurückgewiesen wird` (Satz 2) | `antragZurueckgewiesen` |

No element is an integer: the period is stated in months (`sechsmonatig`), so it is modelled as the Boolean `antrag_binnen_sechs_monaten` and not as a day count.

## Verdict rule

- **`Holds`:** the trigger holds and either `antrag_binnen_sechs_monaten` does not hold (Satz 1), or `antrag_binnen_sechs_monaten` and `antrag_zurueckgewiesen` both hold (Satz 2). `holds` = `any` of `not antrag_binnen_sechs_monaten` and `all` of the two.
- **`Negated`:** the trigger holds, but the application was made within the period and is not rejected.
- **`Silent`:** the trigger fails (an objection was raised), so § 701 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS701`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsHolds` (no objection, no application within the period) versus `factsNegated` (no objection, timely application not rejected). The timeliness fact differs; the verdict changes from `Holds` to `Negated`.
- `holds_requires_trigger`: `Holds` forces the trigger and that either the application was not made within the period or the timely application was rejected.
- `silent_requires_objection`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). `tests/mirror_cases.json` holds eight cases covering all eight truth assignments of the three elements: `Holds` (three cases), `Negated` (one case), `Silent` (four cases, including the isolated trigger flips from `Holds`).

## Scope and limits

The verdict only states whether the conditions of § 701 are met in the input facts. It does not model how the facts are established, when the six-month period starts, or the legal effects of the Vollstreckungsbescheid or of a rejection.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
