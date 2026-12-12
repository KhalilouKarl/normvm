# FamFG § 75 — Sprungrechtsbeschwerde

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 75, 210832, 211656, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Gegen die im ersten Rechtszug erlassenen Beschlüsse, die ohne Zulassung der Beschwerde unterliegen, findet auf Antrag unter Übergehung der Beschwerdeinstanz unmittelbar die Rechtsbeschwerde (Sprungrechtsbeschwerde) statt, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>die Beteiligten in die Übergehung der Beschwerdeinstanz einwilligen und</LA></DD><DT>2.</DT><DD Font="normal"><LA>das Rechtsbeschwerdegericht die Sprungrechtsbeschwerde zulässt.</LA></DD></DL>Der Antrag auf Zulassung der Sprungrechtsbeschwerde und die Erklärung der Einwilligung gelten als Verzicht auf das Rechtsmittel der Beschwerde.</P><P>(2) Die Sprungrechtsbeschwerde ist in der in § 63 bestimmten Frist einzulegen. Für das weitere Verfahren gilt § 566 Abs. 2 bis 8 der Zivilprozessordnung entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 75 Abs. 1** (Sprungrechtsbeschwerde against a first-instance decision that is subject to appeal without leave). Sentence structure of Abs. 1: the direct appeal on points of law is available `auf Antrag` and `unter Übergehung der Beschwerdeinstanz` when two conditions are met, `1.` `die Beteiligten in die Übergehung der Beschwerdeinstanz einwilligen` and `2.` `das Rechtsbeschwerdegericht die Sprungrechtsbeschwerde zulässt`. The decision must be one `die ohne Zulassung der Beschwerde unterliegen`.

Out of scope: Abs. 1 Satz 2 (`Der Antrag auf Zulassung der Sprungrechtsbeschwerde und die Erklärung der Einwilligung gelten als Verzicht auf das Rechtsmittel der Beschwerde.`), which states a consequence and is not modelled as an input. Abs. 2 (deadline under § 63 and the reference to § 566 Abs. 2 bis 8 ZPO) is out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `antrag_gestellt` (trigger) | BOOL | `findet auf Antrag` | `antragGestellt` |
| `decision_appealable_without_leave` | BOOL | `die ohne Zulassung der Beschwerde unterliegen` | `decisionAppealableWithoutLeave` |
| `parties_consent_bypass` | BOOL | `die Beteiligten in die Übergehung der Beschwerdeinstanz einwilligen` (Nr. 1) | `partiesConsentBypass` |
| `rechtsbeschwerdegericht_admits` | BOOL | `das Rechtsbeschwerdegericht die Sprungrechtsbeschwerde zulässt` (Nr. 2) | `rechtsbeschwerdegerichtAdmits` |

No element is an integer: the modelled subsection states no amount, period or count. The consequence (`findet ... die Rechtsbeschwerde ... statt`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds and `decision_appealable_without_leave`, `parties_consent_bypass` and `rechtsbeschwerdegericht_admits` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the other three conditions fails.
- **`Silent`:** the trigger fails. No application for the direct appeal on points of law has been filed, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS75`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with all conditions met, `Holds`, versus the same case without the consent of the parties, `Negated`. Only `parties_consent_bypass` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). `tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (multiple failures), `Negated` (partial failure), two `Silent` cases (no application, and application with the other conditions met), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other three give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, whether the parties' consent is effective, the reasons for admitting or refusing the direct appeal, or the procedural consequences of a decision under Abs. 1.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
