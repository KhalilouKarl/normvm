# FamFG § 18 — Antrag auf Wiedereinsetzung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 18, 141654, 142495, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Der Antrag auf Wiedereinsetzung ist binnen zwei Wochen nach Wegfall des Hindernisses zu stellen. Ist der Beteiligte verhindert, die Frist zur Begründung der Rechtsbeschwerde einzuhalten, beträgt die Frist einen Monat.</P><P>(2) Die Form des Antrags auf Wiedereinsetzung richtet sich nach den Vorschriften, die für die versäumte Verfahrenshandlung gelten.</P><P>(3) Die Tatsachen zur Begründung des Antrags sind bei der Antragstellung oder im Verfahren über den Antrag glaubhaft zu machen. Innerhalb der Antragsfrist ist die versäumte Rechtshandlung nachzuholen. Ist dies geschehen, kann die Wiedereinsetzung auch ohne Antrag gewährt werden.</P><P>(4) Nach Ablauf eines Jahres, von dem Ende der versäumten Frist an gerechnet, kann Wiedereinsetzung nicht mehr beantragt oder ohne Antrag bewilligt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 18 Abs. 1** (Frist für den Antrag auf Wiedereinsetzung). Sentence 1 carries the time limit (`binnen zwei Wochen nach Wegfall des Hindernisses`). Sentence 2 carries the alternative period of one month for the case that the party is prevented from keeping the time limit for the grounds of the Rechtsbeschwerde (`Ist der Beteiligte verhindert, die Frist zur Begründung der Rechtsbeschwerde einzuhalten, beträgt die Frist einen Monat.`).

Out of scope: Abs. 2 (form of the application, a cross-reference to the rules for the omitted procedural act), Abs. 3 (substantiation of the facts, performance of the omitted act within the application period, restoration without application), Abs. 4 (one-year limit). Only the periods of Abs. 1 are modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `obstacle_ceased` (trigger) | BOOL | `nach Wegfall des Hindernisses` | `obstacleCeased` |
| `rb_begruendung_obstacle` | BOOL | `Ist der Beteiligte verhindert, die Frist zur Begründung der Rechtsbeschwerde einzuhalten` (Satz 2) | `rbBegruendungObstacle` |
| `filed_within_two_weeks` | BOOL | `ist binnen zwei Wochen nach Wegfall des Hindernisses zu stellen` (Satz 1) | `filedWithinTwoWeeks` |
| `filed_within_one_month` | BOOL | `beträgt die Frist einen Monat` (Satz 2) | `filedWithinOneMonth` |

No element is an integer. The slice states the periods in weeks and in one month, not in days, so both periods are modelled as BOOL elements (`innerhalb der Frist`), as the periods are not expressed as integer counts in the statute. The consequence of the rule is not an input element: `Holds` means that the application meets the period of the applicable sentence.

## Verdict rule

- **`Silent`:** the trigger fails (`obstacle_ceased` is false). The obstacle has not ceased, so the time limit of Abs. 1 is not engaged.
- **`Holds`:** the trigger holds and the period of the applicable sentence is met. Without the Rechtsbeschwerde condition, the application is filed within two weeks (`filed_within_two_weeks`). With the Rechtsbeschwerde condition, the application is filed within one month (`filed_within_one_month`). Encoded as `all[obstacle_ceased, any[all[not rb_begruendung_obstacle, filed_within_two_weeks], all[rb_begruendung_obstacle, filed_within_one_month]]]`.
- **`Negated`:** the trigger holds but the applicable period is not met.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS18`):
- `silent_witness`, `negated_witness`, `holds_witness` (two-week path), `holds_rb_witness` (one-month path under Satz 2), decided by kernel evaluation.
- `boundary_witness`: the two-week path with the filing within two weeks, `Holds`, versus the same case without that filing, `Negated`. Only `filed_within_two_weeks` differs.
- `boundary_rb_witness`: the one-month path with the filing within one month, `Holds`, versus the same case without it, `Negated`. Only `filed_within_one_month` differs.
- `holds_requires_trigger_and_period`: `Holds` forces the trigger and the period of the applicable sentence.
- `silent_requires_no_trigger`: `Silent` is reached only when the obstacle has not ceased.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller.json` (Antragsteller der Wiedereinsetzung) and `seats/gegenseite.json` (Gegenseite des Antragstellers). Each seat asks about the trigger, the Rechtsbeschwerde condition of Satz 2, the two-week period of Satz 1 and the one-month period of Satz 2, so that every statutory alternative is covered.

`tests/mirror_cases.json` holds seven cases: `Holds` on the two-week path (`FAM18-C1`), `Holds` on the one-month path (`FAM18-C2`), `Holds` with both periods met (`FAM18-C3`), `Silent` with no obstacle (`FAM18-C4`), `Negated` with the two-week period missed (`FAM18-C5`), `Negated` with the one-month period missed (`FAM18-C6`) and a trigger flip to `Silent` (`FAM18-C7`). Each isolated boundary flip from a `Holds` vector is covered by one case: the two-week flip from `FAM18-C1` and the Rechtsbeschwerde flip from `FAM18-C2` both give the input of `FAM18-C5`, so that input is shared and is not duplicated under another id. The one-month flip from `FAM18-C2` gives `FAM18-C6`, and the trigger flip from `FAM18-C1` gives `FAM18-C7`.

## Scope and limits

The verdict only states whether the period of Abs. 1 is kept in the input facts. The filing is taken as a fact and the moment at which the obstacle ceased is taken as a fact. The model does not decide when an obstacle ceased, whether a party was prevented from keeping a time limit, or how the restoration is decided. The procedural consequences of a decision under Abs. 1 are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
