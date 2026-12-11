# FamFG § 74 — Entscheidung über die Rechtsbeschwerde

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 74, 207324, 209525, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Das Rechtsbeschwerdegericht hat zu prüfen, ob die Rechtsbeschwerde an sich statthaft ist und ob sie in der gesetzlichen Form und Frist eingelegt und begründet ist. Mangelt es an einem dieser Erfordernisse, ist die Rechtsbeschwerde als unzulässig zu verwerfen.</P><P>(2) Ergibt die Begründung des angefochtenen Beschlusses zwar eine Rechtsverletzung, stellt sich die Entscheidung aber aus anderen Gründen als richtig dar, ist die Rechtsbeschwerde zurückzuweisen.</P><P>(3) Der Prüfung des Rechtsbeschwerdegerichts unterliegen nur die von den Beteiligten gestellten Anträge. Das Rechtsbeschwerdegericht ist an die geltend gemachten Rechtsbeschwerdegründe nicht gebunden. Auf Verfahrensmängel, die nicht von Amts wegen zu berücksichtigen sind, darf die angefochtene Entscheidung nur geprüft werden, wenn die Mängel nach § 71 Abs. 3 und § 73 Satz 2 gerügt worden sind. Die §§ 559, 564 der Zivilprozessordnung gelten entsprechend.</P><P>(4) Auf das weitere Verfahren sind, soweit sich nicht Abweichungen aus den Vorschriften dieses Unterabschnitts ergeben, die im ersten Rechtszug geltenden Vorschriften entsprechend anzuwenden.</P><P>(5) Soweit die Rechtsbeschwerde begründet ist, ist der angefochtene Beschluss aufzuheben.</P><P>(6) Das Rechtsbeschwerdegericht entscheidet in der Sache selbst, wenn diese zur Endentscheidung reif ist. Andernfalls verweist es die Sache unter Aufhebung des angefochtenen Beschlusses und des Verfahrens zur anderweitigen Behandlung und Entscheidung an das Beschwerdegericht oder, wenn dies aus besonderen Gründen geboten erscheint, an das Gericht des ersten Rechtszugs zurück. Die Zurückverweisung kann an einen anderen Spruchkörper des Gerichts erfolgen, das die angefochtene Entscheidung erlassen hat. Das Gericht, an das die Sache zurückverwiesen ist, hat die rechtliche Beurteilung, die der Aufhebung zugrunde liegt, auch seiner Entscheidung zugrunde zu legen.</P><P>(7) Von einer Begründung der Entscheidung kann abgesehen werden, wenn sie nicht geeignet wäre, zur Klärung von Rechtsfragen grundsätzlicher Bedeutung, zur Fortbildung des Rechts oder zur Sicherung einer einheitlichen Rechtsprechung beizutragen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 74 Abs. 1** (Verwerfung der Rechtsbeschwerde als unzulässig). Sentence 1 states the requirements the Rechtsbeschwerdegericht examines (`ob die Rechtsbeschwerde an sich statthaft ist und ob sie in der gesetzlichen Form und Frist eingelegt und begründet ist`). Sentence 2 (`Mangelt es an einem dieser Erfordernisse, ist die Rechtsbeschwerde als unzulässig zu verwerfen.`) gives the rule: a missing requirement leads to rejection.

Out of scope: Abs. 2 (Zurückweisung bei anderer Begründung), Abs. 3 (Prüfungsumfang, Verfahrensmängel), Abs. 4 (weiteres Verfahren), Abs. 5 and 6 (Aufhebung, Sachentscheidung oder Zurückverweisung), Abs. 7 (Absehen von der Begründung). The cross-references to § 71 Abs. 3, § 73 Satz 2 and §§ 559, 564 ZPO are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `rechtsbeschwerde_vorgelegt` (trigger) | BOOL | `Das Rechtsbeschwerdegericht hat zu prüfen` (Satz 1, presupposes an appeal before the court) | `rechtsbeschwerdeVorgelegt` |
| `statthaft` | BOOL | `ob die Rechtsbeschwerde an sich statthaft ist` | `statthaft` |
| `form_und_frist_gewahrt` | BOOL | `ob sie in der gesetzlichen Form und Frist eingelegt` | `formUndFristGewahrt` |
| `begruendet` | BOOL | `und begründet ist` | `begruendet` |

No element is an integer: the slice states no period, amount or count. The form and the time limit are one joint requirement (`in der gesetzlichen Form und Frist eingelegt`) and are modelled as one element. The consequence (`als unzulässig zu verwerfen`) is not an input element; `Holds` means that the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds and at least one requirement is missing (`holds` = `all` of the trigger and `any` of `not statthaft`, `not form_und_frist_gewahrt`, `not begruendet`). The rejection as inadmissible applies.
- **`Negated`:** the trigger holds and all three requirements are met. The rejection under Satz 2 does not apply.
- **`Silent`:** the trigger fails. No appeal on points of law is before the court, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS74`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the appeal with only the statthaft requirement missing (`Holds`) versus the same appeal with all requirements met (`Negated`). Only `statthaft` differs.
- `holds_requires_trigger_and_defect`: `Holds` forces the trigger and at least one missing requirement.
- `silent_requires_no_appeal`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/rechtsbeschwerdefuehrer.json` (Rechtsbeschwerdeführer) and `seats/rechtsbeschwerdegegner.json` (Rechtsbeschwerdegegner). `tests/mirror_cases.json` holds seven cases: `Holds` with a single missing requirement for each of the three requirements, `Holds` with all three missing, `Negated` (all met), `Silent` (no appeal), and a trigger flip of the `Negated` vector (`Silent`). Single-requirement flips from the `Holds` vectors to the `Negated` vector are covered by the pairs C1/C5, C2/C5 and C3/C5.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, the grounds of the decision, or the procedural consequences of a rejection under Abs. 1.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
