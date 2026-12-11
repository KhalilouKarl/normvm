# VwGO § 139 Abs. 1 — Einlegung der Revision

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 139, 191721, 193255, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Die Revision ist bei dem Gericht, dessen Urteil angefochten wird, innerhalb eines Monats nach Zustellung des vollständigen Urteils oder des Beschlusses über die Zulassung der Revision nach § 134 Abs. 3 Satz 2 schriftlich einzulegen. Die Revisionsfrist ist auch gewahrt, wenn die Revision innerhalb der Frist bei dem Bundesverwaltungsgericht eingelegt wird. Die Revision muß das angefochtene Urteil bezeichnen.</P><P>(2) Wird der Beschwerde gegen die Nichtzulassung der Revision abgeholfen oder läßt das Bundesverwaltungsgericht die Revision zu, so wird das Beschwerdeverfahren als Revisionsverfahren fortgesetzt, wenn nicht das Bundesverwaltungsgericht das angefochtene Urteil nach § 133 Abs. 6 aufhebt; der Einlegung einer Revision durch den Beschwerdeführer bedarf es nicht. Darauf ist in dem Beschluß hinzuweisen.</P><P>(3) Die Revision ist innerhalb von zwei Monaten nach Zustellung des vollständigen Urteils oder des Beschlusses über die Zulassung der Revision nach § 134 Abs. 3 Satz 2 zu begründen; im Falle des Absatzes 2 beträgt die Begründungsfrist einen Monat nach Zustellung des Beschlusses über die Zulassung der Revision. Die Begründung ist bei dem Bundesverwaltungsgericht einzureichen. Die Begründungsfrist kann auf einen vor ihrem Ablauf gestellten Antrag von dem Vorsitzenden verlängert werden. Die Begründung muß einen bestimmten Antrag enthalten, die verletzte Rechtsnorm und, soweit Verfahrensmängel gerügt werden, die Tatsachen angeben, die den Mangel ergeben.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 139 Abs. 1** (Einlegung der Revision bei dem Gericht, dessen Urteil angefochten wird, innerhalb eines Monats, schriftlich, mit Bezeichnung des angefochtenen Urteils). Sentence 1 carries the filing conditions, sentence 2 is the alternative filing court (Bundesverwaltungsgericht), and sentence 3 is the designation requirement.

Out of scope: Abs. 2 (Fortsetzung des Beschwerdeverfahrens als Revisionsverfahren) and Abs. 3 (Begründungsfrist, Inhalt der Begründung, Verlängerung). The Zustellung event (des vollständigen Urteils oder des Beschlusses nach § 134 Abs. 3 Satz 2) is taken as part of the input fact `filed_within_one_month` and is not modelled as a separate element. The cross-reference to § 134 Abs. 3 Satz 2 is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `revision_against_judgment` (trigger) | BOOL | `dessen Urteil angefochten wird` (Satz 1) | `revisionAgainstJudgment` |
| `filed_within_one_month` | BOOL | `innerhalb eines Monats nach Zustellung` (Satz 1) | `filedWithinOneMonth` |
| `filed_in_writing` | BOOL | `schriftlich einzulegen` (Satz 1) | `filedInWriting` |
| `filed_with_competent_court` | BOOL | `bei dem Gericht, dessen Urteil angefochten wird` (Satz 1) or `bei dem Bundesverwaltungsgericht eingelegt` (Satz 2) | `filedWithCompetentCourt` |
| `judgment_designated` | BOOL | `Die Revision muß das angefochtene Urteil bezeichnen.` (Satz 3) | `judgmentDesignated` |

No element is an integer: the only period in the slice is stated as `eines Monats`, which is modelled as the BOOL element `filed_within_one_month` (no DAYS or ENUM element). The consequence of the filing (that the Revisionsfrist is kept) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, and `filed_within_one_month`, `filed_in_writing`, `filed_with_competent_court` and `judgment_designated` all hold (`holds` = `all` of the five elements).
- **`Negated`:** the trigger holds but at least one of the four filing conditions fails. Example: `Negated` with `filed_in_writing` false.
- **`Silent`:** the trigger fails. No judgment is challenged by revision, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS139`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same revision filed within one month (`factsHolds`, `Holds`) versus filed outside the one-month period (`factsLate`, `Negated`). Only `filed_within_one_month` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and all four filing conditions.
- `silent_requires_no_revision`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/revisionsklaeger.json` (Revisionskläger) and `seats/revisionsbeklagter.json` (Revisionsbeklagter). Each seat question for `filed_with_competent_court` asks about both statutory alternatives (the court whose judgment is challenged, and the Bundesverwaltungsgericht). `tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (multiple failures), `Silent` (no revision, all false), `Silent` (trigger flipped from the `Holds` vector), and one isolated flip per filing condition from the `Holds` vector (each gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the Zustellung date is established, whether the Urteil is complete, the Begründungsfrist under Abs. 3, the admissibility of the Revision, or the procedural consequences of a late or defective filing.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
