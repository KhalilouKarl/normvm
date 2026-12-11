# FamFG § 44 — Abhilfe bei Verletzung des Anspruchs auf rechtliches Gehör

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 44, 172788, 174452, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Auf die Rüge eines durch eine Entscheidung beschwerten Beteiligten ist das Verfahren fortzuführen, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>ein Rechtsmittel oder ein Rechtsbehelf gegen die Entscheidung oder eine andere Abänderungsmöglichkeit nicht gegeben ist und</LA></DD><DT>2.</DT><DD Font="normal"><LA>das Gericht den Anspruch dieses Beteiligten auf rechtliches Gehör in entscheidungserheblicher Weise verletzt hat.</LA></DD></DL>Gegen eine der Endentscheidung vorausgehende Entscheidung findet die Rüge nicht statt.</P><P>(2) Die Rüge ist innerhalb von zwei Wochen nach Kenntnis von der Verletzung des rechtlichen Gehörs zu erheben; der Zeitpunkt der Kenntniserlangung ist glaubhaft zu machen. Nach Ablauf eines Jahres seit der Bekanntgabe der angegriffenen Entscheidung an diesen Beteiligten kann die Rüge nicht mehr erhoben werden. Die Rüge ist schriftlich oder zur Niederschrift bei dem Gericht zu erheben, dessen Entscheidung angegriffen wird. Die Rüge muss die angegriffene Entscheidung bezeichnen und das Vorliegen der in Absatz 1 Satz 1 Nr. 2 genannten Voraussetzungen darlegen.</P><P>(3) Den übrigen Beteiligten ist, soweit erforderlich, Gelegenheit zur Stellungnahme zu geben.</P><P>(4) Ist die Rüge nicht in der gesetzlichen Form oder Frist erhoben, ist sie als unzulässig zu verwerfen. Ist die Rüge unbegründet, weist das Gericht sie zurück. Die Entscheidung ergeht durch nicht anfechtbaren Beschluss. Der Beschluss soll kurz begründet werden.</P><P>(5) Ist die Rüge begründet, hilft ihr das Gericht ab, indem es das Verfahren fortführt, soweit dies auf Grund der Rüge geboten ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 44 Abs. 1** (Fortführung des Verfahrens auf die Rüge eines durch eine Entscheidung beschwerten Beteiligten). Satz 1 carries the two conditions Nr. 1 and Nr. 2, and Satz 2 (`Gegen eine der Endentscheidung vorausgehende Entscheidung findet die Rüge nicht statt.`) is a further condition of the same subsection.

Out of scope: Abs. 2 (the two-week period, the form of the complaint and the required statement of facts), Abs. 3 (opportunity to comment for the other parties), Abs. 4 (rejection as inadmissible or unfounded, and form of the decision) and Abs. 5 (the consequence of a justified complaint, which is the continuation of the proceedings).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `ruege_erhoben` (trigger) | BOOL | `Auf die Rüge eines durch eine Entscheidung beschwerten Beteiligten` | `ruegeErhoben` |
| `kein_rechtsmittel` | BOOL | `ein Rechtsmittel oder ein Rechtsbehelf gegen die Entscheidung oder eine andere Abänderungsmöglichkeit nicht gegeben ist` (Nr. 1) | `keinRechtsmittel` |
| `gehoer_verletzt` | BOOL | `das Gericht den Anspruch dieses Beteiligten auf rechtliches Gehör in entscheidungserheblicher Weise verletzt hat` (Nr. 2) | `gehoerVerletzt` |
| `challenged_not_preceding` | BOOL | `Gegen eine der Endentscheidung vorausgehende Entscheidung findet die Rüge nicht statt.` (Satz 2, as a positive condition) | `challengedNotPreceding` |

No element is an integer: the slice states no period in days, no amount and no rate for Abs. 1. The consequence (`ist das Verfahren fortzuführen`) is not an input element. `Holds` means that the conditions of Abs. 1 are met, so the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds, and `kein_rechtsmittel`, `gehoer_verletzt` and `challenged_not_preceding` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three conditions fails. Example: `Negated` with `challenged_not_preceding` failing (`factsPreceding`).
- **`Silent`:** the trigger fails. No complaint of an aggrieved party is raised, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS44`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same complaint with all conditions met, `Holds`, versus the same complaint against a decision that precedes the final decision, `Negated`. Only `challenged_not_preceding` differs.
- `holds_requires_all_elements`: `Holds` forces the complaint and every condition of Abs. 1.
- `silent_requires_no_complaint`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/ruegefuehrer.json` (Rügeführer) and `seats/anderer_beteiligter.json` (anderer Beteiligter). Each statutory alternative of Nr. 1 (`Rechtsmittel`, `Rechtsbehelf`, `andere Abänderungsmöglichkeit`) is named in the seat questions for `kein_rechtsmittel`.

`tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no complaint, all false), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the other three flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, the time limits and form requirements of Abs. 2, the procedure after a complaint under Abs. 3 and Abs. 4, or the consequences of a decision under Abs. 5.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
