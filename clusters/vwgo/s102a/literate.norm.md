# VwGO § 102a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 102a, 150523, 152280, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Die mündliche Verhandlung kann in geeigneten Fällen und soweit ausreichende Kapazitäten zur Verfügung stehen als Videoverhandlung stattfinden. Eine mündliche Verhandlung findet als Videoverhandlung statt, wenn an ihr mindestens ein Verfahrensbeteiligter per Bild- und Tonübertragung teilnimmt. Verfahrensbeteiligte nach dieser Vorschrift sind die Beteiligten, ihre Bevollmächtigten und Beistände.</P><P>(2) Das Gericht kann unter den Voraussetzungen des Absatzes 1 Satz 1 auf Antrag eines Verfahrensbeteiligten oder von Amts wegen die Teilnahme per Bild- und Tonübertragung für einen Verfahrensbeteiligten, mehrere oder alle Verfahrensbeteiligte gestatten. Die Ablehnung eines Antrags auf Teilnahme per Bild- und Tonübertragung ist kurz zu begründen.</P><P>(3) Das Gericht kann auf Antrag oder von Amts wegen die Vernehmung eines Zeugen, Sachverständigen oder Beteiligten per Bild- und Tonübertragung gestatten. Das Antragsrecht steht den Verfahrensbeteiligten, Zeugen und Sachverständigen zu. Absatz 1 gilt entsprechend.</P><P>(4) Den Verfahrensbeteiligten und Dritten ist es untersagt, die Übertragung aufzuzeichnen. Hierauf sind sie zu Beginn der Verhandlung hinzuweisen. Das Gericht kann die Videoverhandlung oder die Bild- und Tonübertragung nach Absatz 3 für die Zwecke des § 160a der Zivilprozessordnung ganz oder teilweise aufzeichnen. Über Beginn und Ende der Aufzeichnung hat das Gericht die Verfahrensbeteiligten und im Falle von Absatz 3 auch die Zeugen und Sachverständigen zu informieren.</P><P>(5) Entscheidungen nach dieser Vorschrift sind unanfechtbar.</P><P>(6) Die Absätze 1 bis 5 gelten entsprechend für Erörterungstermine (§ 87 Absatz 1 Satz 2 Nummer 1 und § 87c Absatz 2 Satz 1).</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 102a Abs. 2 Satz 1** (Gestattung der Teilnahme per Bild- und Tonübertragung durch das Gericht). The sentence `Das Gericht kann unter den Voraussetzungen des Absatzes 1 Satz 1 auf Antrag eines Verfahrensbeteiligten oder von Amts wegen die Teilnahme per Bild- und Tonübertragung … gestatten.` carries the conditions. The conditions of Abs. 1 Satz 1 are incorporated by reference (`unter den Voraussetzungen des Absatzes 1 Satz 1`) and are modelled here as two elements. The consequence (`gestatten`) is not an input element.

Out of scope: Abs. 1 Satz 2 and 3 (Videoverhandlung and the definition of Verfahrensbeteiligte), Abs. 2 Satz 2 (Begründung einer Ablehnung), Abs. 3 (Vernehmung per Bild- und Tonübertragung), Abs. 4 (Aufzeichnungsverbot), Abs. 5 (Unanfechtbarkeit) and Abs. 6 (Erörterungstermine).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `video_participation_considered` (trigger) | BOOL | `die Teilnahme per Bild- und Tonübertragung` (Abs. 2 Satz 1) | `videoParticipationConsidered` |
| `suitable_case` | BOOL | `in geeigneten Fällen` (Abs. 1 Satz 1, via Abs. 2 Satz 1) | `suitableCase` |
| `capacity_available` | BOOL | `soweit ausreichende Kapazitäten zur Verfügung stehen` (Abs. 1 Satz 1, via Abs. 2 Satz 1) | `capacityAvailable` |
| `initiated_by_application_or_ex_officio` | BOOL | `auf Antrag eines Verfahrensbeteiligten oder von Amts wegen` (Abs. 2 Satz 1) | `initiatedByApplicationOrExOfficio` |

Notes on the mapping:
- The trigger is a modelling choice. The norm governs the court's power to grant participation by picture and sound transmission, so `video_participation_considered` marks that this participation is the subject of the decision. Without it the norm is not engaged (Silent).
- `initiated_by_application_or_ex_officio` is one BOOL element for the two statutory alternatives (`auf Antrag eines Verfahrensbeteiligten` or `von Amts wegen`). Both alternatives are covered by the seat questions.
- No element is an integer. The slice states no amount, period or count for this subsection. `ausreichende Kapazitäten` has no numeric threshold in the text.

## Verdict rule

- **`Holds`:** the trigger holds, `suitable_case`, `capacity_available` and `initiated_by_application_or_ex_officio` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three conditions fails.
- **`Silent`:** the trigger fails. No participation by picture and sound transmission is under decision, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS102a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same request with all conditions met, `Holds`, versus the same request with `capacity_available` absent, `Negated`. Only `capacity_available` differs.
- `holds_requires_all_elements`: `Holds` forces every element to hold.
- `silent_requires_no_consideration`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller.json` (the party requesting participation by picture and sound transmission) and `seats/gegenseite.json` (the opposing party). `tests/mirror_cases.json` holds seven cases: `Holds` (all conditions met), `Negated` with several failures, `Silent` with all facts false, `Silent` with only the trigger absent (isolated flip of the trigger from `Holds`), and one isolated flip per remaining element from the `Holds` vector (`suitable_case`, `capacity_available`, `initiated_by_application_or_ex_officio`, each `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 (with Abs. 1 Satz 1) are met in the input facts. It does not model how the facts are established, how suitability or capacity is assessed, the reasons given for a refusal under Abs. 2 Satz 2, or the procedural consequences of a decision under this section.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
