# AktG § 117 — Schadenersatzpflicht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 117, 251092, 253755, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Wer vorsätzlich unter Benutzung seines Einflusses auf die Gesellschaft ein Mitglied des Vorstands oder des Aufsichtsrats, einen Prokuristen oder einen Handlungsbevollmächtigten dazu bestimmt, zum Schaden der Gesellschaft oder ihrer Aktionäre zu handeln, ist der Gesellschaft zum Ersatz des ihr daraus entstehenden Schadens verpflichtet. Er ist auch den Aktionären zum Ersatz des ihnen daraus entstehenden Schadens verpflichtet, soweit sie, abgesehen von einem Schaden, der ihnen durch Schädigung der Gesellschaft zugefügt worden ist, geschädigt worden sind.</P><P>(2) Neben ihm haften als Gesamtschuldner die Mitglieder des Vorstands und des Aufsichtsrats, wenn sie unter Verletzung ihrer Pflichten gehandelt haben. Ist streitig, ob sie die Sorgfalt eines ordentlichen und gewissenhaften Geschäftsleiters angewandt haben, so trifft sie die Beweislast. Der Gesellschaft und auch den Aktionären gegenüber tritt die Ersatzpflicht der Mitglieder des Vorstands und des Aufsichtsrats nicht ein, wenn die Handlung auf einem gesetzmäßigen Beschluß der Hauptversammlung beruht. Dadurch, daß der Aufsichtsrat die Handlung gebilligt hat, wird die Ersatzpflicht nicht ausgeschlossen.</P><P>(3) Neben ihm haftet ferner als Gesamtschuldner, wer durch die schädigende Handlung einen Vorteil erlangt hat, sofern er die Beeinflussung vorsätzlich veranlaßt hat.</P><P>(4) Für die Aufhebung der Ersatzpflicht gegenüber der Gesellschaft gilt sinngemäß § 93 Abs. 4 Satz 3 und 4.</P><P>(5) Der Ersatzanspruch der Gesellschaft kann auch von den Gläubigern der Gesellschaft geltend gemacht werden, soweit sie von dieser keine Befriedigung erlangen können. Den Gläubigern gegenüber wird die Ersatzpflicht weder durch einen Verzicht oder Vergleich der Gesellschaft noch dadurch aufgehoben, daß die Handlung auf einem Beschluß der Hauptversammlung beruht. Ist über das Vermögen der Gesellschaft das Insolvenzverfahren eröffnet, so übt während dessen Dauer der Insolvenzverwalter oder der Sachwalter das Recht der Gläubiger aus.</P><P>(6) Die Ansprüche aus diesen Vorschriften verjähren in fünf Jahren.</P><P>(7) Diese Vorschriften gelten nicht, wenn das Mitglied des Vorstands oder des Aufsichtsrats, der Prokurist oder der Handlungsbevollmächtigte durch Ausübung <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Leitungsmacht auf Grund eines Beherrschungsvertrags oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">der Leitungsmacht einer Hauptgesellschaft (§ 319), in die die Gesellschaft eingegliedert ist,</LA></DD> </DL>zu der schädigenden Handlung bestimmt worden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 117 Abs. 1** (Schadenersatzpflicht bei vorsätzlicher Beeinflussung eines Organmitglieds, Prokuristen oder Handlungsbevollmächtigten zum Schaden der Gesellschaft oder ihrer Aktionäre). Abs. 1 Satz 1 carries the conditions of the rule (`Wer vorsätzlich unter Benutzung seines Einflusses auf die Gesellschaft ein Mitglied des Vorstands oder des Aufsichtsrats, einen Prokuristen oder einen Handlungsbevollmächtigten dazu bestimmt, zum Schaden der Gesellschaft oder ihrer Aktionäre zu handeln`). The consequence (`ist der Gesellschaft zum Ersatz des ihr daraus entstehenden Schadens verpflichtet`) is not an input element.

Out of scope: Abs. 1 Satz 2 (Aktionärsschaden), Abs. 2 (Gesamtschuld, Beweislast, Hauptversammlungsbeschluss, Billigung durch den Aufsichtsrat), Abs. 3 (Gesamtschuld des Vorteilsempfängers), Abs. 4 (Verzicht), Abs. 5 (Gläubigerrecht, Insolvenz), Abs. 6 (Verjährung) and Abs. 7 (Ausschluss bei Beherrschungsvertrag oder Eingliederung).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `influence_used` (trigger) | BOOL | `unter Benutzung seines Einflusses auf die Gesellschaft` | `influenceUsed` |
| `intentional_determination` | BOOL | `vorsätzlich … dazu bestimmt, zum Schaden der Gesellschaft oder ihrer Aktionäre zu handeln` | `intentionalDetermination` |
| `target_is_organ_or_agent` | BOOL | `ein Mitglied des Vorstands oder des Aufsichtsrats, einen Prokuristen oder einen Handlungsbevollmächtigten` | `targetIsOrganOrAgent` |

No element is an integer: Abs. 1 states no amount, period or count. `Holds` means that the conditions of Abs. 1 are met, that is, that the consequence of Abs. 1 applies.

## Verdict rule

- **`Holds`:** the trigger holds, the intentional determination holds and the determined person is in one of the listed roles (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the determination is not intentional or the determined person is outside the listed roles.
- **`Silent`:** the trigger fails. No use of influence on the company is present, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS117`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same act with all conditions met, `Holds`, versus the same act with the role element absent, `Negated`. Only `target_is_organ_or_agent` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_influence`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger_gesellschaft.json` (Gesellschaft als Ersatzgläubigerin) and `seats/beklagter_organmitglied.json` (in Anspruch genommene Person). The seat question for `target_is_organ_or_agent` names all four statutory alternatives (Vorstand, Aufsichtsrat, Prokurist, Handlungsbevollmächtigter). The seat question for `intentional_determination` names both purposes (Schaden der Gesellschaft, Schaden der Aktionäre).

`tests/mirror_cases.json` holds six cases with distinct input vectors: `Holds` (all true), `Silent` (trigger flipped from `Holds`), `Negated` (determination flipped from `Holds`), `Negated` (role flipped from `Holds`), `Negated` (multiple failures) and `Silent` (no influence, all false).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, how the Vorsatz is proved, the damage amount, the Gesamtschuld among several liable persons, or the exceptions in Abs. 2 to Abs. 7.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
