# ZPO § 321 — Ergänzung des Urteils

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 321, 466167, 467354, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Wenn ein nach dem ursprünglich festgestellten oder nachträglich berichtigten Tatbestand von einer Partei geltend gemachter Haupt- oder Nebenanspruch oder wenn der Kostenpunkt bei der Endentscheidung ganz oder teilweise übergangen ist, so ist auf Antrag das Urteil durch nachträgliche Entscheidung zu ergänzen.</P><P>(2) Die nachträgliche Entscheidung muss binnen einer zweiwöchigen Frist, die mit der Zustellung des Urteils beginnt, durch Einreichung eines Schriftsatzes beantragt werden.</P><P>(3) Auf einen Antrag, der die Ergänzung des Urteils um einen Hauptanspruch zum Gegenstand hat, ist ein Termin zur mündlichen Verhandlung anzuberaumen. Dem Gegner des Antragstellers ist mit der Ladung zu diesem Termin der den Antrag enthaltende Schriftsatz zuzustellen. Über einen Antrag, der die Ergänzung des Urteils um einen Nebenanspruch oder den Kostenpunkt zum Gegenstand hat, kann ohne mündliche Verhandlung entschieden werden, wenn die Bedeutung der Sache keine mündliche Verhandlung erfordert; § 128 Absatz 2 Satz 2 gilt entsprechend.</P><P>(4) Eine mündliche Verhandlung hat nur den nicht erledigten Teil des Rechtsstreits zum Gegenstand.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 321 Abs. 2** (Antrag auf nachträgliche Entscheidung). The rule of Abs. 2 requires that the application be filed within a two-week period that begins with service of the judgment (`binnen einer zweiwöchigen Frist, die mit der Zustellung des Urteils beginnt`) and by submitting a written pleading (`durch Einreichung eines Schriftsatzes`). The trigger is the filing of such an application. The consequence wording (`muss ... beantragt werden`) is not an input element.

Out of scope: Abs. 1 (omission of a claim or of the costs point, which is the content of the supplementary decision itself), Abs. 3 (oral hearing and service of the application for a main claim or a side claim), and Abs. 4 (scope of the oral hearing). The Abs. 3 cross-reference to § 128 Absatz 2 Satz 2 is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `application_filed` (trigger) | BOOL | `die nachträgliche Entscheidung ... beantragt` (Abs. 2) | `applicationFiled` |
| `within_two_week_deadline` | BOOL | `binnen einer zweiwöchigen Frist, die mit der Zustellung des Urteils beginnt` (Abs. 2) | `withinTwoWeekDeadline` |
| `filed_by_written_pleading` | BOOL | `durch Einreichung eines Schriftsatzes` (Abs. 2) | `filedByWrittenPleading` |

No element is an integer: the slice states the period in weeks (`zweiwöchig`), which is modelled as the Boolean `within_two_week_deadline` and not as a day count.

## Verdict rule

- **`Holds`:** `application_filed` holds, `within_two_week_deadline` holds and `filed_by_written_pleading` holds (`holds` = `all` of the three elements).
- **`Negated`:** `application_filed` holds, but the deadline or the written-pleading condition fails.
- **`Silent`:** `application_filed` does not hold. No application under Abs. 2 is filed, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS321`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application filed by written pleading, `Holds` inside the two-week period versus `Negated` outside it. Only `within_two_week_deadline` differs.
- `holds_requires_all_elements`: `Holds` forces every condition of Abs. 2.
- `silent_requires_no_application`: `Silent` is reached only when no application is filed.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/gegner_des_antragstellers.json` (Gegner des Antragstellers, as named in Abs. 3). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (late filing, filing not in writing, both failing), `Silent` (no application, two variants), and isolated flips from the `Holds` vector for each element (trigger flip gives `Silent`, the deadline and written-pleading flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model when the period starts or how the service of the judgment is established, the content of the supplementary decision, or the procedural consequences of Abs. 3 and Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
