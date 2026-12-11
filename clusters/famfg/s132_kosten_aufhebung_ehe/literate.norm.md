# FamFG § 132 — Kosten bei Aufhebung der Ehe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 132, 279665, 280461, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Wird die Aufhebung der Ehe ausgesprochen, sind die Kosten des Verfahrens gegeneinander aufzuheben. Erscheint dies im Hinblick darauf, dass bei der Eheschließung ein Ehegatte allein die Aufhebbarkeit der Ehe gekannt hat oder ein Ehegatte durch arglistige Täuschung oder widerrechtliche Drohung seitens des anderen Ehegatten oder mit dessen Wissen zur Eingehung der Ehe bestimmt worden ist, als unbillig, kann das Gericht die Kosten nach billigem Ermessen anderweitig verteilen.</P><P>(2) Absatz 1 ist nicht anzuwenden, wenn eine Ehe auf Antrag der zuständigen Verwaltungsbehörde oder bei Verstoß gegen § 1306 des Bürgerlichen Gesetzbuchs auf Antrag des Dritten aufgehoben wird.</P><P>(3) Einem minderjährigen Beteiligten können Kosten nicht auferlegt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 132 Abs. 1** (Kostenverteilung bei Aufhebung der Ehe). Satz 1 sets the default (`gegeneinander aufzuheben`) once the annulment is pronounced. Satz 2 contains the conditions under which the court may distribute the costs otherwise (`kann das Gericht die Kosten nach billigem Ermessen anderweitig verteilen`). The modelled `Holds` verdict means that these conditions are met and the court's discretion under Satz 2 is engaged. The consequence itself is not an input element.

Out of scope: Abs. 2 (exclusion of Abs. 1 where the marriage is annulled on the application of the administrative authority or on the application of a third party under § 1306 BGB) and Abs. 3 (no costs imposed on a minor party). Abs. 2 is a further exclusion and is not modelled. Abs. 3 is a separate rule about minors.

The `Erscheint dies … als unbillig` clause is treated as the judgement that the two alternatives of Satz 2 trigger. It is not a separate element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `annulment_pronounced` (trigger) | BOOL | `Wird die Aufhebung der Ehe ausgesprochen` | `annulmentPronounced` |
| `sole_knowledge_of_annullability` | BOOL | `bei der Eheschließung ein Ehegatte allein die Aufhebbarkeit der Ehe gekannt hat` (first alternative) | `soleKnowledgeOfAnnullability` |
| `induced_by_deception_or_duress` | BOOL | `ein Ehegatte durch arglistige Täuschung oder widerrechtliche Drohung seitens des anderen Ehegatten oder mit dessen Wissen zur Eingehung der Ehe bestimmt worden ist` (second alternative) | `inducedByDeceptionOrDuress` |

No element is an integer: the slice states no amount, period or count for this subsection. The two alternatives of Satz 2 are modelled as separate BOOL elements combined by `any`, because each one is a stated alternative.

## Verdict rule

- **`Holds`:** `annulment_pronounced` holds and at least one of `sole_knowledge_of_annullability` or `induced_by_deception_or_duress` holds (`holds` = `all` of the trigger and `any` of the two alternatives). The court may distribute the costs otherwise.
- **`Negated`:** the annulment is pronounced but neither alternative holds. The default in Satz 1 (`gegeneinander aufzuheben`) applies.
- **`Silent`:** the trigger fails. No annulment is pronounced, so § 132 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS132`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `holds_alt_witness`: the second alternative alone gives `Holds`.
- `boundary_witness`: `factsNegated` versus `factsHolds`. Only `sole_knowledge_of_annullability` differs, and the verdict changes from `Negated` to `Holds`.
- `holds_requires_annulment_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_annulment`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_holds_alt_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/ehegatte_a.json` and `seats/ehegatte_b.json` (the two spouses). Each seat asks about both alternatives of Satz 2. `tests/mirror_cases.json` holds all eight input vectors over the three elements. Each vector appears once. The isolated flips from the `Holds` vectors are included: flipping the trigger gives `Silent`, and flipping the only true alternative gives `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 2 are met in the input facts. It does not model how the facts are established, whether a court finds the outcome unbillig in a particular case, the amount of costs, or the procedural rules on the costs of the proceedings.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
