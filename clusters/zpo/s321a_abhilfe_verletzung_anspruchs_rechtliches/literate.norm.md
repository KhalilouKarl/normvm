# ZPO § 321a — Abhilfe bei Verletzung des Anspruchs auf rechtliches Gehör

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 321a, 467643, 469775, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Auf die Rüge der durch die Entscheidung beschwerten Partei ist das Verfahren fortzuführen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">ein Rechtsmittel oder ein anderer Rechtsbehelf gegen die Entscheidung nicht gegeben ist und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">das Gericht den Anspruch dieser Partei auf rechtliches Gehör in entscheidungserheblicher Weise verletzt hat.</LA></DD></DL>Gegen eine der Endentscheidung vorausgehende Entscheidung findet die Rüge nicht statt.</P><P>(2) Die Rüge ist innerhalb einer Notfrist von zwei Wochen nach Kenntnis von der Verletzung des rechtlichen Gehörs zu erheben; der Zeitpunkt der Kenntniserlangung ist glaubhaft zu machen. Nach Ablauf eines Jahres seit Bekanntgabe der angegriffenen Entscheidung kann die Rüge nicht mehr erhoben werden. Formlos mitgeteilte Entscheidungen gelten mit dem vierten Tag nach Aufgabe zur Post als bekannt gegeben. Die Rüge ist schriftlich bei dem Gericht zu erheben, dessen Entscheidung angegriffen wird. Die Rüge muss die angegriffene Entscheidung bezeichnen und das Vorliegen der in Absatz 1 Satz 1 Nr. 2 genannten Voraussetzungen darlegen.</P><P>(3) Dem Gegner ist, soweit erforderlich, Gelegenheit zur Stellungnahme zu geben.</P><P>(4) Das Gericht hat von Amts wegen zu prüfen, ob die Rüge an sich statthaft und ob sie in der gesetzlichen Form und Frist erhoben ist. Mangelt es an einem dieser Erfordernisse, so ist die Rüge als unzulässig zu verwerfen. Ist die Rüge unbegründet, weist das Gericht sie zurück. Die Entscheidung ergeht durch unanfechtbaren Beschluss. Der Beschluss soll kurz begründet werden.</P><P>(5) Ist die Rüge begründet, so hilft ihr das Gericht ab, indem es das Verfahren fortführt, soweit dies auf Grund der Rüge geboten ist. Das Verfahren wird in die Lage zurückversetzt, in der es sich vor dem Schluss der mündlichen Verhandlung befand. § 343 gilt entsprechend. In schriftlichen Verfahren tritt an die Stelle des Schlusses der mündlichen Verhandlung der Zeitpunkt, bis zu dem Schriftsätze eingereicht werden können.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 321a Abs. 1 Satz 1** (Fortführung des Verfahrens auf die Rüge der beschwerten Partei). The other subsections are out of scope: Abs. 1 Satz 2 (Ausschluss der Rüge gegen vorausgehende Entscheidungen), Abs. 2 (Frist und Form der Rüge), Abs. 3 (Gelegenheit zur Stellungnahme), Abs. 4 (Prüfung und Zurückweisung durch Beschluss) and Abs. 5 (Abhilfe und Zurückversetzung des Verfahrens).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `rule_raised_by_aggrieved_party` (trigger) | BOOL | `Auf die Rüge der durch die Entscheidung beschwerten Partei` | `ruleRaisedByAggrievedParty` |
| `no_other_remedy` | BOOL | `ein Rechtsmittel oder ein anderer Rechtsbehelf gegen die Entscheidung nicht gegeben ist` (Nr. 1) | `noOtherRemedy` |
| `hearing_violated_relevantly` | BOOL | `das Gericht den Anspruch dieser Partei auf rechtliches Gehör in entscheidungserheblicher Weise verletzt hat` (Nr. 2) | `hearingViolatedRelevantly` |

No element is an integer: the slice states no amount, period or count for this rule. The consequence (`ist das Verfahren fortzuführen`) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met and the procedure is to be continued on the Rüge.

## Verdict rule

- **`Holds`:** the trigger holds, `no_other_remedy` holds and `hearing_violated_relevantly` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of Nr. 1 or Nr. 2 fails.
- **`Silent`:** the trigger fails. No Rüge is raised by the aggrieved party, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS321a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds vector versus the same vector with Nr. 1 failing (`factsRemedyAvailable`, `Negated`) and versus the same vector with Nr. 2 failing (`factsNoViolation`, `Negated`).
- `holds_requires_all_elements`: `Holds` forces the trigger and both Nr. 1 and Nr. 2.
- `silent_requires_no_rule`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/ruegefuehrer.json` (the party raising the Rüge) and `seats/gegner.json` (the opposing party). Each seat question covers both alternatives of Nr. 1 (`Rechtsmittel` and `anderer Rechtsbehelf`) through the wording `weder ... noch`. `tests/mirror_cases.json` holds all eight distinct Boolean vectors: `Holds` (C1), the isolated flips from the Holds vector (C2 for Nr. 1, C3 for Nr. 2, C4 for the trigger, which gives `Silent`), and further combinations (C5 to C8).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model whether a Rüge was filed in time or in form (Abs. 2), whether the Rüge is admissible or well-founded (Abs. 4), or the consequences of a continued procedure (Abs. 5). The exclusion of Rügen against decisions preceding a final decision (Abs. 1 Satz 2) is a separate sentence and is not modelled here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
