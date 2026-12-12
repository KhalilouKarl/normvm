# FamFG § 64 — Einlegung der Beschwerde

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 64, 193923, 194911, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Die Beschwerde ist bei dem Gericht einzulegen, dessen Beschluss angefochten wird. Anträge auf Bewilligung von Verfahrenskostenhilfe für eine beabsichtigte Beschwerde sind bei dem Gericht einzulegen, dessen Beschluss angefochten werden soll.</P><P>(2) Die Beschwerde wird durch Einreichung einer von dem Beschwerdeführer oder seinem Bevollmächtigten unterzeichneten Beschwerdeschrift oder zur Niederschrift der Geschäftsstelle eingelegt. Die Einlegung der Beschwerde zur Niederschrift der Geschäftsstelle ist in Ehesachen und in Familienstreitsachen ausgeschlossen. Die Beschwerde muss die Bezeichnung des angefochtenen Beschlusses sowie die Erklärung enthalten, dass Beschwerde gegen diesen Beschluss eingelegt wird. § 25 Absatz 2 bis 4 gilt entsprechend.</P><P>(3) Das Beschwerdegericht kann vor der Entscheidung eine einstweilige Anordnung erlassen; es kann insbesondere anordnen, dass die Vollziehung des angefochtenen Beschlusses auszusetzen ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 64 Abs. 2 Satz 1 and Satz 3** (Form der Beschwerdeeinlegung: Beschwerdeschrift mit Unterschrift des Beschwerdeführers oder Bevollmächtigten, Bezeichnung des angefochtenen Beschlusses und Erklärung). The other subsections are out of scope: Abs. 1 (Gericht der Einlegung, Verfahrenskostenhilfe-Anträge), Abs. 2 Satz 2 (exclusion of the filing zur Niederschrift in Ehesachen and Familienstreitsachen, which is not modelled because the verdict covers only the written-pleading route), Abs. 2 Satz 4 (cross-reference to § 25 Abs. 2 bis 4) and Abs. 3 (einstweilige Anordnung).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `written_pleading_filed` (trigger) | BOOL | `wird durch Einreichung einer von dem Beschwerdeführer oder seinem Bevollmächtigten unterzeichneten Beschwerdeschrift … eingelegt` (the filing route is the written pleading, not `zur Niederschrift der Geschäftsstelle`) | `writtenPleadingFiled` |
| `signed_by_appellant_or_agent` | BOOL | `von dem Beschwerdeführer oder seinem Bevollmächtigten unterzeichneten Beschwerdeschrift` | `signedByAppellantOrAgent` |
| `designation_and_declaration_present` | BOOL | `Die Beschwerde muss die Bezeichnung des angefochtenen Beschlusses sowie die Erklärung enthalten, dass Beschwerde gegen diesen Beschluss eingelegt wird.` | `designationAndDeclarationPresent` |

No element is an integer: the slice states no period, amount or count. The consequence (the appeal is lodged, `eingelegt`) is not an input element. `Holds` means that the written pleading meets the form conditions of Abs. 2.

## Verdict rule

- **`Holds`:** the trigger holds, `signed_by_appellant_or_agent` holds and `designation_and_declaration_present` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the signature or the designation and declaration is missing.
- **`Silent`:** the trigger fails, i.e. the appeal is not filed by a written pleading. Abs. 2 Satz 1 is then not the applicable route (filing zur Niederschrift).

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS64`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same written pleading with signature present (`Holds`) versus without signature (`Negated`). Only `signed_by_appellant_or_agent` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the signature and the designation and declaration.
- `silent_requires_no_written_pleading`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/beschwerdefuehrer.json` (Beschwerdeführer) and `seats/beschwerdegegner.json` (Beschwerdegegner). `tests/mirror_cases.json` holds six cases: `Holds`, three `Negated` cases (unsigned, content missing, multiple failures) and two `Silent` cases (oral filing, no filing). The unsigned and content-missing cases are the isolated flips of the `Holds` vector; the trigger flip from the `Holds` vector is the oral-filing `Silent` case.

## Scope and limits

The verdict only states whether the form conditions of § 64 Abs. 2 Satz 1 and Satz 3 are met for a written pleading in the input facts. It does not decide whether an oral filing zur Niederschrift is admissible (Abs. 2 Satz 2), whether a deadline is met, who the proper court is (Abs. 1), or the procedural consequences of a defective filing.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
