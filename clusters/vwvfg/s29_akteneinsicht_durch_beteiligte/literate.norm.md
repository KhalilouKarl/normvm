# VwVfG § 29 — Akteneinsicht durch Beteiligte

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 29, 90284, 91566, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Die Behörde hat den Beteiligten Einsicht in die das Verfahren betreffenden Akten zu gestatten, soweit deren Kenntnis zur Geltendmachung oder Verteidigung ihrer rechtlichen Interessen erforderlich ist. Satz 1 gilt bis zum Abschluss des Verwaltungsverfahrens nicht für Entwürfe zu Entscheidungen sowie die Arbeiten zu ihrer unmittelbaren Vorbereitung. Soweit nach den §§ 17 und 18 eine Vertretung stattfindet, haben nur die Vertreter Anspruch auf Akteneinsicht.</P><P>(2) Die Behörde ist zur Gestattung der Akteneinsicht nicht verpflichtet, soweit durch sie die ordnungsgemäße Erfüllung der Aufgaben der Behörde beeinträchtigt, das Bekanntwerden des Inhalts der Akten dem Wohl des Bundes oder eines Landes Nachteile bereiten würde oder soweit die Vorgänge nach einem Gesetz oder ihrem Wesen nach, namentlich wegen der berechtigten Interessen der Beteiligten oder dritter Personen, geheim gehalten werden müssen.</P><P>(3) Die Akteneinsicht erfolgt bei der Behörde, die die Akten führt. Im Einzelfall kann die Einsicht auch bei einer anderen Behörde oder bei einer diplomatischen oder berufskonsularischen Vertretung der Bundesrepublik Deutschland im Ausland erfolgen; weitere Ausnahmen kann die Behörde, die die Akten führt, gestatten.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 29 Abs. 1 Satz 1 and Satz 2** (Einsichtsrecht der Beteiligten in die das Verfahren betreffenden Akten, und die Ausnahme für Entwürfe und deren unmittelbare Vorbereitung bis zum Abschluss des Verwaltungsverfahrens). The subsection is the one with the clearest conditions and the consequence `gestatten` (granting inspection), which is not an input element.

Out of scope: Abs. 1 Satz 3 (Vertretung, cross-reference to §§ 17 and 18 only; the content of §§ 17 and 18 is not modelled), Abs. 2 (grounds on which the authority is not obliged to grant inspection), and Abs. 3 (place of inspection and exceptions to it).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `file_concerns_proceeding` (trigger) | BOOL | `die das Verfahren betreffenden Akten` | `fileConcernsProceeding` |
| `is_beteiligter` | BOOL | `den Beteiligten Einsicht` | `isBeteiligter` |
| `knowledge_needed` | BOOL | `soweit deren Kenntnis zur Geltendmachung oder Verteidigung ihrer rechtlichen Interessen erforderlich ist` | `knowledgeNeeded` |
| `draft_exception` | BOOL | `Satz 1 gilt bis zum Abschluss des Verwaltungsverfahrens nicht für Entwürfe zu Entscheidungen sowie die Arbeiten zu ihrer unmittelbaren Vorbereitung` (Satz 2, exception) | `draftException` |

No element is an integer: the slice states no amount, period or count that enters this subsection as a threshold. The period `bis zum Abschluss des Verwaltungsverfahrens` is carried as part of the Boolean `draft_exception` and is not modelled as a day count. The consequence (`hat ... zu gestatten`) is not an input element. `Holds` means that the conditions of Abs. 1 are met and the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds, `is_beteiligter` and `knowledge_needed` hold, and `draft_exception` does not hold (`holds` = `all` of the three positive elements and `not` of the exception).
- **`Negated`:** the trigger holds but at least one condition fails, or the draft exception applies.
- **`Silent`:** the trigger fails. The files do not concern the proceeding, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS29`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same request with all conditions met, `Holds`, versus the same request with the draft exception present, `Negated`. Only `draft_exception` differs.
- `holds_requires_all_elements`: `Holds` forces every condition and the absence of the draft exception.
- `silent_requires_no_file`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/beteiligter.json` (Beteiligter, requesting inspection) and `seats/behoerde.json` (Behörde, keeping the files). `tests/mirror_cases.json` holds seven cases: `Holds`; `Silent` with no file concerning the proceeding; and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the three others give `Negated`), plus one multiple-failure `Negated` case. The draft-exception flip is the same vector as the boundary witness.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, whether a file belongs to the proceeding in a given case, the grounds for refusal in Abs. 2, the content of §§ 17 and 18, or the place and procedure of inspection under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
