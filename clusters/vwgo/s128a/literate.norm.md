# VwGO § 128a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 128a, 179536, 180413, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Neue Erklärungen und Beweismittel, die im ersten Rechtszug entgegen einer hierfür gesetzten Frist (§ 87b Abs. 1 und 2) nicht vorgebracht worden sind, sind nur zuzulassen, wenn nach der freien Überzeugung des Gerichts ihre Zulassung die Erledigung des Rechtsstreits nicht verzögern würde oder wenn der Beteiligte die Verspätung genügend entschuldigt. Der Entschuldigungsgrund ist auf Verlangen des Gerichts glaubhaft zu machen. Satz 1 gilt nicht, wenn der Beteiligte im ersten Rechtszug über die Folgen einer Fristversäumung nicht nach § 87b Abs. 3 Nr. 3 belehrt worden ist oder wenn es mit geringem Aufwand möglich ist, den Sachverhalt auch ohne Mitwirkung des Beteiligten zu ermitteln.</P><P>(2) Erklärungen und Beweismittel, die das Verwaltungsgericht zu Recht zurückgewiesen hat, bleiben auch im Berufungsverfahren ausgeschlossen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 128a Abs. 1 Satz 1 and Satz 3** (Zulassung neuer Erklärungen und Beweismittel, die im ersten Rechtszug verspätet vorgebracht wurden). Sentence 2 (`Der Entschuldigungsgrund ist auf Verlangen des Gerichts glaubhaft zu machen.`) is a procedural duty on proof and is not modelled. Abs. 2 (`Erklärungen und Beweismittel, die das Verwaltungsgericht zu Recht zurückgewiesen hat, bleiben auch im Berufungsverfahren ausgeschlossen.`) is out of scope.

Satz 1 names the admission conditions as alternatives (`nur zuzulassen, wenn ... oder wenn ...`). Satz 3 states that Satz 1 does not apply in two alternative cases (`gilt nicht, wenn ... oder wenn ...`). Each alternative is one element.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `late_new_submission` (trigger) | BOOL | `Neue Erklärungen und Beweismittel, die im ersten Rechtszug entgegen einer hierfür gesetzten Frist (§ 87b Abs. 1 und 2) nicht vorgebracht worden sind` | Trigger |
| `no_delay_by_admission` | BOOL | `nach der freien Überzeugung des Gerichts ihre Zulassung die Erledigung des Rechtsstreits nicht verzögern würde` | Satz 1, first alternative |
| `delay_excused` | BOOL | `wenn der Beteiligte die Verspätung genügend entschuldigt` | Satz 1, second alternative |
| `not_instructed_on_consequences` | BOOL | `wenn der Beteiligte im ersten Rechtszug über die Folgen einer Fristversäumung nicht nach § 87b Abs. 3 Nr. 3 belehrt worden ist` | Satz 3, first alternative |
| `little_effort_establishment` | BOOL | `wenn es mit geringem Aufwand möglich ist, den Sachverhalt auch ohne Mitwirkung des Beteiligten zu ermitteln` | Satz 3, second alternative |

No element is an integer: the slice states no amount, count or period in days for this rule. The consequence (`zuzulassen`, admission) is not an input element. `Holds` means that the admission is permitted.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of the four alternatives holds (`holds` = `all` of the trigger and `any` of the four alternatives).
- **`Negated`:** the trigger holds and none of the four alternatives holds. The late material is not admitted under Abs. 1.
- **`Silent`:** the trigger fails. No new material was withheld by a set deadline, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS128a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same late submission with no alternative met, `Negated`, versus the same late submission with only `delay_excused` met, `Holds`. Only `delay_excused` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one of the four alternatives.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds eleven cases: four `Holds` base cases (one per alternative), two `Silent` base cases, and one isolated flip per element from the `Holds` vector `late_new_submission = true, no_delay_by_admission = true`, all others false (trigger flip gives `Silent`; the `no_delay_by_admission` flip gives `Negated`; the other three flips give `Holds`).

## Scope and limits

The verdict only states whether the admission conditions of § 128a Abs. 1 are met in the input facts. It does not model the court's free evaluation of whether a delay would occur, the assessment whether an excuse is sufficient, the duty to make an excuse credible under Satz 2, the procedural deadlines under § 87b, or the Abs. 2 exclusion in the appeal procedure.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
