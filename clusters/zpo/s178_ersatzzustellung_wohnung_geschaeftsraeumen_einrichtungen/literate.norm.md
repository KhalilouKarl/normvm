# ZPO § 178 — Ersatzzustellung in der Wohnung, in Geschäftsräumen und Einrichtungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 178, 331753, 332676, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Wird die Person, der zugestellt werden soll, in ihrer Wohnung, in dem Geschäftsraum oder in einer Gemeinschaftseinrichtung, in der sie wohnt, nicht angetroffen, kann das Schriftstück zugestellt werden <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">in der Wohnung einem erwachsenen Familienangehörigen, einer in der Familie beschäftigten Person oder einem erwachsenen ständigen Mitbewohner,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">in Geschäftsräumen einer dort beschäftigten Person,</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">in Gemeinschaftseinrichtungen dem Leiter der Einrichtung oder einem dazu ermächtigten Vertreter.</LA></DD> </DL> </P><P>(2) Die Zustellung an eine der in Absatz 1 bezeichneten Personen ist unwirksam, wenn diese an dem Rechtsstreit als Gegner der Person, der zugestellt werden soll, beteiligt ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 178 Abs. 1 Satz 1** (Ersatzzustellung, wenn die Person in ihrer Wohnung, im Geschäftsraum oder in einer Gemeinschaftseinrichtung nicht angetroffen wird). Abs. 1 Nr. 1 to 3 are modelled as three alternative recipient elements combined by `any`. Abs. 2 (Unwirksamkeit bei Beteiligung der Ersatzperson als Gegner im Rechtsstreit) is a separate paragraph and is out of scope. The consequence of Abs. 1 (`kann ... zugestellt werden`) is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `not_found_at_place` (trigger) | BOOL | `nicht angetroffen` in `in ihrer Wohnung, in dem Geschäftsraum oder in einer Gemeinschaftseinrichtung, in der sie wohnt` | `notFoundAtPlace` |
| `handed_to_home_adult` | BOOL | `in der Wohnung einem erwachsenen Familienangehörigen, einer in der Familie beschäftigten Person oder einem erwachsenen ständigen Mitbewohner` (Nr. 1) | `handedToHomeAdult` |
| `handed_to_business_employee` | BOOL | `in Geschäftsräumen einer dort beschäftigten Person` (Nr. 2) | `handedToBusinessEmployee` |
| `handed_to_community_head` | BOOL | `in Gemeinschaftseinrichtungen dem Leiter der Einrichtung oder einem dazu ermächtigten Vertreter` (Nr. 3) | `handedToCommunityHead` |

No element is an integer: the slice states no period, amount or count. The three recipient elements are the statutory alternatives Nr. 1, Nr. 2 and Nr. 3. Each element carries its place together with its recipient group, because the statute ties each recipient group to one place. The Lean model does not check that the place of the trigger and the place of the chosen alternative are the same delivery; this pairing is a limit of the model and is not checked by the verdict.

## Verdict rule

- **`Holds`:** `not_found_at_place` holds, and at least one of `handed_to_home_adult`, `handed_to_business_employee` or `handed_to_community_head` holds (`holds` = `all` of the trigger and `any` of the three alternatives).
- **`Negated`:** the person was not found, but no alternative holds (the document is not handed to any recipient listed in Nr. 1 to 3 for the place).
- **`Silent`:** the person was found at the place. Abs. 1 is not engaged, so the substitute-delivery rule does not apply.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS178`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsHolds` (delivery in the home to an adult household member, Nr. 1) with `Holds`, versus `factsNegated` (the same not-found fact with no alternative) with `Negated`. Only `handed_to_home_adult` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one of Nr. 1 to 3.
- `silent_requires_found`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/zustellende_partei.json` (Zustellende Partei) and `seats/zugestellte_person.json` (Person to be served). Each seat question covers every statutory alternative of its element; the Nr. 1 question lists all three recipient groups of Nr. 1.

`tests/mirror_cases.json` holds eight cases with distinct input vectors: three `Holds` cases (one per recipient alternative), one `Negated`, two `Silent` (person found, and the trigger flip), and isolated flips from the `Holds` vector for each element (Nr. 1 gives `Negated`, Nr. 2 and Nr. 3 give `Holds`, trigger gives `Silent`).

## Scope and limits

The verdict only states whether the conditions of § 178 Abs. 1 Satz 1 are met in the input facts. It does not establish that Abs. 2 is inapplicable, so `Holds` does not mean that the delivery is effective when the recipient is a party opposing the person to be served. It does not model whether the place and the recipient were correctly established, the Zustellungsurkunde, or further requirements of the ZPO.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
