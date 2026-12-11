# SGG § 153 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 153, 188579, 189823, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Für das Verfahren vor den Landessozialgerichten gelten die Vorschriften über das Verfahren im ersten Rechtszug mit Ausnahme der §§ 91, 105 entsprechend, soweit sich aus diesem Unterabschnitt nichts anderes ergibt.</P><P>(2) Das Landessozialgericht kann in dem Urteil über die Berufung von einer weiteren Darstellung der Entscheidungsgründe absehen, soweit es die Berufung aus den Gründen der angefochtenen Entscheidung als unbegründet zurückweist.</P><P>(3) Das Urteil ist von den Mitgliedern des Senats zu unterschreiben. Ist ein Mitglied verhindert, so vermerkt der Vorsitzende, bei dessen Verhinderung der dienstälteste beisitzende Berufsrichter, dies unter dem Urteil mit Angabe des Hinderungsgrunds.</P><P>(4) Das Landessozialgericht kann, außer in den Fällen des § 105 Abs. 2 Satz 1, die Berufung durch Beschluß zurückweisen, wenn es sie einstimmig für unbegründet und eine mündliche Verhandlung nicht für erforderlich hält. Die Beteiligten sind vorher zu hören. § 158 Satz 3 und 4 gilt entsprechend.</P><P>(5) Der Senat kann in den Fällen des § 105 Abs. 2 Satz 1 durch Beschluss die Berufung dem Berichterstatter übertragen, der zusammen mit den ehrenamtlichen Richtern entscheidet.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 153 Abs. 4** (Zurückweisung der Berufung durch Beschluss durch das Landessozialgericht). Sentence 1 carries the conditions of the rule (`Das Landessozialgericht kann, außer in den Fällen des § 105 Abs. 2 Satz 1, die Berufung durch Beschluß zurückweisen, wenn es sie einstimmig für unbegründet und eine mündliche Verhandlung nicht für erforderlich hält.`). Sentence 2 (`Die Beteiligten sind vorher zu hören.`) is a further condition. Sentence 3 (`§ 158 Satz 3 und 4 gilt entsprechend.`) is a cross-reference and is not modelled.

Out of scope: Abs. 1 (procedure reference), Abs. 2 (omission of reasons), Abs. 3 (signing of the judgment), Abs. 5 (transfer to the Berichterstatter). Also out of scope: the content of § 105 Abs. 2 Satz 1 and § 158 Satz 3 and 4, which appear only as cross-references. § 105 Abs. 2 Satz 1 enters only as the Boolean exception `excluded_105_abs2_case`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `appeal_before_lsg` (trigger) | BOOL | `die Berufung` (Abs. 4 Satz 1, presupposed by `die Berufung durch Beschluß zurückweisen`) | `appealBeforeLsg` |
| `unanimous_unfounded` | BOOL | `wenn es sie einstimmig für unbegründet` | `unanimousUnfounded` |
| `oral_hearing_not_required` | BOOL | `eine mündliche Verhandlung nicht für erforderlich hält` | `oralHearingNotRequired` |
| `parties_heard_beforehand` | BOOL | `Die Beteiligten sind vorher zu hören.` (Satz 2) | `partiesHeardBeforehand` |
| `excluded_105_abs2_case` | BOOL | `außer in den Fällen des § 105 Abs. 2 Satz 1` (exception) | `excluded105Abs2Case` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`zurückweisen` by `Beschluß`) is not an input element. `Holds` means that the conditions of Abs. 4 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `unanimous_unfounded`, `oral_hearing_not_required` and `parties_heard_beforehand` hold, and `excluded_105_abs2_case` does not hold (`holds` = `all` of the four positive elements and `not` of the exception).
- **`Negated`:** the trigger holds but at least one condition fails or the exception applies. Example: `Negated` with the exception present (`factsExcluded`).
- **`Silent`:** the trigger fails. No appeal is to be decided by the Landessozialgericht, so Abs. 4 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.SggS153`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same appeal with all conditions met, `Holds`, versus the same appeal with the § 105 Abs. 2 Satz 1 exception present, `Negated`. Only `excluded_105_abs2_case` differs.
- `holds_requires_all_elements`: `Holds` forces every condition and the absence of the exception.
- `silent_requires_no_appeal`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/berufungsklaeger.json` (Berufungskläger) and `seats/berufungsbeklagter.json` (Berufungsbeklagter). `tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (multiple failures), `Silent` (no appeal, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the others give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 4 are met in the input facts. It does not model how the facts are established, the reasons given in a decision, or the procedural consequences of a decision under Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
