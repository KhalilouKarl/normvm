# AktG § 84 — Bestellung und Abberufung des Vorstands

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 84, 164784, 168736, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Vorstandsmitglieder bestellt der Aufsichtsrat auf höchstens fünf Jahre. Eine wiederholte Bestellung oder Verlängerung der Amtszeit, jeweils für höchstens fünf Jahre, ist zulässig. Sie bedarf eines erneuten Aufsichtsratsbeschlusses, der frühestens ein Jahr vor Ablauf der bisherigen Amtszeit gefaßt werden kann. Nur bei einer Bestellung auf weniger als fünf Jahre kann eine Verlängerung der Amtszeit ohne neuen Aufsichtsratsbeschluß vorgesehen werden, sofern dadurch die gesamte Amtszeit nicht mehr als fünf Jahre beträgt. Dies gilt sinngemäß für den Anstellungsvertrag; er kann jedoch vorsehen, daß er für den Fall einer Verlängerung der Amtszeit bis zu deren Ablauf weitergilt.</P><P>(2) Werden mehrere Personen zu Vorstandsmitgliedern bestellt, so kann der Aufsichtsrat ein Mitglied zum Vorsitzenden des Vorstands ernennen.</P><P>(3) Ein Mitglied eines Vorstands, der aus mehreren Personen besteht, hat das Recht, den Aufsichtsrat um den Widerruf seiner Bestellung zu ersuchen, wenn es wegen Mutterschutz, Elternzeit, der Pflege eines Familienangehörigen oder Krankheit seinen mit der Bestellung verbundenen Pflichten vorübergehend nicht nachkommen kann. Macht ein Vorstandsmitglied von diesem Recht Gebrauch, muss der Aufsichtsrat die Bestellung dieses Vorstandsmitglieds <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">im Fall des Mutterschutzes widerrufen und dabei die Wiederbestellung nach Ablauf des Zeitraums der in § 3 Absatz 1 und 2 des Mutterschutzgesetzes genannten Schutzfristen zusichern,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">in den Fällen der Elternzeit, der Pflege eines Familienangehörigen oder der Krankheit widerrufen und dabei die Wiederbestellung nach einem Zeitraum von bis zu drei Monaten entsprechend dem Verlangen des Vorstandsmitglieds zusichern; der Aufsichtsrat kann von dem Widerruf der Bestellung absehen, wenn ein wichtiger Grund vorliegt.</LA></DD></DL>In den in Satz 2 Nummer 2 genannten Fällen kann der Aufsichtsrat die Bestellung des Vorstandsmitglieds auf dessen Verlangen mit Zusicherung der Wiederbestellung nach einem Zeitraum von bis zu zwölf Monaten widerrufen. Das vorgesehene Ende der vorherigen Amtszeit bleibt auch als Ende der Amtszeit nach der Wiederbestellung bestehen. Im Übrigen bleiben die Regelungen des Absatzes 1 unberührt. Die Vorgabe des § 76 Absatz 2 Satz 2, dass der Vorstand aus mindestens zwei Personen zu bestehen hat, gilt während des Zeitraums nach den Sätzen 2 oder 3 auch dann als erfüllt, wenn diese Vorgabe ohne den Widerruf eingehalten wäre. Ein Unterschreiten der in der Satzung festgelegten Mindestzahl an Vorstandsmitgliedern ist während des Zeitraums nach den Sätzen 2 oder 3 unbeachtlich. § 76 Absatz 3a und § 393a Absatz 2 Nummer 1 finden auf Bestellungen während des Zeitraums nach den Sätzen 2 oder 3 keine Anwendung, wenn das Beteiligungsgebot ohne den Widerruf eingehalten wäre. § 88 ist während des Zeitraums nach den Sätzen 2 oder 3 entsprechend anzuwenden.</P><P>(4) Der Aufsichtsrat kann die Bestellung zum Vorstandsmitglied und die Ernennung zum Vorsitzenden des Vorstands widerrufen, wenn ein wichtiger Grund vorliegt. Ein solcher Grund ist namentlich grobe Pflichtverletzung, Unfähigkeit zur ordnungsmäßigen Geschäftsführung oder Vertrauensentzug durch die Hauptversammlung, es sei denn, daß das Vertrauen aus offenbar unsachlichen Gründen entzogen worden ist. Dies gilt auch für den vom ersten Aufsichtsrat bestellten Vorstand. Der Widerruf ist wirksam, bis seine Unwirksamkeit rechtskräftig festgestellt ist. Für die Ansprüche aus dem Anstellungsvertrag gelten die allgemeinen Vorschriften.</P><P>(5) Die Vorschriften des Montan-Mitbestimmungsgesetzes über die besonderen Mehrheitserfordernisse für einen Aufsichtsratsbeschluß über die Bestellung eines Arbeitsdirektors oder den Widerruf seiner Bestellung bleiben unberührt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 84 Abs. 4** (Widerruf der Bestellung zum Vorstandsmitglied durch den Aufsichtsrat). Sentence 1 carries the rule (`Der Aufsichtsrat kann die Bestellung zum Vorstandsmitglied ... widerrufen, wenn ein wichtiger Grund vorliegt.`). Sentence 2 carries the reasons that count as important (`Ein solcher Grund ist namentlich ...`) and the exception (`es sei denn, daß das Vertrauen aus offenbar unsachlichen Gründen entzogen worden ist`). Sentences 3 and 4 (effectiveness of the revocation, employment contract claims) are out of scope.

