# IfSG § 5a — Ausübung heilkundlicher Tätigkeiten bei Vorliegen einer epidemischen Lage von nationaler Tragweite, Verordnungsermächtigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 5a, 53044, 55274, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>(1) Im Rahmen einer epidemischen Lage von nationaler Tragweite wird die Ausübung heilkundlicher Tätigkeiten folgenden Personen gestattet: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Altenpflegerinnen und Altenpflegern,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Gesundheits- und Kinderkrankenpflegerinnen und Gesundheits- und Kinderkrankenpflegern,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Gesundheits- und Krankenpflegerinnen und Gesundheits- und Krankenpflegern,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Notfallsanitäterinnen und Notfallsanitätern und</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Pflegefachfrauen und Pflegefachmännern.</LA></DD></DL>Die Ausübung heilkundlicher Tätigkeiten ist während der epidemischen Lage von nationaler Tragweite gestattet, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Person auf der Grundlage der in der jeweiligen Ausbildung erworbenen Kompetenzen und ihrer persönlichen Fähigkeiten in der Lage ist, die jeweils erforderliche Maßnahme eigenverantwortlich durchzuführen und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Gesundheitszustand der Patientin oder des Patienten nach seiner Art und Schwere eine ärztliche Behandlung im Ausnahmefall einer epidemischen Lage von nationaler Tragweite nicht zwingend erfordert, die jeweils erforderliche Maßnahme aber eine ärztliche Beteiligung voraussetzen würde, weil sie der Heilkunde zuzurechnen ist.</LA></DD></DL>Die durchgeführte Maßnahme ist in angemessener Weise zu dokumentieren. Sie soll unverzüglich der verantwortlichen Ärztin oder dem verantwortlichen Arzt oder einer sonstigen die Patientin oder den Patienten behandelnden Ärztin oder einem behandelnden Arzt mitgeteilt werden.</P><P>(2) Das Bundesministerium für Gesundheit wird ermächtigt, durch Rechtsverordnung ohne Zustimmung des Bundesrates weiteren Personen mit Erlaubnis zum Führen der Berufsbezeichnung eines reglementierten Gesundheitsfachberufs während einer epidemischen Lage von nationaler Tragweite die Ausübung heilkundlicher Tätigkeiten nach Absatz 1 Satz 2 zu gestatten.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 5a Abs. 1 Satz 1 and Satz 2** (Gestattung der Ausübung heilkundlicher Tätigkeiten durch die in Satz 1 genannten Personen während einer epidemischen Lage von nationaler Tragweite, unter den Bedingungen der Nummern 1 und 2 des Satzes 2). The other subsections are out of scope: Abs. 1 Satz 3 (Dokumentation und Mitteilung an Ärztinnen und Ärzte) states duties, not conditions of the permission, and Abs. 2 (Verordnungsermächtigung des Bundesministeriums für Gesundheit) is a delegation rule.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `epidemic_situation_national` (trigger) | BOOL | `Im Rahmen einer epidemischen Lage von nationaler Tragweite` (Satz 1) | `epidemicSituationNational` |
| `listed_profession` | BOOL | the five alternatives of Satz 1 Nr. 1 to 5: `Altenpflegerinnen und Altenpflegern`, `Gesundheits- und Kinderkrankenpflegerinnen und Gesundheits- und Kinderkrankenpflegern`, `Gesundheits- und Krankenpflegerinnen und Gesundheits- und Krankenpflegern`, `Notfallsanitäterinnen und Notfallsanitätern`, `Pflegefachfrauen und Pflegefachmännern` | `listedProfession` |
| `competence_self_responsible` | BOOL | `die Person auf der Grundlage der in der jeweiligen Ausbildung erworbenen Kompetenzen und ihrer persönlichen Fähigkeiten in der Lage ist, die jeweils erforderliche Maßnahme eigenverantwortlich durchzuführen` (Satz 2 Nr. 1) | `competenceSelfResponsible` |
| `physician_treatment_not_compelled` | BOOL | `der Gesundheitszustand … eine ärztliche Behandlung im Ausnahmefall … nicht zwingend erfordert, die jeweils erforderliche Maßnahme aber eine ärztliche Beteiligung voraussetzen würde, weil sie der Heilkunde zuzurechnen ist` (Satz 2 Nr. 2) | `physicianTreatmentNotCompelled` |

Satz 2 Nr. 2 is one element because its two clauses (no compelling need for physician treatment; physician involvement would otherwise be required because the measure belongs to Heilkunde) describe one condition. The five alternatives of Satz 1 are one element, `listed_profession`, because the text lists them as one closed group. No element is an integer: the slice states no amount, period or count. The permission itself (`gestattet`) is the consequence and is not an input. `Holds` means that the permission applies.

## Verdict rule

- **`Holds`:** the trigger holds, the person is in one of the listed groups, Satz 2 Nr. 1 and Nr. 2 both hold (`holds` = `all` of the three conditions).
- **`Negated`:** the trigger holds, but at least one of the three conditions fails.
- **`Silent`:** the trigger fails. No epidemic situation of national scope exists, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.IfsgS5a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same activity with all conditions met, `Holds`, versus the same activity without Satz 2 Nr. 1 self-responsibility, `Negated`. Only `competence_self_responsible` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and every condition.
- `silent_requires_no_epidemic`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/heilberufsperson.json` (Angehörige eines Gesundheitsfachberufs) and `seats/gesundheitsbehoerde.json` (Gesundheitsbehörde). The seat question for `listed_profession` names all five alternatives. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no epidemic situation, all false), `Silent` (trigger flipped from the `Holds` vector), and one isolated flip for each of the other three elements from the `Holds` vector (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 and Satz 2 are met in the input facts. It does not model how the facts are established, the documentation duty or the notification duty of Satz 3, the regulation under Abs. 2, or the individual assessment of a treatment.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

