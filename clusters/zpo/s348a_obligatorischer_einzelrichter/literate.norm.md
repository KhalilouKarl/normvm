# ZPO § 348a — Obligatorischer Einzelrichter

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 348a, 499008, 500628, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Ist eine originäre Einzelrichterzuständigkeit nach § 348 Abs. 1 nicht begründet, überträgt die Zivilkammer die Sache durch Beschluss einem ihrer Mitglieder als Einzelrichter zur Entscheidung, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Sache keine besonderen Schwierigkeiten tatsächlicher oder rechtlicher Art aufweist,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Rechtssache keine grundsätzliche Bedeutung hat und</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">nicht bereits im Haupttermin vor der Zivilkammer zur Hauptsache verhandelt worden ist, es sei denn, dass inzwischen ein Vorbehalts-, Teil- oder Zwischenurteil ergangen ist.</LA></DD> </DL> </P><P>(2) Der Einzelrichter legt den Rechtsstreit der Zivilkammer zur Entscheidung über eine Übernahme vor, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">sich aus einer wesentlichen Änderung der Prozesslage besondere tatsächliche oder rechtliche Schwierigkeiten der Sache oder die grundsätzliche Bedeutung der Rechtssache ergeben oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Parteien dies übereinstimmend beantragen.</LA></DD> </DL>Die Kammer übernimmt den Rechtsstreit, wenn die Voraussetzungen nach Satz 1 Nr. 1 vorliegen. Sie entscheidet hierüber nach Anhörung der Parteien durch Beschluss. Eine erneute Übertragung auf den Einzelrichter ist ausgeschlossen.</P><P>(3) Auf eine erfolgte oder unterlassene Übertragung, Vorlage oder Übernahme kann ein Rechtsmittel nicht gestützt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 348a Abs. 1 Satz 1** (Übertragung der Sache durch Beschluss der Zivilkammer auf eines ihrer Mitglieder als Einzelrichter, wenn keine originäre Einzelrichterzuständigkeit nach § 348 Abs. 1 begründet ist). The three numbered conditions Nr. 1 to 3 of Satz 1 are modelled, including the exception attached to Nr. 3 (`es sei denn, dass inzwischen ein Vorbehalts-, Teil- oder Zwischenurteil ergangen ist`), which is folded into the single element `not_merits_heard_at_main_hearing`.

Out of scope: Abs. 2 (Vorlage durch den Einzelrichter, Übernahme durch die Kammer, Ausschluss einer erneuten Übertragung) and Abs. 3 (Ausschluss eines Rechtsmittels). The cross-reference to § 348 Abs. 1 appears only in the trigger element and its content is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `originary_single_judge_absent` (trigger) | BOOL | `Ist eine originäre Einzelrichterzuständigkeit nach § 348 Abs. 1 nicht begründet` | `originarySingleJudgeAbsent` |
| `no_special_difficulties` | BOOL | `die Sache keine besonderen Schwierigkeiten tatsächlicher oder rechtlicher Art aufweist` (Nr. 1) | `noSpecialDifficulties` |
| `no_fundamental_significance` | BOOL | `die Rechtssache keine grundsätzliche Bedeutung hat` (Nr. 2) | `noFundamentalSignificance` |
| `not_merits_heard_at_main_hearing` | BOOL | `nicht bereits im Haupttermin vor der Zivilkammer zur Hauptsache verhandelt worden ist, es sei denn, dass inzwischen ein Vorbehalts-, Teil- oder Zwischenurteil ergangen ist` (Nr. 3) | `notMeritsHeardAtMainHearing` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`überträgt die Zivilkammer die Sache durch Beschluss einem ihrer Mitglieder als Einzelrichter`) is not an input element. `Holds` means that the conditions of Satz 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `no_special_difficulties`, `no_fundamental_significance` and `not_merits_heard_at_main_hearing` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three conditions fails.
- **`Silent`:** the trigger fails. Originary single-judge jurisdiction is established, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS348a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with all conditions met, `Holds`, versus the same case in which the merits were already heard at the main hearing without an interim, partial or reservation judgment, `Negated`. Only `not_merits_heard_at_main_hearing` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and every Satz 1 condition.
- `silent_requires_trigger_failure`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (trigger flip from the `Holds` vector), `Silent` (all elements false), and one isolated flip per condition from the `Holds` vector (`no_special_difficulties`, `no_fundamental_significance` and `not_merits_heard_at_main_hearing`, each giving `Negated`).

## Scope and limits

The verdict only states whether the conditions of Satz 1 are met in the input facts. It does not model how the facts are established, how the chamber weighs difficulty or significance, the content of § 348 Abs. 1, or the procedural consequences of a transfer under Abs. 2 and 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
