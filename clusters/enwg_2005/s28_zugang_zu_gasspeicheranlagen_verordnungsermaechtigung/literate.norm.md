# EnWG 2005 § 28 — Zugang zu Gasspeicheranlagen; Verordnungsermächtigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(enwg_2005, § 28, 630843, 633003, 4131a44c8c841975adf5da6695f3b32e43ebb327c55b78a71d55916c71695612) -->
```xml-slice
<Content><P>(1) Betreiber von Gasspeicheranlagen haben anderen Unternehmen den Zugang zu ihren Gasspeicheranlagen und Hilfsdiensten zu angemessenen und diskriminierungsfreien technischen und wirtschaftlichen Bedingungen zu gewähren, sofern der Zugang für einen effizienten Netzzugang im Hinblick auf die Belieferung der Kunden technisch oder wirtschaftlich erforderlich ist. Der Zugang zu einer Gasspeicheranlage gilt als technisch oder wirtschaftlich erforderlich für einen effizienten Netzzugang im Hinblick auf die Belieferung von Kunden, wenn es sich bei der Gasspeicheranlage um einen Untergrundspeicher, mit Ausnahme von unterirdischen Röhrenspeichern, handelt. Der Zugang ist im Wege des verhandelten Zugangs zu gewähren.</P><P>(2) Betreiber von Gasspeicheranlagen können den Zugang nach Absatz 1 verweigern, soweit sie nachweisen, dass ihnen der Zugang aus betriebsbedingten oder sonstigen Gründen unter Berücksichtigung des Zwecks des § 1 nicht möglich oder nicht zumutbar ist. Die Ablehnung ist in Textform zu begründen.</P><P>(3) Betreiber von Gasspeicheranlagen sind verpflichtet, den Standort der Gasspeicheranlage, Informationen über verfügbare Kapazitäten, darüber, zu welchen Gasspeicheranlagen verhandelter Zugang zu gewähren ist, sowie ihre wesentlichen Geschäftsbedingungen für den Speicherzugang im Internet zu veröffentlichen. Dies betrifft insbesondere die verfahrensmäßige Behandlung von Speicherzugangsanfragen, die Beschaffenheit des zu speichernden Gases, die nominale Arbeitsgaskapazität, die Ein- und Ausspeicherungsperiode, soweit für ein Angebot der Betreiber von Gasspeicheranlagen erforderlich, sowie die technisch minimal erforderlichen Volumen für die Ein- und Ausspeicherung. Die Betreiber von Gasspeicheranlagen konsultieren bei der Ausarbeitung der wesentlichen Geschäftsbedingungen die Speichernutzer.</P><P>(4) Das Bundesministerium für Wirtschaft und Energie wird ermächtigt, durch Rechtsverordnung mit Zustimmung des Bundesrates die technischen und wirtschaftlichen Bedingungen sowie die inhaltliche Gestaltung der Verträge über den Zugang zu den Gasspeicheranlagen zu regeln.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 28 Abs. 1 Satz 1 und Satz 2** (Zugangspflicht der Betreiber von Gasspeicheranlagen, soweit der Zugang für einen effizienten Netzzugang technisch oder wirtschaftlich erforderlich ist, einschließlich der Fiktion für Untergrundspeicher) together with **§ 28 Abs. 2 Satz 1** (Nachweis, mit dem der Betreiber den Zugang verweigern kann). Abs. 1 Satz 1 and Abs. 2 Satz 1 are the only places in § 28 that state conditions for the access duty; Abs. 1 is the operative rule and Abs. 2 Satz 1 is the proviso that defeats it. The proviso is included because Abs. 1 alone yields fewer than three distinct conditions. Out of scope: § 28 Abs. 1 Satz 1 „im Wege des verhandelten Zugangs“ (mode of access), § 28 Abs. 2 Satz 2 (Textform der Ablehnung), § 28 Abs. 3 (Veröffentlichungspflicht) and § 28 Abs. 4 (Verordnungsermächtigung). The legal consequence („zu gewähren“, „können … verweigern“), the „angemessenen und diskriminierungsfreien“ quality of the access and the operator and requester presuppositions („Betreiber von Gasspeicheranlagen“, „anderen Unternehmen“) are not elements.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `zugang_erforderlich` | Abs. 1 Satz 1: „sofern der Zugang für einen effizienten Netzzugang im Hinblick auf die Belieferung der Kunden technisch oder wirtschaftlich erforderlich ist“ | BOOL | part of `trigger` |
| `untergrundspeicher_ohne_roehrenspeicher` | Abs. 1 Satz 2: „gilt als technisch oder wirtschaftlich erforderlich …, wenn es sich bei der Gasspeicheranlage um einen Untergrundspeicher, mit Ausnahme von unterirdischen Röhrenspeichern, handelt“ | BOOL | part of `trigger` (alternative route to necessity) |
| `nachweis_unmoeglich_oder_unzumutbar` | Abs. 2 Satz 1: „soweit sie nachweisen, dass ihnen der Zugang aus betriebsbedingten oder sonstigen Gründen unter Berücksichtigung des Zwecks des § 1 nicht möglich oder nicht zumutbar ist“ | BOOL | condition in `holds` (negated: the proof defeats the duty) |

No integer element is used: the slice states no number, period or amount in the modelled sentences.

## Verdict rule

- `trigger` = `zugang_erforderlich` OR `untergrundspeicher_ohne_roehrenspeicher`. If neither holds, the rule is not engaged: **`Silent`**.
- `holds` = (trigger) AND NOT `nachweis_unmoeglich_oder_unzumutbar`. The access duty applies: **`Holds`**.
- Otherwise (trigger true, refusal ground proven): **`Negated`**.

`export.lean` implements `evalVerdict` in element order. `tests/mirror_cases.json` holds seven cases: Holds (base, deemed route, both routes), Negated (base with proof, deemed with proof), Silent (no route; proof only). The isolated flip from the base Holds vector gives Silent for `zugang_erforderlich`, Negated for `nachweis_unmoeglich_oder_unzumutbar`, and Holds for `untergrundspeicher_ohne_roehrenspeicher`, which is a second route to the same trigger and so changes no verdict.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: Holds case; the same case with the refusal proof set to true gives Negated; the same case with the access requirement removed gives Silent.
- `holds_requires_all_elements`: Holds implies an engaging route and no proven refusal ground.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

`seats/betreiber.json` (Betreiber von Gasspeicheranlagen) and `seats/zugangsbegehrendes_unternehmen.json` (zugangsbegehrendes Unternehmen) map the same three core fields. The necessity question names both „technisch“ and „wirtschaftlich“. The refusal question names both „nicht möglich“ and „nicht zumutbar“, and both „betriebsbedingten“ and „sonstigen Gründen“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
