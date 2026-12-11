# FamGKG § 61 — Abhilfe bei Verletzung des Anspruchs auf rechtliches Gehör

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famgkg, § 61, 81769, 83554, 2e8974b9acf3e4e385f40006eedf66e534651a482eab424d85894f6d456c9cd3) -->
```xml-slice
<Content><P>(1) Auf die Rüge eines durch die Entscheidung beschwerten Beteiligten ist das Verfahren fortzuführen, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>ein Rechtsmittel oder ein anderer Rechtsbehelf gegen die Entscheidung nicht gegeben ist und</LA></DD><DT>2.</DT><DD Font="normal"><LA>das Gericht den Anspruch dieses Beteiligten auf rechtliches Gehör in entscheidungserheblicher Weise verletzt hat.</LA></DD></DL></P><P>(2) Die Rüge ist innerhalb von zwei Wochen nach Kenntnis von der Verletzung des rechtlichen Gehörs zu erheben; der Zeitpunkt der Kenntniserlangung ist glaubhaft zu machen. Nach Ablauf eines Jahres seit Bekanntmachung der angegriffenen Entscheidung kann die Rüge nicht mehr erhoben werden. Formlos mitgeteilte Entscheidungen gelten mit dem vierten Tag nach Aufgabe zur Post als bekannt gemacht. Die Rüge ist bei dem Gericht zu erheben, dessen Entscheidung angegriffen wird; § 57 Abs. 4 Satz 1 und 2 gilt entsprechend. Die Rüge muss die angegriffene Entscheidung bezeichnen und das Vorliegen der in Absatz 1 Nr. 2 genannten Voraussetzungen darlegen.</P><P>(3) Den übrigen Beteiligten ist, soweit erforderlich, Gelegenheit zur Stellungnahme zu geben.</P><P>(4) Das Gericht hat von Amts wegen zu prüfen, ob die Rüge an sich statthaft und ob sie in der gesetzlichen Form und Frist erhoben ist. Mangelt es an einem dieser Erfordernisse, so ist die Rüge als unzulässig zu verwerfen. Ist die Rüge unbegründet, weist das Gericht sie zurück. Die Entscheidung ergeht durch unanfechtbaren Beschluss. Der Beschluss soll kurz begründet werden.</P><P>(5) Ist die Rüge begründet, so hilft ihr das Gericht ab, indem es das Verfahren fortführt, soweit dies aufgrund der Rüge geboten ist.</P><P>(6) Kosten werden nicht erstattet.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 61 Abs. 1** (Rüge eines durch die Entscheidung beschwerten Beteiligten; Nr. 1 und Nr. 2 sind durch „und“ verbunden). Out of scope: Abs. 2 (Rügefrist, Form, Zuständigkeit des Gerichts), Abs. 3 (Stellungnahme der übrigen Beteiligten), Abs. 4 (Prüfung von Amts wegen, Zurückweisung, Beschluss), Abs. 5 (Abhilfe bei begründeter Rüge) and Abs. 6 (Kostenregelung). The legal consequence of Abs. 1 (das Verfahren ist fortzuführen) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `ruege_beschwerter_beteiligter` | „Auf die Rüge eines durch die Entscheidung beschwerten Beteiligten“ | BOOL | `trigger` |
| `kein_rechtsbehelf_gegeben` | „ein Rechtsmittel oder ein anderer Rechtsbehelf gegen die Entscheidung nicht gegeben ist“ (Nr. 1) | BOOL | condition in `holds` |
| `gehoer_entscheidungserheblich_verletzt` | „das Gericht den Anspruch dieses Beteiligten auf rechtliches Gehör in entscheidungserheblicher Weise verletzt hat“ (Nr. 2) | BOOL | condition in `holds` |

The slice states no number in Abs. 1, so no integer element is used. The two-week objection period in Abs. 2 is out of scope and is not modelled.

## Verdict rule

- **`Silent`:** `ruege_beschwerter_beteiligter` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `kein_rechtsbehelf_gegeben` and `gehoer_entscheidungserheblich_verletzt` are both true.
- **`Negated`:** the trigger is true, but at least one of the two numbered conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases with distinct input vectors: one Holds, two Negated, two Silent, and the isolated flips of the trigger (Silent), of Nr. 1 (Negated) and of Nr. 2 (Negated) from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `gehoer_entscheidungserheblich_verletzt` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/beschwerter_beteiligter.json` (Rügeführer) and `seats/gericht.json` (entscheidendes Gericht) map the same three core fields. The remedy question on each seat names both alternatives of Nr. 1, Rechtsmittel and anderer Rechtsbehelf. The trigger question names the party adversely affected by the decision.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
