# VwGO § 146 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 146, 198504, 200488, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Gegen die Entscheidungen des Verwaltungsgerichts, des Vorsitzenden oder des Berichterstatters, die nicht Urteile oder Gerichtsbescheide sind, steht den Beteiligten und den sonst von der Entscheidung Betroffenen die Beschwerde an das Oberverwaltungsgericht zu, soweit nicht in diesem Gesetz etwas anderes bestimmt ist.</P><P>(2) Prozeßleitende Verfügungen, Aufklärungsanordnungen, Beschlüsse über eine Vertagung oder die Bestimmung einer Frist, Beweisbeschlüsse, Beschlüsse über Ablehnung von Beweisanträgen, über Verbindung und Trennung von Verfahren und Ansprüchen und über die Ablehnung von Gerichtspersonen sowie Beschlüsse über die Ablehnung der Prozesskostenhilfe, wenn das Gericht ausschließlich die persönlichen oder wirtschaftlichen Voraussetzungen der Prozesskostenhilfe verneint, können nicht mit der Beschwerde angefochten werden.</P><P>(3) Außerdem ist vorbehaltlich einer gesetzlich vorgesehenen Beschwerde gegen die Nichtzulassung der Revision die Beschwerde nicht gegeben in Streitigkeiten über Kosten, Gebühren und Auslagen, wenn der Wert des Beschwerdegegenstands zweihundert Euro nicht übersteigt.</P><P>(4) Die Beschwerde gegen Beschlüsse des Verwaltungsgerichts in Verfahren des vorläufigen Rechtsschutzes (§§ 80, 80a und 123) ist innerhalb eines Monats nach Bekanntgabe der Entscheidung zu begründen. Die Begründung ist, sofern sie nicht bereits mit der Beschwerde vorgelegt worden ist, bei dem Oberverwaltungsgericht einzureichen. Sie muss einen bestimmten Antrag enthalten, die Gründe darlegen, aus denen die Entscheidung abzuändern oder aufzuheben ist, und sich mit der angefochtenen Entscheidung auseinander setzen. Mangelt es an einem dieser Erfordernisse, ist die Beschwerde als unzulässig zu verwerfen. Das Verwaltungsgericht legt die Beschwerde unverzüglich vor; § 148 Abs. 1 findet keine Anwendung. Das Oberverwaltungsgericht prüft nur die dargelegten Gründe.</P><P>(5) u. (6) (weggefallen)</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 146 Abs. 1** (general Beschwerde against decisions of the Verwaltungsgericht, its presiding judge or its rapporteur that are not judgments or default judgments). Out of scope: Abs. 2 (exclusions), Abs. 3 (amount limit for cost disputes), Abs. 4 (reasoning deadline for interim-relief decisions) and Abs. 5 and 6 (repealed). Only Abs. 1 is decided by this cluster.

Abs. 1 contains no number, so all four elements are BOOL. The element words below are taken from the verbatim slice.

| Element id | Kind | Slice words (verbatim from the block above) | Meaning |
|---|---|---|---|
| `non_final_decision` | BOOL | „die nicht Urteile oder Gerichtsbescheide sind" | E1, trigger: the decision is not a judgment or default judgment |
| `issued_by_court_or_judge` | BOOL | „Entscheidungen des Verwaltungsgerichts, des Vorsitzenden oder des Berichterstatters" | E2: the decision comes from one of these three bodies |
| `party_or_affected` | BOOL | „steht den Beteiligten und den sonst von der Entscheidung Betroffenen" | E3: the complainant is a party or otherwise affected |
| `no_other_statutory_rule` | BOOL | „soweit nicht in diesem Gesetz etwas anderes bestimmt ist" | E4: this Act does not provide otherwise |

The consequence („steht … die Beschwerde an das Oberverwaltungsgericht zu") is not an input. `Holds` means that the consequence applies.

## Verdict rule

- `trigger` = `non_final_decision`. If it is false, the verdict is `Silent`.
- If the trigger holds and all of `issued_by_court_or_judge`, `party_or_affected` and `no_other_statutory_rule` hold, the verdict is `Holds`.
- If the trigger holds and at least one of the other three elements fails, the verdict is `Negated`.

`holds` = `all` of the four element ids.

## Witnesses

`core.lean`:
- `silent_witness`: a judgment (E1 false), all other facts true. Verdict `Silent`.
- `negated_witness`: an interlocutory order with E3 false. Verdict `Negated`.
- `holds_witness`: an interlocutory order with all four elements true. Verdict `Holds`.
- `boundary_witness`: the two inputs above differ only in `party_or_affected` (false versus true). The verdict changes from `Negated` to `Holds`.
- `holds_requires_all_elements` and `silent_requires_judgment` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds seven cases (C1 to C7). They cover Holds, Negated and Silent, and both boundaries: E3 (C1 versus C2) and E1 (C1 versus C3).

## Opposing seats

- `seats/beschwerdefuehrer.json` (complainant) and `seats/beschwerdegegner.json` (opposing party). Both map the same four core fields under their own seat field names.

## Scope limits

- Only the four Abs. 1 conditions are modelled. Abs. 2 to Abs. 6 are not modelled, including the amount limit in Abs. 3 and the reasoning requirements in Abs. 4.
- The modelled elements are conditions only. Whether a particular decision is a judgment, who issued it, and whether a party is affected are facts supplied per input. The cluster does not decide them.
- No Abs. 1 threshold or number is used, so no integer element is declared.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
