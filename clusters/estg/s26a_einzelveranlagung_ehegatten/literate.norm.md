# EStG § 26a — Einzelveranlagung von Ehegatten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 26a, 654906, 656159, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Bei der Einzelveranlagung von Ehegatten sind jedem Ehegatten die von ihm bezogenen Einkünfte zuzurechnen. <SUP class="Rec">2</SUP>Einkünfte eines Ehegatten sind nicht allein deshalb zum Teil dem anderen Ehegatten zuzurechnen, weil dieser bei der Erzielung der Einkünfte mitgewirkt hat.</P><P>(2) <SUP class="Rec">1</SUP>Sonderausgaben, außergewöhnliche Belastungen und die Steuerermäßigungen nach den §§ 35a und 35c werden demjenigen Ehegatten zugerechnet, der die Aufwendungen wirtschaftlich getragen hat. <SUP class="Rec">2</SUP>Auf übereinstimmenden Antrag der Ehegatten werden sie jeweils zur Hälfte abgezogen. <SUP class="Rec">3</SUP>Der Antrag des Ehegatten, der die Aufwendungen wirtschaftlich getragen hat, ist in begründeten Einzelfällen ausreichend. <SUP class="Rec">4</SUP>§ 26 Absatz 2 Satz 3 gilt entsprechend.</P><P>(3) Die Anwendung des § 10d für den Fall des Übergangs von der Einzelveranlagung zur Zusammenveranlagung und von der Zusammenveranlagung zur Einzelveranlagung zwischen zwei Veranlagungszeiträumen, wenn bei beiden Ehegatten nicht ausgeglichene Verluste vorliegen, wird durch Rechtsverordnung der Bundesregierung mit Zustimmung des Bundesrates geregelt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 26a Abs. 2 Satz 2 und 3** (hälftiger Abzug auf Antrag der Ehegatten bzw. auf Antrag des Ehegatten, der die Aufwendungen wirtschaftlich getragen hat). Satz 2 carries the matching-application route and Satz 3 the bearer-application route in justified individual cases.

Out of scope: Abs. 1 (Zurechnung der Einkünfte), Abs. 2 Satz 1 (Zurechnung der Aufwendungen an den Ehegatten, der sie wirtschaftlich getragen hat), Abs. 2 Satz 4 (Verweis auf § 26 Abs. 2 Satz 3) and Abs. 3 (Verordnungsermächtigung). The expense-kind list of Satz 1 enters only as the trigger `halving_expense_kind`, because Satz 2 refers to „sie“.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `halving_expense_kind` (trigger) | BOOL | `Sonderausgaben, außergewöhnliche Belastungen und die Steuerermäßigungen nach den §§ 35a und 35c` (Satz 1, referred to by `sie` in Satz 2) | `halvingExpenseKind` |
| `joint_application` | BOOL | `Auf übereinstimmenden Antrag der Ehegatten` (Satz 2) | `jointApplication` |
| `bearer_application` | BOOL | `Der Antrag des Ehegatten, der die Aufwendungen wirtschaftlich getragen hat` (Satz 3) | `bearerApplication` |
| `justified_individual_case` | BOOL | `in begründeten Einzelfällen` (Satz 3) | `justifiedIndividualCase` |

No element is an integer: the slice states no amount, day count or rate for this subsection. The consequence (`zur Hälfte abgezogen`) is not an input element. `Holds` means that the halved deduction applies.

Holds formula: `halving_expense_kind AND (joint_application OR (bearer_application AND justified_individual_case))`. The `any` operator in the manifest encodes the OR, and the inner `all` encodes the Satz 3 route.

## Verdict rule

- **`Holds`:** the trigger holds and either the matching application of the spouses is present (Satz 2), or the application of the bearing spouse is present in a justified individual case (Satz 3).
- **`Negated`:** the trigger holds but neither application route is satisfied. Example: `Negated` when the bearing spouse applies alone without a justified individual case.
- **`Silent`:** the expense kind is not listed in Satz 1, so § 26a Abs. 2 Satz 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS26a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the matching application present (`factsHoldsJoint`, `Holds`) versus the same expense without any application route (`factsNegatedNone`, `Negated`). The two facts differ only in `joint_application`, and the pair is decided by `decide`.
- `holds_requires_trigger_and_route`: `Holds` forces the trigger and one of the two application routes.
- `silent_requires_no_trigger`: `Silent` is reached only when the expense kind is not listed.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

Isolated boundary cases (from the `Holds` vectors): flipping `bearer_application` in `C2` gives `Negated` (`C5`); flipping `justified_individual_case` in `C2` gives `Negated` (`C4`); flipping `joint_application` in `C1` gives `Negated` (`C3`); flipping `halving_expense_kind` in `C1` gives `Silent` (`C6`).

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/steuerpflichtiger_ehegatte.json` (Steuerpflichtiger Ehegatte) and `seats/finanzamt.json` (Finanzamt). Each seat carries one question for every element; the Satz 2 route and the Satz 3 route are both covered by the application questions. `tests/mirror_cases.json` holds seven cases: two `Holds` (one per route), three `Negated` (no route, bearer without justified case, justified case without bearer), and two `Silent` (trigger absent, all absent).

## Scope and limits

The verdict only states whether the conditions of Satz 2 and Satz 3 are met in the input facts. It does not model how the expenses are attributed between the spouses under Abs. 2 Satz 1, the amount of the deduction, the content of § 26 Abs. 2 Satz 3, or the Verordnung under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