Out of scope: Abs. 1 (appointment term), Abs. 2 (chairman of the board), Abs. 3 (right to request revocation during parental leave, illness or similar), Abs. 5 (Montan-Mitbestimmungsgesetz). The examples in Satz 2 (`grobe Pflichtverletzung`, `Unfähigkeit zur ordnungsmäßigen Geschäftsführung`, `Vertrauensentzug durch die Hauptversammlung`) are not modelled as separate elements: the word `namentlich` marks them as examples of an important reason, so they are covered by the single element `wichtiger_grund_vorliegt`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `revocation_decision_at_issue` (trigger) | BOOL | `Der Aufsichtsrat kann die Bestellung zum Vorstandsmitglied ... widerrufen` (the decision on revocation is at issue) | `revocationDecisionAtIssue` |
| `wichtiger_grund_vorliegt` | BOOL | `wenn ein wichtiger Grund vorliegt` (Satz 1) | `wichtigerGrundVorliegt` |
| `vertrauensentzug_offenbar_unsachlich` | BOOL | `es sei denn, daß das Vertrauen aus offenbar unsachlichen Gründen entzogen worden ist` (Satz 2, exception) | `vertrauensentzugOffenbarUnsachlich` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`widerrufen`, `wirksam`) is not an input element. `Holds` means that the conditions of Abs. 4 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `wichtiger_grund_vorliegt` holds, and `vertrauensentzug_offenbar_unsachlich` does not hold (`holds` = `all` of the trigger and the important reason, and `not` of the exception).
- **`Negated`:** the trigger holds but no important reason exists, or the trust-withdrawal exception applies.
- **`Silent`:** the trigger fails. No revocation decision is at issue, so Abs. 4 is not engaged.

Modelling note: the exception is modelled as a single Boolean that removes `Holds` whenever it applies. The slice does not say whether the exception also defeats an important reason that rests on other grounds in Satz 2. That reading is not decided here and is left open.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS84`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same revocation with an important reason and no exception, `Holds`, versus the same revocation with the exception present, `Negated`. Only `vertrauensentzug_offenbar_unsachlich` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the important reason and the absence of the exception.
- `silent_requires_no_decision`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/aufsichtsrat.json` (Aufsichtsrat) and `seats/vorstandsmitglied.json` (Vorstandsmitglied). Each seat question for `wichtiger_grund_vorliegt` lists the examples named in Satz 2. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (no important reason), `Negated` (exception applies), `Negated` (multiple failures), `Silent` (no decision, all false), `Silent` (trigger absent with the exception), and one isolated flip of the trigger from the `Holds` vector (`Silent`). The isolated flips of the other two elements from the `Holds` vector are the no-reason and exception cases.

## Scope and limits

The verdict only states whether the conditions of Abs. 4 are met in the input facts. It does not model how the facts are established, whether an important reason is shown, the effect of the revocation, or the claims under the employment contract mentioned in Satz 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
