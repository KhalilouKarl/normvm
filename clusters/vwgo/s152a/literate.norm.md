# VwGO § 152a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 152a, 204050, 206327, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Auf die Rüge eines durch eine gerichtliche Entscheidung beschwerten Beteiligten ist das Verfahren fortzuführen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">ein Rechtsmittel oder ein anderer Rechtsbehelf gegen die Entscheidung nicht gegeben ist und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">das Gericht den Anspruch dieses Beteiligten auf rechtliches Gehör in entscheidungserheblicher Weise verletzt hat.</LA></DD></DL>Gegen eine der Endentscheidung vorausgehende Entscheidung findet die Rüge nicht statt.</P><P>(2) Die Rüge ist innerhalb von zwei Wochen nach Kenntnis von der Verletzung des rechtlichen Gehörs zu erheben; der Zeitpunkt der Kenntniserlangung ist glaubhaft zu machen. Nach Ablauf eines Jahres seit Bekanntgabe der angegriffenen Entscheidung kann die Rüge nicht mehr erhoben werden. Formlos mitgeteilte Entscheidungen gelten mit dem vierten Tag nach Aufgabe zur Post als bekannt gegeben. Die Rüge ist schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle bei dem Gericht zu erheben, dessen Entscheidung angegriffen wird. § 67 Abs. 4 bleibt unberührt. Die Rüge muss die angegriffene Entscheidung bezeichnen und das Vorliegen der in Absatz 1 Satz 1 Nr. 2 genannten Voraussetzungen darlegen.</P><P>(3) Den übrigen Beteiligten ist, soweit erforderlich, Gelegenheit zur Stellungnahme zu geben.</P><P>(4) Ist die Rüge nicht statthaft oder nicht in der gesetzlichen Form oder Frist erhoben, so ist sie als unzulässig zu verwerfen. Ist die Rüge unbegründet, weist das Gericht sie zurück. Die Entscheidung ergeht durch unanfechtbaren Beschluss. Der Beschluss soll kurz begründet werden.</P><P>(5) Ist die Rüge begründet, so hilft ihr das Gericht ab, indem es das Verfahren fortführt, soweit dies aufgrund der Rüge geboten ist. Das Verfahren wird in die Lage zurückversetzt, in der es sich vor dem Schluss der mündlichen Verhandlung befand. In schriftlichen Verfahren tritt an die Stelle des Schlusses der mündlichen Verhandlung der Zeitpunkt, bis zu dem Schriftsätze eingereicht werden können. Für den Ausspruch des Gerichts ist § 343 der Zivilprozessordnung entsprechend anzuwenden.</P><P>(6) § 149 Abs. 1 Satz 2 ist entsprechend anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 152a Abs. 1** (Auf die Rüge hin Fortführung des Verfahrens). Satz 1 carries the conditions (`Auf die Rüge eines durch eine gerichtliche Entscheidung beschwerten Beteiligten ist das Verfahren fortzuführen, wenn` mit den Nummern 1 und 2). Satz 2 (`Gegen eine der Endentscheidung vorausgehende Entscheidung findet die Rüge nicht statt.`) is modelled as one further condition on the challenged decision.

Out of scope: Abs. 2 (Frist, Form und Inhalt der Rüge), Abs. 3 (Gelegenheit zur Stellungnahme), Abs. 4 (Verwerfung und Zurückweisung der Rüge), Abs. 5 (Abhilfe und Zurückversetzung des Verfahrens) and Abs. 6 (entsprechende Anwendung von § 149 Abs. 1 Satz 2). The consequence `ist das Verfahren fortzuführen` is not an input element; `Holds` means that the consequence applies.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `objection_raised` (trigger) | BOOL | `Auf die Rüge eines durch eine gerichtliche Entscheidung beschwerten Beteiligten` | `objectionRaised` |
| `decision_is_final` | BOOL | `Gegen eine der Endentscheidung vorausgehende Entscheidung findet die Rüge nicht statt.` (Satz 2, the challenged decision is the Endentscheidung) | `decisionIsFinal` |
| `no_remedy_available` | BOOL | `ein Rechtsmittel oder ein anderer Rechtsbehelf gegen die Entscheidung nicht gegeben ist` (Nr. 1) | `noRemedyAvailable` |
| `hearing_violated_relevantly` | BOOL | `das Gericht den Anspruch dieses Beteiligten auf rechtliches Gehör in entscheidungserheblicher Weise verletzt hat` (Nr. 2) | `hearingViolatedRelevantly` |

No element is an integer: the modelled subsection states no amount, period in days or count. The period of two weeks in Abs. 2 is out of scope.

## Verdict rule

- **`Holds`:** the trigger holds, the challenged decision is the Endentscheidung, no Rechtsmittel or other Rechtsbehelf is available, and the right to be heard was violated in a way that matters for the decision (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three remaining conditions fails. Example: `Negated` with the challenged decision not final (`factsInterlocutory`).
- **`Silent`:** the trigger fails. No Rüge is raised, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS152a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same Rüge with all conditions met, `Holds`, versus the same Rüge against a preceding decision, `Negated`. Only `decision_is_final` differs.
- `holds_requires_all_elements`: `Holds` forces all four elements.
- `silent_requires_objection`: `Silent` is reached only when no Rüge is raised.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/ruegefuehrer.json` (Rügeführer) and `seats/gegenpartei.json` (Gegenpartei). Each seat question covers both alternatives of the elements that have them: "Rechtsmittel oder anderer Rechtsbehelf" in `no_remedy_available` and the two sides of the Endentscheidung condition.

`tests/mirror_cases.json` holds eight cases: `Holds` (all true), `Negated` (several failures), `Silent` (no Rüge, all false), one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other three give `Negated`), and one further `Negated` vector with only the Endentscheidung condition present.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, the time limit or form of the Rüge under Abs. 2, the reasoning of the decision, or the procedural consequences under Abs. 4 and 5.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
