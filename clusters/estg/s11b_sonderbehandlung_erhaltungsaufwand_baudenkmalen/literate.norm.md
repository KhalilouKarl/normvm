# EStG § 11b — Sonderbehandlung von Erhaltungsaufwand bei Baudenkmalen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 11b, 458513, 459949, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P> <SUP class="Rec">1</SUP>Der Steuerpflichtige kann durch Zuschüsse aus öffentlichen Kassen nicht gedeckten Erhaltungsaufwand für ein im Inland belegenes Gebäude oder Gebäudeteil, das nach den jeweiligen landesrechtlichen Vorschriften ein Baudenkmal ist, auf zwei bis fünf Jahre gleichmäßig verteilen, soweit die Aufwendungen nach Art und Umfang zur Erhaltung des Gebäudes oder Gebäudeteils als Baudenkmal oder zu seiner sinnvollen Nutzung erforderlich und die Maßnahmen in Abstimmung mit der in § 7i Absatz 2 bezeichneten Stelle vorgenommen worden sind. <SUP class="Rec">2</SUP>Durch Zuschüsse aus öffentlichen Kassen nicht gedeckten Erhaltungsaufwand für ein im Inland belegenes Gebäude oder Gebäudeteil, das für sich allein nicht die Voraussetzungen für ein Baudenkmal erfüllt, aber Teil einer Gebäudegruppe oder Gesamtanlage ist, die nach den jeweiligen landesrechtlichen Vorschriften als Einheit geschützt ist, kann der Steuerpflichtige auf zwei bis fünf Jahre gleichmäßig verteilen, soweit die Aufwendungen nach Art und Umfang zur Erhaltung des schützenswerten äußeren Erscheinungsbildes der Gebäudegruppe oder Gesamtanlage erforderlich und die Maßnahmen in Abstimmung mit der in § 7i Absatz 2 bezeichneten Stelle vorgenommen worden sind. <SUP class="Rec">3</SUP>§ 7h Absatz 3 und § 7i Absatz 1 Satz 2 und Absatz 2 sowie § 11a Absatz 2 und 3 sind entsprechend anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 11b Abs. 1 Satz 1** (Verteilung des nicht durch Zuschüsse aus öffentlichen Kassen gedeckten Erhaltungsaufwands für ein Baudenkmal). Satz 1 carries the conditions (`im Inland belegenes Gebäude oder Gebäudeteil, das nach den jeweiligen landesrechtlichen Vorschriften ein Baudenkmal ist`, `soweit die Aufwendungen nach Art und Umfang zur Erhaltung … erforderlich`, `die Maßnahmen in Abstimmung mit der in § 7i Absatz 2 bezeichneten Stelle vorgenommen worden sind`) and the consequence (`auf zwei bis fünf Jahre gleichmäßig verteilen`). The consequence is not an input element; `Holds` means that the conditions of Satz 1 are met.

Out of scope: Abs. 1 Satz 2 (Gebäudegruppe oder Gesamtanlage, a separate protected-object alternative with its own necessity wording). A building that is part of such an ensemble but is not itself a Baudenkmal fails the trigger here and yields `Silent`; this is a limit of the model, not a statement about Satz 2. Abs. 1 Satz 3 (cross-reference to § 7h Absatz 3, § 7i Absatz 1 Satz 2 and Absatz 2, and § 11a Absatz 2 and 3) is not modelled. The period `zwei bis fünf Jahre` is the period of the consequence, not a condition, so the model has no integer element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `baudenkmal_im_inland` (trigger) | BOOL | `im Inland belegenes Gebäude oder Gebäudeteil, das nach den jeweiligen landesrechtlichen Vorschriften ein Baudenkmal ist` | `baudenkmalImInland` |
| `uncovered_by_public_subsidies` | BOOL | `durch Zuschüsse aus öffentlichen Kassen nicht gedeckten Erhaltungsaufwand` | `uncoveredByPublicSubsidies` |
| `necessary_for_preservation` | BOOL | `die Aufwendungen nach Art und Umfang zur Erhaltung des Gebäudes oder Gebäudeteils als Baudenkmal oder zu seiner sinnvollen Nutzung erforderlich` | `necessaryForPreservation` |
| `coordinated_with_authority` | BOOL | `die Maßnahmen in Abstimmung mit der in § 7i Absatz 2 bezeichneten Stelle vorgenommen worden sind` | `coordinatedWithAuthority` |

No element is an integer. The slice states no amount threshold as a condition; the only number, `zwei bis fünf Jahre`, sets the period of the consequence. The consequence (`verteilen`) is not an input element.

## Verdict rule

- **`Holds`:** the trigger holds and all three conditions hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one condition fails.
- **`Silent`:** the trigger fails. The building is not a Baudenkmal in the sense of Satz 1, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS11b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same Baudenkmal with all conditions met, `Holds`, versus the same Baudenkmal with the expenditure covered by public subsidies, `Negated`. Only `uncovered_by_public_subsidies` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/steuerpflichtige.json` (Steuerpflichtiger) and `seats/finanzamt.json` (Finanzamt). Each seat question covers both alternatives of `necessary_for_preservation` (`als Baudenkmal` and `zu seiner sinnvollen Nutzung`).

`tests/mirror_cases.json` holds seven cases with distinct input vectors: `Holds` (all true), `Negated` (multiple failures), `Silent` (all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other three give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, the amount of the expenditure, the distribution of the amounts over the years, or the cross-referenced provisions of §§ 7h, 7i and 11a.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
