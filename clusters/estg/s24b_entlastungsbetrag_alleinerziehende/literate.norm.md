# EStG § 24b — Entlastungsbetrag für Alleinerziehende

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 24b, 646735, 649555, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Allein stehende Steuerpflichtige können einen Entlastungsbetrag von der Summe der Einkünfte abziehen, wenn zu ihrem Haushalt mindestens ein Kind gehört, für das ihnen ein Freibetrag nach § 32 Absatz 6 oder Kindergeld zusteht. <SUP class="Rec">2</SUP>Die Zugehörigkeit zum Haushalt ist anzunehmen, wenn das Kind in der Wohnung des allein stehenden Steuerpflichtigen gemeldet ist. <SUP class="Rec">3</SUP>Ist das Kind bei mehreren Steuerpflichtigen gemeldet, steht der Entlastungsbetrag nach Satz 1 demjenigen Alleinstehenden zu, der die Voraussetzungen auf Auszahlung des Kindergeldes nach § 64 Absatz 2 Satz 1 erfüllt oder erfüllen würde in Fällen, in denen nur ein Anspruch auf einen Freibetrag nach § 32 Absatz 6 besteht. <SUP class="Rec">4</SUP>Voraussetzung für die Berücksichtigung ist die Identifizierung des Kindes durch die an dieses Kind vergebene Identifikationsnummer (§ 139b der Abgabenordnung). <SUP class="Rec">5</SUP>Ist das Kind nicht nach einem Steuergesetz steuerpflichtig (§ 139a Absatz 2 der Abgabenordnung), ist es in anderer geeigneter Weise zu identifizieren. <SUP class="Rec">6</SUP>Die nachträgliche Vergabe der Identifikationsnummer wirkt auf Monate zurück, in denen die Voraussetzungen der Sätze 1 bis 3 vorliegen.</P><P>(2) <SUP class="Rec">1</SUP>Gehört zum Haushalt des allein stehenden Steuerpflichtigen ein Kind im Sinne des Absatzes 1, beträgt der Entlastungsbetrag im Kalenderjahr 4 260 Euro. <SUP class="Rec">2</SUP>Für jedes weitere Kind im Sinne des Absatzes 1 erhöht sich der Betrag nach Satz 1 um 240 Euro je weiterem Kind.</P><P>(3) <SUP class="Rec">1</SUP>Allein stehend im Sinne des Absatzes 1 sind Steuerpflichtige, die nicht die Voraussetzungen für die Anwendung des Splitting-Verfahrens (§ 26 Absatz 1) erfüllen oder verwitwet sind und keine Haushaltsgemeinschaft mit einer anderen volljährigen Person bilden, es sei denn, für diese steht ihnen ein Freibetrag nach § 32 Absatz 6 oder Kindergeld zu oder es handelt sich um ein Kind im Sinne des § 63 Absatz 1 Satz 1, das einen Dienst nach § 32 Absatz 5 Satz 1 Nummer 1 und 2 leistet oder eine Tätigkeit nach § 32 Absatz 5 Satz 1 Nummer 3 ausübt. <SUP class="Rec">2</SUP>Ist die andere Person mit Haupt- oder Nebenwohnsitz in der Wohnung des Steuerpflichtigen gemeldet, wird vermutet, dass sie mit dem Steuerpflichtigen gemeinsam wirtschaftet (Haushaltsgemeinschaft). <SUP class="Rec">3</SUP>Diese Vermutung ist widerlegbar, es sei denn, der Steuerpflichtige und die andere Person leben in einer eheähnlichen oder lebenspartnerschaftsähnlichen Gemeinschaft.</P><P>(4) Für jeden vollen Kalendermonat, in dem die Voraussetzungen des Absatzes 1 nicht vorgelegen haben, ermäßigt sich der Entlastungsbetrag nach Absatz 2 um ein Zwölftel.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 24b Abs. 1 Satz 1** (Entlastungsbetrag für allein stehende Steuerpflichtige). Satz 1 carries the conditions of the rule (`Allein stehende Steuerpflichtige können einen Entlastungsbetrag von der Summe der Einkünfte abziehen, wenn zu ihrem Haushalt mindestens ein Kind gehört, für das ihnen ein Freibetrag nach § 32 Absatz 6 oder Kindergeld zusteht.`). The consequence (`abziehen`, the amount of the Entlastungsbetrag) is not an input element.

Out of scope: Abs. 1 Satz 2 (presumption of household membership through registration), Abs. 1 Satz 3 (several taxpayers with the child registered), Abs. 1 Satz 4 to 6 (Identifikationsnummer and identification of the child), Abs. 2 (amount 4 260 Euro and 240 Euro per further child), Abs. 3 (definition of allein stehend, Haushaltsgemeinschaft), Abs. 4 (monthly reduction by one twelfth). The concept `allein stehend` enters only as the Boolean `alleinstehend`, taken as given.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `alleinstehend` (trigger) | BOOL | `Allein stehende Steuerpflichtige` (Satz 1) | `alleinstehend` |
| `kind_im_haushalt` | BOOL | `wenn zu ihrem Haushalt mindestens ein Kind gehört` (Satz 1) | `kindImHaushalt` |
| `kind_freibetrag_oder_kindergeld` | BOOL | `für das ihnen ein Freibetrag nach § 32 Absatz 6 oder Kindergeld zusteht` (Satz 1) | `kindAnspruch` |

No element is an integer: Abs. 1 Satz 1 states no amount, period or count. The amount in Abs. 2 is a consequence and is not modelled.

## Verdict rule

- **`Holds`:** the trigger `alleinstehend` holds, and both `kind_im_haushalt` and `kind_freibetrag_oder_kindergeld` hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two conditions fails.
- **`Silent`:** the trigger fails. Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS24b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same taxpayer with all conditions met, `Holds`, versus the same taxpayer without the Freibetrag-or-Kindergeld entitlement, `Negated`. Only `kind_freibetrag_oder_kindergeld` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_trigger_absent`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtige.json` (Steuerpflichtige Person) and `seats/finanzamt.json` (Finanzamt). The seat question for `kind_freibetrag_oder_kindergeld` covers both statutory alternatives, Freibetrag nach § 32 Abs. 6 and Kindergeld. `tests/mirror_cases.json` holds six cases: `Holds`, `Silent` (trigger flipped from the `Holds` vector), `Negated` (household child flipped), `Negated` (entitlement flipped), `Silent` (all false), and `Negated` (only the trigger present).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how household membership or the child's identification is established, the amount of the Entlastungsbetrag, or the monthly reduction under Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
