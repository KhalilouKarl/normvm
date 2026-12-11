# AsylbLG § 5 — Arbeitsgelegenheiten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(asylblg, § 5, 34768, 37159, 942669b883762001bc835d73d8c2b07430f0bb70ea13d9156dab9f6a2463b1e3) -->
```xml-slice
<Content><P>(1) In Aufnahmeeinrichtungen im Sinne des § 44 des Asylgesetzes und in vergleichbaren Einrichtungen sollen Arbeitsgelegenheiten insbesondere zur Aufrechterhaltung und Betreibung der Einrichtung zur Verfügung gestellt werden; von der Bereitstellung dieser Arbeitsgelegenheiten unberührt bleibt die Verpflichtung der Leistungsberechtigten, Tätigkeiten der Selbstversorgung zu erledigen. Im Übrigen sollen soweit wie möglich Arbeitsgelegenheiten bei staatlichen, bei kommunalen und bei gemeinnützigen Trägern zur Verfügung gestellt werden, wenn das Arbeitsergebnis der Allgemeinheit dient.</P><P>(2) Für die zu leistende Arbeit nach Absatz 1 Satz 1 erster Halbsatz und Absatz 1 Satz 2 wird eine Aufwandsentschädigung von 80 Cent je Stunde ausgezahlt, soweit der Leistungsberechtigte nicht im Einzelfall höhere notwendige Aufwendungen nachweist, die ihm durch die Wahrnehmung der Arbeitsgelegenheit entstehen.</P><P>(3) Die Arbeitsgelegenheit ist zeitlich und räumlich so auszugestalten, daß sie auf zumutbare Weise und zumindest stundenweise ausgeübt werden kann. § 11 Absatz 4 des Zwölften Buches Sozialgesetzbuch gilt entsprechend. Ein sonstiger wichtiger Grund im Sinne von § 11 Absatz 4 Satz 1 Nummer 3 des Zwölften Buches Sozialgesetzbuch kann insbesondere auch dann vorliegen, wenn die oder der Leistungsberechtigte eine Beschäftigung auf dem allgemeinen Arbeitsmarkt, eine Berufsausbildung oder ein Studium aufnimmt oder aufgenommen hat.</P><P>(4) Arbeitsfähige, nicht erwerbstätige Leistungsberechtigte, die nicht mehr im schulpflichtigen Alter sind, sind zur Wahrnehmung einer zur Verfügung gestellten Arbeitsgelegenheit verpflichtet. Bei unbegründeter Ablehnung einer solchen Tätigkeit besteht nur Anspruch auf Leistungen entsprechend § 1a Absatz 1. Der Leistungsberechtigte ist vorher entsprechend zu belehren.</P><P>(5) Ein Arbeitsverhältnis im Sinne des Arbeitsrechts und ein Beschäftigungsverhältnis im Sinne der gesetzlichen Kranken- und Rentenversicherung werden nicht begründet. § 61 Abs. 1 des Asylgesetzes sowie asyl- und ausländerrechtliche Auflagen über das Verbot und die Beschränkung einer Erwerbstätigkeit stehen einer Tätigkeit nach den Absätzen 1 bis 4 nicht entgegen. Die Vorschriften über den Arbeitsschutz sowie die Grundsätze der Beschränkung der Arbeitnehmerhaftung finden entsprechende Anwendung.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 5 Abs. 4 Satz 1** (Pflicht arbeitsfähiger, nicht erwerbstätiger Leistungsberechtigter, die nicht mehr im schulpflichtigen Alter sind, zur Wahrnehmung einer zur Verfügung gestellten Arbeitsgelegenheit). The slice states no number in this subsection, so no integer element is used.

Out of scope: Abs. 1 (Sollvorschriften zur Bereitstellung von Arbeitsgelegenheiten), Abs. 2 (Aufwandsentschädigung), Abs. 3 (Ausgestaltung und Verweis auf § 11 Absatz 4 des Zwölften Buches Sozialgesetzbuch), Abs. 4 Satz 2 (Anspruch entsprechend § 1a Absatz 1) and Satz 3 (Belehrung), and Abs. 5 (Arbeitsverhältnis, Arbeitsschutz). The legal consequence of Satz 1 („sind zur Wahrnehmung … verpflichtet“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 4 Satz 1) | Kind | Role |
|---|---|---|---|
| `arbeitsgelegenheit_zur_verfuegung_gestellt` | „einer zur Verfügung gestellten Arbeitsgelegenheit“ | BOOL | `trigger` |
| `arbeitsfaehig` | „Arbeitsfähige“ | BOOL | condition in `holds` |
| `nicht_erwerbstaetig` | „nicht erwerbstätige Leistungsberechtigte“ | BOOL | condition in `holds` |
| `nicht_schulpflichtig` | „die nicht mehr im schulpflichtigen Alter sind“ | BOOL | condition in `holds` |

## Verdict rule

- **`Silent`:** `arbeitsgelegenheit_zur_verfuegung_gestellt` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `arbeitsfaehig`, `nicht_erwerbstaetig` and `nicht_schulpflichtig` are all true.
- **`Negated`:** the trigger is true, but at least one of the three conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds eight cases with distinct input vectors: one Holds, four Negated (multiple failures plus one isolated flip for each of the three conditions), and three Silent (all false, trigger-only flip, and a mixed vector without the trigger).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `arbeitsfaehig` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/behoerde.json` (Leistungsbehörde, die die Arbeitsgelegenheit zur Verfügung stellt) and `seats/leistungsberechtigte_person.json` (leistungsberechtigte Person) map the same four core fields. The trigger question on each seat names the statutory object („eine zur Verfügung gestellte Arbeitsgelegenheit“). The condition questions name „arbeitsfähig“, „nicht erwerbstätig“ and „nicht mehr im schulpflichtigen Alter“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
