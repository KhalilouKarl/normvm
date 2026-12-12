# SGG § 178a — Anhörungsrüge

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 178a, 213752, 215991, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Auf die Rüge eines durch eine gerichtliche Entscheidung beschwerten Beteiligten ist das Verfahren fortzuführen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">ein Rechtsmittel oder ein anderer Rechtsbehelf gegen die Entscheidung nicht gegeben ist und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">das Gericht den Anspruch dieses Beteiligten auf rechtliches Gehör in entscheidungserheblicher Weise verletzt hat.</LA></DD></DL>Gegen eine der Endentscheidung vorausgehende Entscheidung findet die Rüge nicht statt.</P><P>(2) Die Rüge ist innerhalb von zwei Wochen nach Kenntnis von der Verletzung des rechtlichen Gehörs zu erheben; der Zeitpunkt der Kenntniserlangung ist glaubhaft zu machen. Nach Ablauf eines Jahres seit Bekanntgabe der angegriffenen Entscheidung kann die Rüge nicht mehr erhoben werden. Formlos mitgeteilte Entscheidungen gelten mit dem vierten Tage nach Aufgabe zur Post als bekannt gegeben. Die Rüge ist schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle bei dem Gericht zu erheben, dessen Entscheidung angegriffen wird. Die Rüge muss die angegriffene Entscheidung bezeichnen und das Vorliegen der in Absatz 1 Satz 1 Nr. 2 genannten Voraussetzungen darlegen.</P><P>(3) Den übrigen Beteiligten ist, soweit erforderlich, Gelegenheit zur Stellungnahme zu geben.</P><P>(4) Ist die Rüge nicht statthaft oder nicht in der gesetzlichen Form oder Frist erhoben, so ist sie als unzulässig zu verwerfen. Ist die Rüge unbegründet, weist das Gericht sie zurück. Die Entscheidung ergeht durch unanfechtbaren Beschluss. Der Beschluss soll kurz begründet werden.</P><P>(5) Ist die Rüge begründet, so hilft ihr das Gericht ab, indem es das Verfahren fortführt, soweit dies aufgrund der Rüge geboten ist. Das Verfahren wird in die Lage zurückversetzt, in der es sich vor dem Schluss der mündlichen Verhandlung befand. In schriftlichen Verfahren tritt an die Stelle des Schlusses der mündlichen Verhandlung der Zeitpunkt, bis zu dem Schriftsätze eingereicht werden können. Für den Ausspruch des Gerichts ist § 343 der Zivilprozessordnung entsprechend anzuwenden.</P><P>(6) § 175 Satz 3 ist entsprechend anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 178a Abs. 1** (Fortführung des Verfahrens auf die Rüge eines durch eine gerichtliche Entscheidung beschwerten Beteiligten). Out of scope: Abs. 2 (Fristen, Form und Darlegungslast), Abs. 3 (Stellungnahme der übrigen Beteiligten), Abs. 4 (Verwerfung und Zurückweisung), Abs. 5 (Abhilfe und Zurückversetzung) and Abs. 6 (Verweis auf § 175 Satz 3). The legal consequence of Abs. 1 (das Verfahren ist fortzuführen) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `ruege_beschwerter_beteiligter` | „Auf die Rüge eines durch eine gerichtliche Entscheidung beschwerten Beteiligten“ | BOOL | `trigger` |
| `kein_rechtsbehelf` | „ein Rechtsmittel oder ein anderer Rechtsbehelf gegen die Entscheidung nicht gegeben ist“ (Nr. 1) | BOOL | condition in `holds` |
| `gehoer_entscheidungserheblich_verletzt` | „das Gericht den Anspruch dieses Beteiligten auf rechtliches Gehör in entscheidungserheblicher Weise verletzt hat“ (Nr. 2) | BOOL | condition in `holds` |
| `nicht_vorausgehende_entscheidung` | „Gegen eine der Endentscheidung vorausgehende Entscheidung findet die Rüge nicht statt“ | BOOL | condition in `holds` |

The slice states no number in Abs. 1, so no integer element is used. The two-week and one-year periods of Abs. 2 are out of scope.

## Verdict rule

- **`Silent`:** `ruege_beschwerter_beteiligter` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `kein_rechtsbehelf`, `gehoer_entscheidungserheblich_verletzt` and `nicht_vorausgehende_entscheidung` are all true.
- **`Negated`:** the trigger is true, but at least one of the three conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, one Silent base case (all false), three isolated flips of the Holds vector (Negated), and one trigger flip (Silent).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `kein_rechtsbehelf` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/ruegefuehrer.json` (rügeführender Beteiligter) and `seats/gegenseite.json` (übrige Beteiligte) map the same four core fields. The Rechtsbehelf question names both „Rechtsmittel“ and „anderer Rechtsbehelf“. The Endentscheidung question names the preceding-decision alternative of Abs. 1 Satz 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
