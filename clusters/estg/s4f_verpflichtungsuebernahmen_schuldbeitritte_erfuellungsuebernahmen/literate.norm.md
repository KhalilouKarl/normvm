# EStG § 4f — Verpflichtungsübernahmen, Schuldbeitritte und Erfüllungsübernahmen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 4f, 194383, 196876, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Werden Verpflichtungen übertragen, die beim ursprünglich Verpflichteten Ansatzverboten, -beschränkungen oder Bewertungsvorbehalten unterlegen haben, ist der sich aus diesem Vorgang ergebende Aufwand im Wirtschaftsjahr der Schuldübernahme und den nachfolgenden 14 Jahren gleichmäßig verteilt als Betriebsausgabe abziehbar. <SUP class="Rec">2</SUP>Ist auf Grund der Übertragung einer Verpflichtung ein Passivposten gewinnerhöhend aufzulösen, ist Satz 1 mit der Maßgabe anzuwenden, dass der sich ergebende Aufwand im Wirtschaftsjahr der Schuldübernahme in Höhe des aufgelösten Passivpostens als Betriebsausgabe abzuziehen ist; der den aufgelösten Passivposten übersteigende Betrag ist in dem Wirtschaftsjahr der Schuldübernahme und den nachfolgenden 14 Wirtschaftsjahren gleichmäßig verteilt als Betriebsausgabe abzuziehen. <SUP class="Rec">3</SUP>Eine Verteilung des sich ergebenden Aufwands unterbleibt, wenn die Schuldübernahme im Rahmen einer Veräußerung oder Aufgabe des ganzen Betriebes oder des gesamten Mitunternehmeranteils im Sinne der §§ 14, 16 Absatz 1, 3 und 3a sowie des § 18 Absatz 3 erfolgt; dies gilt auch, wenn ein Arbeitnehmer unter Mitnahme seiner erworbenen Pensionsansprüche zu einem neuen Arbeitgeber wechselt oder wenn der Betrieb am Schluss des vorangehenden Wirtschaftsjahres die Gewinngrenze des § 7g Absatz 1 Satz 2 Nummer 1 nicht überschreitet. <SUP class="Rec">4</SUP>Erfolgt die Schuldübernahme in dem Fall einer Teilbetriebsveräußerung oder -aufgabe im Sinne der §§ 14, 16 Absatz 1, 3 und 3a sowie des § 18 Absatz 3, ist ein Veräußerungs- oder Aufgabeverlust um den Aufwand im Sinne des Satzes 1 zu vermindern, soweit dieser den Verlust begründet oder erhöht hat. <SUP class="Rec">5</SUP>Entsprechendes gilt für den einen aufgelösten Passivposten übersteigenden Betrag im Sinne des Satzes 2. <SUP class="Rec">6</SUP>Für den hinzugerechneten Aufwand gelten Satz 2 zweiter Halbsatz und Satz 3 entsprechend. <SUP class="Rec">7</SUP>Der jeweilige Rechtsnachfolger des ursprünglichen Verpflichteten ist an die Aufwandsverteilung nach den Sätzen 1 bis 6 gebunden.</P><P>(2) Wurde für Verpflichtungen im Sinne des Absatzes 1 ein Schuldbeitritt oder eine Erfüllungsübernahme mit ganzer oder teilweiser Schuldfreistellung vereinbart, gilt für die vom Freistellungsberechtigten an den Freistellungsverpflichteten erbrachten Leistungen Absatz 1 Satz 1, 2 und 7 entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 4f Abs. 1** (Verteilung des Aufwands bei Übertragung von Verpflichtungen). Sentence 1 carries the rule (`ist der sich aus diesem Vorgang ergebende Aufwand … gleichmäßig verteilt als Betriebsausgabe abziehbar`). Sentence 3 is modelled as one exception case that removes the distribution. Sentence 2 (Passivposten), Sentence 4 and 5 (Teilbetriebsveräußerung, Veräußerungs- oder Aufgabeverlust), and Sentence 6 and 7 (Hinzurechnung, Rechtsnachfolger) are out of scope.

Out of scope: Abs. 2 (Schuldbeitritt or Erfüllungsübernahme with Schuldfreistellung), and the spreading period of 14 Jahre in Satz 1, which is not an input element. The § 7g Abs. 1 Satz 2 Nr. 1 profit limit and the §§ 14, 16, 18 cross-references appear only as words of the exception case. No amount or threshold of this subsection is stated in the slice, so no integer element is modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `obligation_transferred` (trigger) | BOOL | `Werden Verpflichtungen übertragen` (Satz 1) | `obligationTransferred` |
| `transferor_recognition_restricted` | BOOL | `die beim ursprünglich Verpflichteten Ansatzverboten, -beschränkungen oder Bewertungsvorbehalten unterlegen haben` (Satz 1) | `transferorRecognitionRestricted` |
| `distribution_exclusion_case` | BOOL | `Eine Verteilung des sich ergebenden Aufwands unterbleibt, wenn … im Rahmen einer Veräußerung oder Aufgabe des ganzen Betriebes oder des gesamten Mitunternehmeranteils … erfolgt; dies gilt auch, wenn ein Arbeitnehmer unter Mitnahme seiner erworbenen Pensionsansprüche … wechselt oder wenn der Betrieb … die Gewinngrenze des § 7g Absatz 1 Satz 2 Nummer 1 nicht überschreitet` (Satz 3) | `distributionExclusionCase` |

The element `distribution_exclusion_case` is one condition with three alternatives (Betriebs- or Mitunternehmeranteils-Veräußerung or -Aufgabe; Arbeitnehmerwechsel mit Pensionsansprüchen; Gewinngrenze des § 7g). The seat questions list all three alternatives. The element `transferor_recognition_restricted` is likewise one condition with three alternatives (Ansatzverbot, Ansatzbeschränkung, Bewertungsvorbehalt). The consequence (`als Betriebsausgabe abziehbar`, `gleichmäßig verteilt`) is not an input element. `Holds` means that the distribution of Satz 1 applies.

## Verdict rule

- **`Holds`:** `obligation_transferred` holds, `transferor_recognition_restricted` holds, and `distribution_exclusion_case` does not hold (`holds` = `all` of the two positive elements and `not` of the exception case).
- **`Negated`:** the trigger holds but the restriction at the transferor is absent, or an exception case of Satz 3 applies. Example: `Negated` with the exception present (`factsExcluded`, with the trigger and restriction present).
- **`Silent`:** the trigger fails. No obligation is transferred, so § 4f Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS4f`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same transfer with the restriction at the transferor present, `Holds`, versus the same transfer with a Satz 3 exception case present, `Negated`. Only `distribution_exclusion_case` differs.
- `holds_requires_all_elements`: `Holds` forces the transfer, the transferor restriction and the absence of the exception case.
- `silent_requires_no_transfer`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtige_person.json` (Steuerpflichtige Person) and `seats/finanzamt.json` (Finanzamt). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no transfer, all false), `Silent` (trigger absent, exception present), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met, with the Satz 3 exception case removing the distribution, in the input facts. It does not model the amount of the expense, the period of distribution, the Passivposten rule of Satz 2, the Teilbetriebsveräußerung rule of Satz 4, or the rules of Abs. 2. It does not establish how the facts are proven.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
