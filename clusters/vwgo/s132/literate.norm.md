# VwGO § 132 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 132, 183749, 184755, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Gegen das Urteil des Oberverwaltungsgerichts (§ 49 Nr. 1) und gegen Beschlüsse nach § 47 Abs. 5 Satz 1 steht den Beteiligten die Revision an das Bundesverwaltungsgericht zu, wenn das Oberverwaltungsgericht oder auf Beschwerde gegen die Nichtzulassung das Bundesverwaltungsgericht sie zugelassen hat.</P><P>(2) Die Revision ist nur zuzulassen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Rechtssache grundsätzliche Bedeutung hat,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">das Urteil von einer Entscheidung des Bundesverwaltungsgerichts, des Gemeinsamen Senats der obersten Gerichtshöfe des Bundes oder des Bundesverfassungsgerichts abweicht und auf dieser Abweichung beruht oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">ein Verfahrensmangel geltend gemacht wird und vorliegt, auf dem die Entscheidung beruhen kann.</LA></DD></DL></P><P>(3) Das Bundesverwaltungsgericht ist an die Zulassung gebunden.</P></Content>
```

## Scope of this model

Modelled subsection: § 132 **Abs. 2** (Zulassung der Revision: "Die Revision ist nur zuzulassen, wenn" Nr. 1 to Nr. 3). Out of scope: Abs. 1 (the statement that the Revision is granted when the court of appeal or the BVerwG on complaint admitted it), and Abs. 3 (the BVerwG is bound by the admission). The scope trigger E0 is taken from the Abs. 1 wording ("Urteil des Oberverwaltungsgerichts (§ 49 Nr. 1) und gegen Beschlüsse nach § 47 Abs. 5 Satz 1") only to say which decisions the Abs. 2 conditions are applied to.

The slice contains no numeric threshold. The cross-references (§ 49 Nr. 1, § 47 Abs. 5 Satz 1) are not quantities, so the model uses BOOL elements only and no integer kinds.

## Tatbestand → elements

| Element id | Kind | Slice words (verbatim) | Role |
|---|---|---|---|
| `ovg_decision_in_scope` | BOOL | "Gegen das Urteil des Oberverwaltungsgerichts (§ 49 Nr. 1) und gegen Beschlüsse nach § 47 Abs. 5 Satz 1" | trigger (E0) |
| `grundsaetzliche_bedeutung` | BOOL | "die Rechtssache grundsätzliche Bedeutung hat" | Nr. 1 |
| `abweicht_von_hoeherrichterlicher_entscheidung` | BOOL | "das Urteil von einer Entscheidung des Bundesverwaltungsgerichts, des Gemeinsamen Senats der obersten Gerichtshöfe des Bundes oder des Bundesverfassungsgerichts abweicht" | Nr. 2, first part |
| `beruht_auf_abweichung` | BOOL | "und auf dieser Abweichung beruht" | Nr. 2, second part |
| `verfahrensmangel_geltend_gemacht` | BOOL | "ein Verfahrensmangel geltend gemacht wird" | Nr. 3, first part |
| `verfahrensmangel_vorliegend_erheblich` | BOOL | "und vorliegt, auf dem die Entscheidung beruhen kann" | Nr. 3, second part |

Nr. 2 and Nr. 3 each join two conditions with "und". Nr. 2 is split into its deviation and its causal link. Nr. 3 is split into the assertion of the defect and the defect that exists and may affect the decision.

## Verdict rule

- **Silent:** `ovg_decision_in_scope` is false. The Abs. 2 conditions are not applied.
- **Holds:** `ovg_decision_in_scope` is true and at least one of the following holds: `grundsaetzliche_bedeutung`; (`abweicht_von_hoeherrichterlicher_entscheidung` and `beruht_auf_abweichung`); (`verfahrensmangel_geltend_gemacht` and `verfahrensmangel_vorliegend_erheblich`). The Revision admission conditions of Abs. 2 are met.
- **Negated:** `ovg_decision_in_scope` is true and no ground above is met.

The manifest expresses this as `holds = all[ovg_decision_in_scope, any[grundsaetzliche_bedeutung, all[…], all[…]]]`, and `trigger = ovg_decision_in_scope`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: Nr. 1 alone flips Negated to Holds (one element differs). For Nr. 2, the deviation without the causal link stays Negated, and adding `beruht_auf_abweichung` flips it to Holds.
- `holds_requires_scope`: Holds forces the scope trigger.

`export.lean`: `evalVerdict` with the same six arguments in element order, with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds eight fixtures covering Holds (Nr. 1, Nr. 2, Nr. 3), Negated (no ground, Nr. 2 without causal link, Nr. 3 without the defect being relevant) and Silent (trigger absent, with all or some grounds present).

## Opposing seats

`seats/klaeger.json` (appellant) and `seats/beklagter.json` (respondent) each map the same six core fields under distinct question wording. Both seats use `cli_tool` `eval_tatbestand_v1`.

## Contested doctrine (*Streitstand*)

Not recorded in `registers/forks.json`. The model takes the six elements as Boolean inputs and does not decide how "grundsätzliche Bedeutung" (Nr. 1) or "beruhen" (Nr. 2 and Nr. 3) are to be read.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
