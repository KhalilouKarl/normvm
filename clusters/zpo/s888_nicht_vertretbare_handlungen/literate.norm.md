# ZPO § 888 — Nicht vertretbare Handlungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 888, 1060138, 1060923, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Kann eine Handlung durch einen Dritten nicht vorgenommen werden, so ist, wenn sie ausschließlich von dem Willen des Schuldners abhängt, auf Antrag von dem Prozessgericht des ersten Rechtszuges zu erkennen, dass der Schuldner zur Vornahme der Handlung durch Zwangsgeld und für den Fall, dass dieses nicht beigetrieben werden kann, durch Zwangshaft oder durch Zwangshaft anzuhalten sei. Das einzelne Zwangsgeld darf den Betrag von 25 000 Euro nicht übersteigen. Für die Zwangshaft gelten die Vorschriften des Zweiten Abschnitts über die Haft entsprechend.</P><P>(2) Eine Androhung der Zwangsmittel findet nicht statt.</P><P>(3) Diese Vorschriften kommen im Falle der Verurteilung zur Leistung von Diensten aus einem Dienstvertrag nicht zur Anwendung.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 888 Abs. 1 Satz 1** (Anhalten des Schuldners zur Vornahme einer Handlung durch Zwangsgeld oder Zwangshaft, wenn die Handlung nicht durch einen Dritten vorgenommen werden kann und vom Willen des Schuldners abhängt, auf Antrag). The consequence words (`zu erkennen`, `anzuhalten`, `Zwangsgeld`, `Zwangshaft`) are not input elements; `Holds` means that the consequence applies.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `act_not_by_third_party` (trigger) | BOOL | `Kann eine Handlung durch einen Dritten nicht vorgenommen werden` | `actNotByThirdParty` |
| `depends_solely_on_debtor_will` | BOOL | `wenn sie ausschließlich von dem Willen des Schuldners abhängt` | `dependsSolelyOnDebtorWill` |
| `on_application` | BOOL | `auf Antrag` | `onApplication` |

No element is an integer. The amount limit in Satz 2 (`Das einzelne Zwangsgeld darf den Betrag von 25 000 Euro nicht übersteigen.`) constrains the amount of the consequence, not a condition of the rule, and is therefore not modelled.

## Verdict rule

- **`Holds`:** the trigger holds, the act depends solely on the debtor's will, and the decision is on application (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the act does not depend solely on the debtor's will, or no application is made.
- **`Silent`:** the trigger fails. The act can be performed by a third party, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS888`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same act with all conditions met, `Holds`, versus the same act without the debtor-will condition, `Negated`. Only `depends_solely_on_debtor_will` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_trigger_false`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/party_a.json` (Gläubiger, Antragsteller) and `seats/party_b.json` (Schuldner, Antragsgegner). `tests/mirror_cases.json` holds eight cases covering all eight Boolean vectors: `Holds`, `Silent` (trigger absent, three variants), `Negated` (one debtor-will failure, one application failure, and both failing together). Each single-element flip from the `Holds` vector is included: the trigger flip gives `Silent`, the other flips give `Negated`.

## Scope and limits

Modelled: § 888 Abs. 1 Satz 1 only. Out of scope: Abs. 1 Satz 2 (amount limit of 25 000 Euro per Zwangsgeld, a limit on the consequence), Abs. 1 Satz 3 (cross-reference to the Zwangshaft provisions of the Zweiter Abschnitt), Abs. 2 (no prior threat of coercive measures), and Abs. 3 (exclusion for judgments on services under a Dienstvertrag), which belongs to a different paragraph than the modelled sentence.

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, whether an act is in fact non-fungible, or the amount or execution of any coercive measure.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
