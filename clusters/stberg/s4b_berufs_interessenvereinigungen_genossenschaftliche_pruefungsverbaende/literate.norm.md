# StBerG § 4b — Berufs- und Interessenvereinigungen; genossenschaftliche Prüfungsverbände und Treuhandstellen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 4b, 75142, 76483, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Zur geschäftsmäßigen Hilfeleistung in Steuersachen für ihre Mitglieder und für die Mitglieder der ihnen angehörenden Vereinigungen oder Einrichtungen sind befugt: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">berufliche oder andere zur Wahrung gemeinschaftlicher Interessen gegründete Vereinigungen und deren Zusammenschlüsse sowie</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">genossenschaftliche Prüfungsverbände und deren Spitzenverbände sowie genossenschaftliche Treuhandstellen.</LA></DD></DL>Die Befugnis nach Satz 1 besteht nur, soweit die Hilfe im Rahmen des satzungsmäßigen Aufgabenbereichs der Stellen geleistet wird und sie gegenüber der Erfüllung der übrigen satzungsmäßigen Aufgaben nicht von übergeordneter Bedeutung ist. Die Hilfeleistung kann auch durch eine juristische Person erbracht werden, die im alleinigen wirtschaftlichen Eigentum der in Satz 1 genannten Stellen steht.</P><P>(2) Wer Hilfe in Steuersachen nach Absatz 1 leistet, muss über die zur sachgemäßen Erbringung dieser Hilfeleistung erforderliche personelle, sachliche und finanzielle Ausstattung verfügen. Dies umfasst insbesondere eine hinreichende fachliche Qualifikation derjenigen Person, durch die oder unter deren Anleitung die Hilfeleistung erbracht wird.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 4b Abs. 1 Satz 1 Nr. 1 und Nr. 2** (Befugnis zur geschäftsmäßigen Hilfeleistung in Steuersachen), together with the scope sentence **Abs. 1 Satz 2** (`Die Befugnis nach Satz 1 besteht nur, soweit ...`). The consequence of Satz 1 (`sind befugt`) is not an input element; `Holds` means that the conditions are met.

Out of scope: Abs. 1 Satz 3 (`Die Hilfeleistung kann auch durch eine juristische Person erbracht werden ...`), which is an alternative provider route and is not modelled; Abs. 2 (personelle, sachliche und finanzielle Ausstattung, fachliche Qualifikation).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `tax_help_for_members` (trigger) | BOOL | `Zur geschäftsmäßigen Hilfeleistung in Steuersachen für ihre Mitglieder und für die Mitglieder der ihnen angehörenden Vereinigungen oder Einrichtungen` | `taxHelpForMembers` |
| `listed_body` | BOOL | Satz 1 Nr. 1 `berufliche oder andere zur Wahrung gemeinschaftlicher Interessen gegründete Vereinigungen und deren Zusammenschlüsse` or Nr. 2 `genossenschaftliche Prüfungsverbände und deren Spitzenverbände sowie genossenschaftliche Treuhandstellen` | `listedBody` |
| `within_statutory_scope` | BOOL | `Die Befugnis nach Satz 1 besteht nur, soweit die Hilfe im Rahmen des satzungsmäßigen Aufgabenbereichs der Stellen geleistet wird und sie gegenüber der Erfüllung der übrigen satzungsmäßigen Aufgaben nicht von übergeordneter Bedeutung ist.` | `withinStatutoryScope` |

No element is an integer: the slice states no amount, period or count. The two alternatives of Nr. 1 and Nr. 2 are combined in the single element `listed_body`, so that each alternative is covered by the same seat question and the single-element flip tests remain well defined.

## Verdict rule

- **`Holds`:** `tax_help_for_members`, `listed_body` and `within_statutory_scope` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the body is not one of the listed entities, or the help is outside the statutory task area or is of overriding importance.
- **`Silent`:** the trigger fails. No commercial tax help for members is given, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS4b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same help with all conditions met, `Holds`, versus the same help outside the statutory task area, `Negated`. Only `within_statutory_scope` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/vereinigung.json` (the body that gives the help) and `seats/steuerberaterkammer.json` (the chamber that reviews the help). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (two failures), `Silent` (no trigger, two vectors), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the others give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 and Satz 2 are met in the input facts. It does not model how membership or the body's status is established, the content of the statutory task area of a specific body, or the qualification requirements of Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
