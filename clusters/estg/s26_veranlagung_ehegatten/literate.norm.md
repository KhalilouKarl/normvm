# EStG § 26 — Veranlagung von Ehegatten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 26, 651810, 654298, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Ehegatten können zwischen der Einzelveranlagung (§ 26a) und der Zusammenveranlagung (§ 26b) wählen, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>beide unbeschränkt einkommensteuerpflichtig im Sinne des § 1 Absatz 1 oder 2 oder des § 1a sind,</LA></DD><DT>2.</DT><DD Font="normal"><LA>sie nicht dauernd getrennt leben und</LA></DD><DT>3.</DT><DD Font="normal"><LA>bei ihnen die Voraussetzungen aus den Nummern 1 und 2 zu Beginn des Veranlagungszeitraums vorgelegen haben oder im Laufe des Veranlagungszeitraums eingetreten sind.</LA></DD></DL> <SUP class="Rec">2</SUP>Hat ein Ehegatte in dem Veranlagungszeitraum, in dem seine zuvor bestehende Ehe aufgelöst worden ist, eine neue Ehe geschlossen und liegen bei ihm und dem neuen Ehegatten die Voraussetzungen des Satzes 1 vor, bleibt die zuvor bestehende Ehe für die Anwendung des Satzes 1 unberücksichtigt.</P><P>(2) <SUP class="Rec">1</SUP>Ehegatten werden einzeln veranlagt, wenn einer der Ehegatten die Einzelveranlagung wählt. <SUP class="Rec">2</SUP>Ehegatten werden zusammen veranlagt, wenn beide Ehegatten die Zusammenveranlagung wählen. <SUP class="Rec">3</SUP>Die Wahl wird für den betreffenden Veranlagungszeitraum durch Angabe in der Steuererklärung getroffen. <SUP class="Rec">4</SUP>Die Wahl der Veranlagungsart innerhalb eines Veranlagungszeitraums kann nach Eintritt der Unanfechtbarkeit des Steuerbescheids nur noch geändert werden, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>ein Steuerbescheid, der die Ehegatten betrifft, aufgehoben, geändert oder berichtigt wird und</LA></DD><DT>2.</DT><DD Font="normal"><LA>die Änderung der Wahl der Veranlagungsart der zuständigen Finanzbehörde bis zum Eintritt der Unanfechtbarkeit des Änderungs- oder Berichtigungsbescheids schriftlich oder elektronisch mitgeteilt oder zur Niederschrift erklärt worden ist und</LA></DD><DT>3.</DT><DD Font="normal"><LA>der Unterschiedsbetrag aus der Differenz der festgesetzten Einkommensteuer entsprechend der bisher gewählten Veranlagungsart und der festzusetzenden Einkommensteuer, die sich bei einer geänderten Ausübung der Wahl der Veranlagungsarten ergeben würde, positiv ist. <SUP class="Rec">2</SUP>Die Einkommensteuer der einzeln veranlagten Ehegatten ist hierbei zusammenzurechnen.</LA></DD></DL></P><P>(3) Wird von dem Wahlrecht nach Absatz 2 nicht oder nicht wirksam Gebrauch gemacht, so ist eine Zusammenveranlagung durchzuführen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 26 Abs. 1 Satz 1** (Wahlrecht der Ehegatten zwischen der Einzelveranlagung und der Zusammenveranlagung). The words `Ehegatten können ... wählen, wenn` set the rule; the three numbered conditions (`1.` to `3.`) are the elements. The other subsections are out of scope: Abs. 1 Satz 2 (a later marriage of a spouse is disregarded), Abs. 2 (form and timing of the choice, and its later change) and Abs. 3 (the default of a joint assessment when no valid choice is made). Only the statutory text printed above is modelled; no other statute is quoted.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `ehegatten` (trigger) | BOOL | `Ehegatten` (subject of Abs. 1 Satz 1, precondition of the choice) | `ehegatten` |
| `beide_unbeschraenkt_steuerpflichtig` | BOOL | `beide unbeschränkt einkommensteuerpflichtig im Sinne des § 1 Absatz 1 oder 2 oder des § 1a sind` (Nr. 1) | `beideUnbeschraenkt` |
| `nicht_dauernd_getrennt` | BOOL | `sie nicht dauernd getrennt leben` (Nr. 2) | `nichtDauerndGetrennt` |
| `voraussetzungen_zu_beginn_oder_im_laufe` | BOOL | `bei ihnen die Voraussetzungen aus den Nummern 1 und 2 zu Beginn des Veranlagungszeitraums vorgelegen haben oder im Laufe des Veranlagungszeitraums eingetreten sind` (Nr. 3) | `voraussetzungenZeitpunkt` |

No element is an integer: the slice states no amount, day count or rate for this subsection. The consequence (`können ... wählen`, the option to choose between the two assessment types) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met, so the choice is available.

## Verdict rule

- **`Holds`:** the trigger holds, and `beide_unbeschraenkt_steuerpflichtig`, `nicht_dauernd_getrennt` and `voraussetzungen_zu_beginn_oder_im_laufe` all hold.
- **`Negated`:** the trigger holds but at least one of the three numbered conditions fails. Example: `ESTG26-C2-MULTIPLE-FAILURES-NEGATED`.
- **`Silent`:** the trigger fails, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS26`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same couple with all conditions met, `Holds`, versus the same couple where only the timing condition of Nr. 3 is not met, `Negated`.
- `holds_requires_all_elements`: `Holds` forces every element to hold.
- `silent_requires_no_spouses`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/finanzbehoerde.json` (Finanzbehörde) and `seats/steuerpflichtiger_ehegatte.json` (steuerpflichtiger Ehegatte). Each seat question covers every statutory alternative of its element, including `§ 1 Absatz 1 oder 2 oder § 1a` for Nr. 1 and both `zu Beginn` and `im Laufe` for Nr. 3. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (all false), `Silent` (trigger flip from the `Holds` vector) and one isolated flip per numbered condition from the `Holds` vector (each gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model the choice itself, its form under Abs. 2, the later change of a choice under Abs. 2 Satz 4, the default under Abs. 3, the consequences of Abs. 1 Satz 2 or the tax computation.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
