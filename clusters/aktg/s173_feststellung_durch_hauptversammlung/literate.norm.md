# AktG § 173 — Feststellung durch die Hauptversammlung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 173, 389927, 391306, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Haben Vorstand und Aufsichtsrat beschlossen, die Feststellung des Jahresabschlusses der Hauptversammlung zu überlassen, oder hat der Aufsichtsrat den Jahresabschluß nicht gebilligt, so stellt die Hauptversammlung den Jahresabschluß fest. Hat der Aufsichtsrat eines Mutterunternehmens (§ 290 Abs. 1, 2 des Handelsgesetzbuchs) den Konzernabschluss nicht gebilligt, so entscheidet die Hauptversammlung über die Billigung.</P><P>(2) Auf den Jahresabschluß sind bei der Feststellung die für seine Aufstellung geltenden Vorschriften anzuwenden. Die Hauptversammlung darf bei der Feststellung des Jahresabschlusses nur die Beträge in Gewinnrücklagen einstellen, die nach Gesetz oder Satzung einzustellen sind.</P><P>(3) Ändert die Hauptversammlung einen von einem Abschlußprüfer auf Grund gesetzlicher Verpflichtung geprüften Jahresabschluß, so werden vor der erneuten Prüfung nach § 316 Abs. 3 des Handelsgesetzbuchs von der Hauptversammlung gefaßte Beschlüsse über die Feststellung des Jahresabschlusses und die Gewinnverwendung erst wirksam, wenn auf Grund der erneuten Prüfung ein hinsichtlich der Änderungen uneingeschränkter Bestätigungsvermerk erteilt worden ist. Sie werden nichtig, wenn nicht binnen zwei Wochen seit der Beschlußfassung ein hinsichtlich der Änderungen uneingeschränkter Bestätigungsvermerk erteilt wird.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 173 Abs. 3** (Änderung eines geprüften Jahresabschlusses durch die Hauptversammlung). Satz 1 carries the condition of effectiveness (`werden … erst wirksam, wenn auf Grund der erneuten Prüfung ein hinsichtlich der Änderungen uneingeschränkter Bestätigungsvermerk erteilt worden ist`). Satz 2 carries the time limit (`Sie werden nichtig, wenn nicht binnen zwei Wochen seit der Beschlußfassung ein hinsichtlich der Änderungen uneingeschränkter Bestätigungsvermerk erteilt wird`).

Out of scope: Abs. 1 (Feststellung des Jahresabschlusses durch die Hauptversammlung bei Überlassung oder Nichtbilligung, einschließlich des Satzes zum Konzernabschluss), and Abs. 2 (Maßgabe der Aufstellungsvorschriften und die Gewinnrücklagen-Grenze). The reference `§ 316 Abs. 3 des Handelsgesetzbuchs` appears only inside the label of the re-audit element; no HGB text is modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `hv_amends_audited_annual_statement` (trigger) | BOOL | `Ändert die Hauptversammlung einen von einem Abschlußprüfer auf Grund gesetzlicher Verpflichtung geprüften Jahresabschluß` | `hvAmendsAuditedAnnualStatement` |
| `reaudit_unqualified_opinion` | BOOL | `wenn auf Grund der erneuten Prüfung ein hinsichtlich der Änderungen uneingeschränkter Bestätigungsvermerk erteilt worden ist` (Satz 1) | `reauditUnqualifiedOpinion` |
| `opinion_within_two_weeks` | BOOL | `wenn nicht binnen zwei Wochen seit der Beschlußfassung ein … Bestätigungsvermerk erteilt wird` (Satz 2, the negation of this condition is the nullity case) | `opinionWithinTwoWeeks` |

No element is an integer: the period is stated as `zwei Wochen` and is therefore modelled as the Boolean `opinion_within_two_weeks`. The consequences (`wirksam`, `nichtig`) are not input elements. `Holds` means that the conditions of Abs. 3 are met, so the resolutions become effective and are not void.

## Verdict rule

- **`Holds`:** the trigger holds, `reaudit_unqualified_opinion` holds and `opinion_within_two_weeks` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the unqualified opinion is missing, or it is not issued within two weeks.
- **`Silent`:** the trigger fails. No audited annual statement is amended by the general meeting, so Abs. 3 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS173`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same amendment with the unqualified opinion issued in time, `Holds`, versus the same amendment with the opinion issued only after two weeks, `Negated`. Only `opinion_within_two_weeks` differs.
- `holds_requires_all_elements`: `Holds` forces all three elements.
- `silent_requires_no_amendment`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/aktionaer.json` (Aktionär) and `seats/gesellschaft.json` (Gesellschaft). `tests/mirror_cases.json` holds six cases: `Holds` (all conditions), `Negated` (opinion missing and not timely), `Silent` (no amendment), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; the opinion flip and the two-week flip give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 are met in the input facts. It does not model how the amendment came about, how the re-audit is carried out, or the content of the resolutions on the Feststellung and the Gewinnverwendung.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
