# ZPO § 758a — Richterliche Durchsuchungsanordnung; Vollstreckung zur Unzeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 758a, 819534, 821413, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Die Wohnung des Schuldners darf ohne dessen Einwilligung nur auf Grund einer Anordnung des Richters bei dem Amtsgericht durchsucht werden, in dessen Bezirk die Durchsuchung erfolgen soll. Dies gilt nicht, wenn die Einholung der Anordnung den Erfolg der Durchsuchung gefährden würde.</P><P>(2) Auf die Vollstreckung eines Titels auf Räumung oder Herausgabe von Räumen und auf die Vollstreckung eines Haftbefehls nach § 802g ist Absatz 1 nicht anzuwenden.</P><P>(3) Willigt der Schuldner in die Durchsuchung ein oder ist eine Anordnung gegen ihn nach Absatz 1 Satz 1 ergangen oder nach Absatz 1 Satz 2 entbehrlich, so haben Personen, die Mitgewahrsam an der Wohnung des Schuldners haben, die Durchsuchung zu dulden. Unbillige Härten gegenüber Mitgewahrsamsinhabern sind zu vermeiden.</P><P>(4) Der Gerichtsvollzieher nimmt eine Vollstreckungshandlung zur Nachtzeit und an Sonn- und Feiertagen nicht vor, wenn dies für den Schuldner und die Mitgewahrsamsinhaber eine unbillige Härte darstellt oder der zu erwartende Erfolg in einem Missverhältnis zu dem Eingriff steht, in Wohnungen nur auf Grund einer besonderen Anordnung des Richters bei dem Amtsgericht. Die Nachtzeit umfasst die Stunden von 21 bis 6 Uhr.</P><P>(5) Der Gerichtsvollzieher händigt dem Schuldner von Amts wegen bei der Durchsuchung eine Abschrift der Anordnung nach Absatz 1 aus.</P><P>(6) Das Bundesministerium der Justiz und für Verbraucherschutz wird ermächtigt, durch Rechtsverordnung mit Zustimmung des Bundesrates Formulare für den Antrag auf Erlass einer richterlichen Durchsuchungsanordnung nach Absatz 1 einzuführen. Soweit nach Satz 1 Formulare eingeführt sind, muss sich der Antragsteller ihrer bedienen. Die Rechtsverordnung kann für diese Formulare besondere technische Rahmenbedingungen für die Übermittlung und die Eignung zur Bearbeitung bestimmen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 758a Abs. 1** (Durchsuchung der Wohnung des Schuldners ohne dessen Einwilligung nur auf Grund einer richterlichen Anordnung). Sentence 1 carries the rule (`darf ohne dessen Einwilligung nur auf Grund einer Anordnung des Richters bei dem Amtsgericht durchsucht werden`). Sentence 2 (`Dies gilt nicht, wenn die Einholung der Anordnung den Erfolg der Durchsuchung gefährden würde.`) is the exception that makes the order unnecessary.

Out of scope: Abs. 2 (exclusion for Räumungs- and Haftbefehl enforcement), Abs. 3 (duty of co-possessors to tolerate the search), Abs. 4 (night-time and Sunday enforcement by the Gerichtsvollzieher), Abs. 5 (handing over a copy of the order), Abs. 6 (ministerial authority for forms).

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `search_without_consent` | BOOL | `ohne dessen Einwilligung` | trigger (Silent when false) |
| `judicial_order_obtained` | BOOL | `nur auf Grund einer Anordnung des Richters bei dem Amtsgericht` | alternative 1 of the holds condition |
| `order_delay_endangers_success` | BOOL | `Dies gilt nicht, wenn die Einholung der Anordnung den Erfolg der Durchsuchung gefährden würde` | alternative 2 of the holds condition |

The place (`Wohnung des Schuldners`), the competent court's district (`in dessen Bezirk`) and the consequence (`darf ... durchsucht werden`) are not input elements: the place is the subject of the rule, and the permission is the consequence that `Holds` expresses. No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `judicial_order_obtained` and `order_delay_endangers_success` holds (`holds` = `any` of the two).
- **`Negated`:** the trigger holds but neither alternative holds.
- **`Silent`:** the trigger fails. The search takes place with consent, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS758a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same search without consent and without an order, `Negated`, versus the same search where obtaining the order would endanger its success, `Holds`. Only `order_delay_endangers_success` differs.
- `holds_requires_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_consent`: `Silent` is reached only when the search is with consent.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger.json` (Vollstreckungsgläubiger) and `seats/schuldner.json` (Schuldner). Both seats ask about the order and about the endangerment alternative. `tests/mirror_cases.json` holds eight cases, which together are the full Boolean space of the three elements: three `Holds` cases (order, endangerment, both), one `Negated` case, and four `Silent` cases including the isolated trigger flips.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not decide whether an endangerment is actually present, whether the judge at the competent Amtsgericht would have granted an order, or whether the search was carried out in accordance with Abs. 3 to 5. Abs. 4 (night-time and Sunday restrictions) is a separate rule on enforcement acts and is not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
