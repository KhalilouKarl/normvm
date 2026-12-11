# ZPO § 885a — Beschränkter Vollstreckungsauftrag

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 885a, 1056711, 1058323, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Der Vollstreckungsauftrag kann auf die Maßnahmen nach § 885 Absatz 1 beschränkt werden.</P><P>(2) Der Gerichtsvollzieher hat in dem Protokoll (§ 762) die frei ersichtlichen beweglichen Sachen zu dokumentieren, die er bei der Vornahme der Vollstreckungshandlung vorfindet. Er kann bei der Dokumentation Bildaufnahmen in elektronischer Form herstellen.</P><P>(3) Der Gläubiger kann bewegliche Sachen, die nicht Gegenstand der Zwangsvollstreckung sind, jederzeit wegschaffen und hat sie zu verwahren. Bewegliche Sachen, an deren Aufbewahrung offensichtlich kein Interesse besteht, kann er jederzeit vernichten. Der Gläubiger hat hinsichtlich der Maßnahmen nach den Sätzen 1 und 2 nur Vorsatz und grobe Fahrlässigkeit zu vertreten.</P><P>(4) Fordert der Schuldner die Sachen beim Gläubiger nicht binnen einer Frist von einem Monat nach der Einweisung des Gläubigers in den Besitz ab, kann der Gläubiger die Sachen verwerten. Die §§ 372 bis 380, 382, 383 und 385 des Bürgerlichen Gesetzbuchs sind entsprechend anzuwenden. Eine Androhung der Versteigerung findet nicht statt. Sachen, die nicht verwertet werden können, können vernichtet werden.</P><P>(5) Unpfändbare Sachen und solche Sachen, bei denen ein Verwertungserlös nicht zu erwarten ist, sind auf Verlangen des Schuldners jederzeit ohne Weiteres herauszugeben.</P><P>(6) Mit der Mitteilung des Räumungstermins weist der Gerichtsvollzieher den Gläubiger und den Schuldner auf die Bestimmungen der Absätze 2 bis 5 hin.</P><P>(7) Die Kosten nach den Absätzen 3 und 4 gelten als Kosten der Zwangsvollstreckung.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 885a Abs. 5** (Herausgabe unpfändbarer Sachen und solcher Sachen, bei denen kein Verwertungserlös zu erwarten ist, auf Verlangen des Schuldners). Abs. 5 is a single sentence and carries the whole rule. The consequence (`sind ... jederzeit ohne Weiteres herauszugeben`) is not an input element.

Out of scope: Abs. 1 (limitation of the order), Abs. 2 (documentation of movable goods in the protocol), Abs. 3 (removal, storage and destruction by the Gläubiger), Abs. 4 (utilisation after the one-month period), Abs. 6 (notice of the eviction date) and Abs. 7 (costs). The statutory elements of those subsections are not modelled here.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `debtor_demands_surrender` (trigger) | BOOL | `auf Verlangen des Schuldners` | `debtorDemandsSurrender` |
| `unseizable_goods` | BOOL | `Unpfändbare Sachen` (first alternative) | `unseizableGoods` |
| `no_expected_proceeds` | BOOL | `solche Sachen, bei denen ein Verwertungserlös nicht zu erwarten ist` (second alternative) | `noExpectedProceeds` |

The two alternatives of Abs. 5 are joined by `und solche Sachen` and are modelled as a disjunction (`any`). No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `unseizable_goods` and `no_expected_proceeds` holds (`holds` = `all` of the trigger and `any` of the two alternatives).
- **`Negated`:** the trigger holds but neither alternative holds.
- **`Silent`:** the trigger fails. The debtor does not demand surrender, so Abs. 5 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS885a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same demand with neither alternative (`Negated`) versus the same demand with only `no_expected_proceeds` present (`Holds`). Only `no_expected_proceeds` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_demand`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger.json` (Gläubiger) and `seats/schuldner.json` (Schuldner). Each seat asks about the trigger and about both alternatives.

`tests/mirror_cases.json` holds eight cases, one per input vector of the three Boolean elements. The `Holds` vectors cover each alternative alone and both together. The single `Negated` vector is the isolated flip of `unseizable_goods` from the `Holds` vector with only that alternative, and also the isolated flip of `no_expected_proceeds` from the `Holds` vector with only that alternative (the two flips yield the same vector, which is therefore listed once). The isolated trigger flip from the `Holds` vector with only `unseizable_goods` gives `Silent`. The remaining `Silent` vectors cover the absence of the trigger with each alternative combination.

## Scope and limits

The verdict only states whether the conditions of Abs. 5 are met in the input facts. It does not model whether goods are unseizable under other provisions of the Zivilprozessordnung, how the expected proceeds are estimated, or the procedural consequences of a surrender.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
