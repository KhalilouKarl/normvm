# ZPO § 181 — Ersatzzustellung durch Niederlegung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 181, 334415, 335555, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Ist die Zustellung nach § 178 Abs. 1 Nr. 3 oder § 180 nicht ausführbar, kann das zuzustellende Schriftstück auf der Geschäftsstelle des Amtsgerichts, in dessen Bezirk der Ort der Zustellung liegt, niedergelegt werden. Wird die Post mit der Ausführung der Zustellung beauftragt, ist das zuzustellende Schriftstück am Ort der Zustellung oder am Ort des Amtsgerichts bei einer von der Post dafür bestimmten Stelle niederzulegen. Über die Niederlegung ist eine schriftliche Mitteilung auf dem vorgesehenen Formular unter der Anschrift der Person, der zugestellt werden soll, in der bei gewöhnlichen Briefen üblichen Weise abzugeben oder, wenn das nicht möglich ist, an der Tür der Wohnung, des Geschäftsraums oder der Gemeinschaftseinrichtung anzuheften. Das Schriftstück gilt mit der Abgabe der schriftlichen Mitteilung als zugestellt. Der Zusteller vermerkt auf dem Umschlag des zuzustellenden Schriftstücks das Datum der Zustellung.</P><P>(2) Das niedergelegte Schriftstück ist drei Monate zur Abholung bereitzuhalten. Nicht abgeholte Schriftstücke sind danach an den Absender zurückzusenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 181 Abs. 1** (Niederlegung des zuzustellenden Schriftstücks, wenn die Zustellung nach § 178 Abs. 1 Nr. 3 oder § 180 nicht ausführbar ist). Satz 1 carries the place rule for the Geschäftsstelle, Satz 2 its Post variant, Satz 3 the written notice. Satz 4 (`gilt mit der Abgabe der schriftlichen Mitteilung als zugestellt`) is the consequence and is not an input element; `Holds` means that it applies.

Out of scope: Abs. 2 (the three-month holding period and the return to the sender; it states a period in months and is not modelled). Also out of scope: the Zusteller's duty to note the delivery date on the envelope (last sentence of Abs. 1), which states a duty rather than a condition. § 178 Abs. 1 Nr. 3 and § 180 appear only as cross-references; their content is not modelled, and only their non-feasibility enters as the trigger.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `delivery_not_feasible` (trigger) | BOOL | `Ist die Zustellung nach § 178 Abs. 1 Nr. 3 oder § 180 nicht ausführbar` (Satz 1) | `deliveryNotFeasible` |
| `deposit_place_lawful` | BOOL | `auf der Geschäftsstelle des Amtsgerichts, in dessen Bezirk der Ort der Zustellung liegt, niedergelegt werden` (Satz 1); `am Ort der Zustellung oder am Ort des Amtsgerichts bei einer von der Post dafür bestimmten Stelle niederzulegen` (Satz 2, Post commissioned) | `depositPlaceLawful` |
| `written_notice_given` | BOOL | `Über die Niederlegung ist eine schriftliche Mitteilung auf dem vorgesehenen Formular ... abzugeben oder, wenn das nicht möglich ist, ... anzuheften` (Satz 3) | `writtenNoticeGiven` |

No element is an integer: Abs. 1 states no amount, period or count.

## Verdict rule

- **`Holds`:** the trigger holds, the deposit place is lawful and the written notice is given (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the deposit place or the written notice fails (or both).
- **`Silent`:** the trigger fails. Delivery under § 178 Abs. 1 Nr. 3 or § 180 is feasible, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS181`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with the written notice given, `Holds`, versus the same facts without the notice, `Negated`. Only `written_notice_given` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/zustellende_partei.json` (zustellende Partei) and `seats/zustellungsempfaenger.json` (Zustellungsempfänger). `tests/mirror_cases.json` holds six cases: `Holds`, two `Negated` cases (single failure and multiple failures), `Silent` (all false), and isolated flips from the `Holds` vector: the trigger flip gives `Silent`, the place flip and the notice flip give `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, whether delivery under § 178 or § 180 was in fact attempted, or the procedural consequences of the holding period under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
