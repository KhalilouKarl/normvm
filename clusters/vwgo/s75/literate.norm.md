# VwGO § 75 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 75, 107546, 108476, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>Ist über einen Widerspruch oder über einen Antrag auf Vornahme eines Verwaltungsakts ohne zureichenden Grund in angemessener Frist sachlich nicht entschieden worden, so ist die Klage abweichend von § 68 zulässig. Die Klage kann nicht vor Ablauf von drei Monaten seit der Einlegung des Widerspruchs oder seit dem Antrag auf Vornahme des Verwaltungsakts erhoben werden, außer wenn wegen besonderer Umstände des Falles eine kürzere Frist geboten ist. Liegt ein zureichender Grund dafür vor, daß über den Widerspruch noch nicht entschieden oder der beantragte Verwaltungsakt noch nicht erlassen ist, so setzt das Gericht das Verfahren bis zum Ablauf einer von ihm bestimmten Frist, die verlängert werden kann, aus. Wird dem Widerspruch innerhalb der vom Gericht gesetzten Frist stattgegeben oder der Verwaltungsakt innerhalb dieser Frist erlassen, so ist die Hauptsache für erledigt zu erklären.</P></Content>
```

## Tatbestand → elements

Modelled rule: **§ 75 Satz 1 and Satz 2** (Zulässigkeit der Untätigkeitsklage: Klage abweichend von § 68 zulässig, wenn über einen Widerspruch oder einen Antrag auf Vornahme eines Verwaltungsakts ohne zureichenden Grund in angemessener Frist sachlich nicht entschieden wurde, und die Klage erst nach Ablauf von drei Monaten erhoben wird, außer wenn eine kürzere Frist geboten ist). Satz 3 (Aussetzung des Verfahrens) and Satz 4 (Erledigung der Hauptsache) are out of scope and are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `widerspruch_or_antrag_filed` (trigger) | BOOL | `über einen Widerspruch oder über einen Antrag auf Vornahme eines Verwaltungsakts` | `widerspruchOrAntragFiled` |
| `unentschieden_ohne_zureichenden_grund` | BOOL | `ohne zureichenden Grund in angemessener Frist sachlich nicht entschieden worden` | `unentschiedenOhneZureichendenGrund` |
| `three_months_elapsed` | BOOL | `Die Klage kann nicht vor Ablauf von drei Monaten seit der Einlegung des Widerspruchs oder seit dem Antrag auf Vornahme des Verwaltungsakts erhoben werden` (the period has run) | `threeMonthsElapsed` |
| `kuerzere_frist_geboten` | BOOL | `außer wenn wegen besonderer Umstände des Falles eine kürzere Frist geboten ist` | `kuerzereFristGeboten` |

No element is an integer: the three-month period is a period in months and is therefore modelled as a BOOL element. The consequence (`so ist die Klage ... zulässig`) is not an input element. `Holds` means that the consequence applies.

Both alternatives of `Satz 2` are modelled as separate BOOL elements inside one `any` group: the three-month period has run, or a shorter period is geboten.

## Verdict rule

- **`Holds`:** the trigger holds, `unentschieden_ohne_zureichenden_grund` holds, and at least one of `three_months_elapsed` or `kuerzere_frist_geboten` holds (`holds` = `all` of the trigger, the failure to decide, and `any` of the two alternatives).
- **`Negated`:** the trigger holds but the failure to decide does not hold, or neither alternative of Satz 2 holds. Example: `Negated` with the three-month period not yet elapsed and no shorter period (`factsNoDelay` and `factsMultiFail` in core.lean).
- **`Silent`:** the trigger fails. No Widerspruch or Antrag is pending, so § 75 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS75`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same Widerspruch, not decided, with the three-month period elapsed (`Holds`), versus the same Widerspruch with the three-month period not yet elapsed and no shorter period (`Negated`). Only `three_months_elapsed` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the failure to decide, and at least one alternative of Satz 2.
- `silent_requires_no_filing`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/klaeger.json` (Kläger) and `seats/behoerde.json` (Behörde als Beklagte). Each seat question covers every statutory alternative: the Widerspruch and the Antrag auf Vornahme, both periods of Satz 2 (three months and the shorter period).

`tests/mirror_cases.json` holds seven cases:
- `Holds` via the three-month alternative, `Holds` via the shorter-period alternative, and `Holds` with both alternatives.
- `Silent` with no filing, and `Silent` as the isolated trigger flip from a `Holds` vector.
- `Negated` as the isolated flip of `unentschieden_ohne_zureichenden_grund` from a `Holds` vector, and `Negated` with neither alternative of Satz 2 (the isolated flip of `three_months_elapsed` from the three-month `Holds` vector, which is also the isolated flip of `kuerzere_frist_geboten` from the shorter-period `Holds` vector).

## Scope and limits

The verdict only states whether the conditions of § 75 Satz 1 and Satz 2 are met in the input facts. It does not model how the periods are computed, whether a reasonable time has passed, the court's stay under Satz 3, or the termination of the main proceedings under Satz 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
