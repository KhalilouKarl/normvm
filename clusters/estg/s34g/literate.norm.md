# EStG § 34g — Zuwendungen an Vereine ohne Parteicharakter

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 34g, 770048, 772135, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P><SUP class="Rec">1</SUP>Die tarifliche Einkommensteuer, vermindert um die sonstigen Steuerermäßigungen mit Ausnahme des § 34f Absatz 3, ermäßigt sich bei Zuwendungen an <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">politische Parteien im Sinne des § 2 des Parteiengesetzes, sofern die jeweilige Partei nicht gemäß § 18 Absatz 7 des Parteiengesetzes von der staatlichen Teilfinanzierung ausgeschlossen ist, und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Vereine ohne Parteicharakter, wenn <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">der Zweck des Vereins ausschließlich darauf gerichtet ist, durch Teilnahme mit eigenen Wahlvorschlägen an Wahlen auf Bundes-, Landes- oder Kommunalebene bei der politischen Willensbildung mitzuwirken, und</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">der Verein auf Bundes-, Landes- oder Kommunalebene bei der jeweils letzten Wahl wenigstens ein Mandat errungen oder der zuständigen Wahlbehörde oder dem zuständigen Wahlorgan angezeigt hat, dass er mit eigenen Wahlvorschlägen auf Bundes-, Landes- oder Kommunalebene an der jeweils nächsten Wahl teilnehmen will.</LA></DD></DL> <SUP class="Rec">2</SUP>Nimmt der Verein an der jeweils nächsten Wahl nicht teil, wird die Ermäßigung nur für die bis zum Wahltag an ihn geleisteten Beiträge und Spenden gewährt. <SUP class="Rec">3</SUP>Die Ermäßigung für Beiträge und Spenden an den Verein wird erst wieder gewährt, wenn er sich mit eigenen Wahlvorschlägen an einer Wahl beteiligt hat. <SUP class="Rec">4</SUP>Die Ermäßigung wird in diesem Fall nur für Beiträge und Spenden gewährt, die nach Beginn des Jahres, in dem die Wahl stattfindet, geleistet werden.</LA></DD></DL> <SUP class="Rec">2</SUP>Die Ermäßigung beträgt 50 Prozent der Ausgaben, höchstens jeweils 1 650 Euro für Ausgaben nach den Nummern 1 und 2, im Fall der Zusammenveranlagung von Ehegatten höchstens jeweils 3 300 Euro. <SUP class="Rec">3</SUP>§ 10b Absatz 3 und 4 gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 34g Abs. 1 Satz 1 Nr. 2** (Ermäßigung bei Zuwendungen an Vereine ohne Parteicharakter, Buchst. a und b). The rule of sentence 1 reads `ermäßigt sich bei Zuwendungen an … Vereine ohne Parteicharakter, wenn a) … und b) …`. Out of scope: Abs. 1 Satz 1 Nr. 1 (politische Parteien, Ausschluss nach § 18 Absatz 7 des Parteiengesetzes), Satz 2 to 4 (later limitation of the reduction for Beiträge und Spenden after a non-participation in the next election), Abs. 1 Satz 2 (amount of the reduction: 50 Prozent, höchstens 1 650 Euro) and Satz 3 (cross-reference to § 10b Absatz 3 und 4). The amount and the cap are not modelled as elements, because they are the measure of the consequence.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `zuwendung_an_verein_ohne_parteicharakter` (trigger) | BOOL | `Zuwendungen an … Vereine ohne Parteicharakter` | `zuwendungAnVereinOhneParteicharakter` |
| `verein_ausschliesslich_wahlzweck` | BOOL | `der Zweck des Vereins ausschließlich darauf gerichtet ist, durch Teilnahme mit eigenen Wahlvorschlägen an Wahlen … mitzuwirken` (Buchst. a) | `vereinAusschliesslichWahlzweck` |
| `verein_mandat_oder_wahlanzeige` | BOOL | `der Verein … wenigstens ein Mandat errungen oder … angezeigt hat, dass er … an der jeweils nächsten Wahl teilnehmen will` (Buchst. b; the two alternatives `errungen` and `angezeigt` are kept in one element) | `vereinMandatOderWahlanzeige` |

No element is an integer: the operative conditions of this subsection state no amount, period or count.

## Verdict rule

- **`Holds`:** the trigger holds, and `verein_ausschliesslich_wahlzweck` and `verein_mandat_oder_wahlanzeige` both hold (`holds` = `all` of the two conditions).
- **`Negated`:** the trigger holds, but at least one of Buchst. a) or b) fails.
- **`Silent`:** the trigger fails. No donation to an association without party character is made, so § 34g Abs. 1 Satz 1 Nr. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS34g`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same donation with Buchst. a) and b) met, `Holds`, versus the same donation with Buchst. a) not met, `Negated`. Only `verein_ausschliesslich_wahlzweck` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both Buchst. conditions.
- `silent_requires_no_donation`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger, Zuwender) and `seats/finanzamt.json` (Finanzamt). `tests/mirror_cases.json` holds seven cases: `Holds`, `Silent` (no donation, all false), `Silent` (trigger absent, mixed inputs), `Negated` (neither Buchst. a) nor b) met), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, each Buchst. flip gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 Nr. 2 are met in the input facts. It does not model the amount of the reduction, the limitation in Satz 2 to 4, the Nr. 1 alternative for political parties, or how the facts are established.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
