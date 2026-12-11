# FamFG § 71 — Frist und Form der Rechtsbeschwerde

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 71, 203624, 205438, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Die Rechtsbeschwerde ist binnen einer Frist von einem Monat nach der schriftlichen Bekanntgabe des Beschlusses durch Einreichen einer Beschwerdeschrift bei dem Rechtsbeschwerdegericht einzulegen. Die Rechtsbeschwerdeschrift muss enthalten: <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>die Bezeichnung des Beschlusses, gegen den die Rechtsbeschwerde gerichtet wird, und</LA></DD><DT>2.</DT><DD Font="normal"><LA>die Erklärung, dass gegen diesen Beschluss Rechtsbeschwerde eingelegt werde.</LA></DD></DL>Die Rechtsbeschwerdeschrift ist zu unterschreiben. Mit der Rechtsbeschwerdeschrift soll eine Ausfertigung oder beglaubigte Abschrift des angefochtenen Beschlusses vorgelegt werden.</P><P>(2) Die Rechtsbeschwerde ist, sofern die Beschwerdeschrift keine Begründung enthält, binnen einer Frist von einem Monat zu begründen. Die Frist beginnt mit der schriftlichen Bekanntgabe des angefochtenen Beschlusses. § 551 Abs. 2 Satz 5 und 6 der Zivilprozessordnung gilt entsprechend.</P><P>(3) Die Begründung der Rechtsbeschwerde muss enthalten: <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>die Erklärung, inwieweit der Beschluss angefochten und dessen Aufhebung beantragt werde (Rechtsbeschwerdeanträge);</LA></DD><DT>2.</DT><DD Font="normal"><LA>die Angabe der Rechtsbeschwerdegründe, und zwar <DL Type="alpha"><DT>a)</DT><DD Font="normal"><LA>die bestimmte Bezeichnung der Umstände, aus denen sich die Rechtsverletzung ergibt;</LA></DD><DT>b)</DT><DD Font="normal"><LA>soweit die Rechtsbeschwerde darauf gestützt wird, dass das Gesetz in Bezug auf das Verfahren verletzt sei, die Bezeichnung der Tatsachen, die den Mangel ergeben.</LA></DD></DL></LA></DD></DL></P><P>(4) Die Rechtsbeschwerde- und die Begründungsschrift sind den anderen Beteiligten bekannt zu geben.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 71 Abs. 1** (Einlegung der Rechtsbeschwerde: Frist, Form und Inhalt der Beschwerdeschrift). Sentence 1 carries the filing conditions, sentence 2 the required content of the Rechtsbeschwerdeschrift, and sentence 3 the signature requirement. The sentence `Mit der Rechtsbeschwerdeschrift soll eine Ausfertigung ... vorgelegt werden` is a soft requirement (`soll`) and is not modelled.

Out of scope: Abs. 2 (Begründungsfrist), Abs. 3 (content of the Begründungsschrift) and Abs. 4 (notification to other parties).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `filing_engaged` (trigger) | BOOL | `Die Rechtsbeschwerde ist ... einzulegen` (the filing that Abs. 1 governs) | `filingEngaged` |
| `filed_within_one_month` | BOOL | `binnen einer Frist von einem Monat nach der schriftlichen Bekanntgabe des Beschlusses` | `filedWithinOneMonth` |
| `filed_by_petition_to_rbg` | BOOL | `durch Einreichen einer Beschwerdeschrift bei dem Rechtsbeschwerdegericht` | `filedByPetitionToRbg` |
| `petition_has_required_content` | BOOL | `muss enthalten: 1. die Bezeichnung des Beschlusses ... und 2. die Erklärung, dass gegen diesen Beschluss Rechtsbeschwerde eingelegt werde` (Satz 2, both Nummern) | `petitionHasRequiredContent` |
| `petition_signed` | BOOL | `ist zu unterschreiben` (Satz 3) | `petitionSigned` |

No element is an integer: the period is stated in months (`einem Monat`), so it is a BOOL element (`innerhalb der Frist`). The consequence of the filing is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds and `filed_within_one_month`, `filed_by_petition_to_rbg`, `petition_has_required_content` and `petition_signed` all hold (`holds` = `all` of the five elements).
- **`Negated`:** the trigger holds but at least one condition fails.
- **`Silent`:** the trigger fails. No Rechtsbeschwerde is filed, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS71`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same filing with all conditions met, `Holds`, versus the same filing with only `filed_within_one_month` set to absent, `Negated`.
- `holds_requires_all_elements`: `Holds` forces every condition, including the trigger.
- `silent_requires_no_filing`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/beschwerdefuehrer.json` (Rechtsbeschwerdeführer) and `seats/beschwerdegegner.json` (anderer Beteiligter). `tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (two failures), `Silent` (no filing, all false), a trigger flip (`Silent`), and one isolated flip for each of the four conditions (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the time period is computed, when a decision counts as served (`schriftliche Bekanntgabe`), whether the Rechtsbeschwerde is admissible on the merits, or the soft requirement to attach a copy of the decision.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
