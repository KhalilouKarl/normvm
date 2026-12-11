# IfSG § 43 — Belehrung, Bescheinigung des Gesundheitsamtes

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 43, 333651, 337006, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>(1) Personen dürfen gewerbsmäßig die in § 42 Abs. 1 bezeichneten Tätigkeiten erstmalig nur dann ausüben und mit diesen Tätigkeiten erstmalig nur dann beschäftigt werden, wenn durch eine nicht mehr als drei Monate alte Bescheinigung des Gesundheitsamtes oder eines vom Gesundheitsamt beauftragten Arztes nachgewiesen ist, dass sie <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">über die in § 42 Abs. 1 genannten Tätigkeitsverbote und über die Verpflichtungen nach den Absätzen 2, 4 und 5 vom Gesundheitsamt oder von einem durch das Gesundheitsamt beauftragten Arzt belehrt wurden und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">nach der Belehrung im Sinne der Nummer 1 in Textform erklärt haben, dass ihnen keine Tatsachen für ein Tätigkeitsverbot bei ihnen bekannt sind.</LA></DD></DL>Liegen Anhaltspunkte vor, dass bei einer Person Hinderungsgründe nach § 42 Abs. 1 bestehen, so darf die Bescheinigung erst ausgestellt werden, wenn durch ein ärztliches Zeugnis nachgewiesen ist, dass Hinderungsgründe nicht oder nicht mehr bestehen.</P><P>(2) Treten bei Personen nach Aufnahme ihrer Tätigkeit Hinderungsgründe nach § 42 Abs. 1 auf, sind sie verpflichtet, dies ihrem Arbeitgeber oder Dienstherrn unverzüglich mitzuteilen.</P><P>(3) Werden dem Arbeitgeber oder Dienstherrn Anhaltspunkte oder Tatsachen bekannt, die ein Tätigkeitsverbot nach § 42 Abs. 1 begründen, so hat dieser unverzüglich die zur Verhinderung der Weiterverbreitung der Krankheitserreger erforderlichen Maßnahmen einzuleiten.</P><P>(4) Der Arbeitgeber hat Personen, die eine der in § 42 Abs. 1 Satz 1 oder 2 genannten Tätigkeiten ausüben, nach Aufnahme ihrer Tätigkeit und im Weiteren alle zwei Jahre über die in § 42 Abs. 1 genannten Tätigkeitsverbote und über die Verpflichtung nach Absatz 2 zu belehren. Die Teilnahme an der Belehrung ist zu dokumentieren. Die Sätze 1 und 2 finden für Dienstherren entsprechende Anwendung.</P><P>(5) Die Bescheinigung nach Absatz 1 und die letzte Dokumentation der Belehrung nach Absatz 4 sind beim Arbeitgeber aufzubewahren. Der Arbeitgeber hat die Nachweise nach Satz 1 und, sofern er eine in § 42 Abs. 1 bezeichnete Tätigkeit selbst ausübt, die ihn betreffende Bescheinigung nach Absatz 1 Satz 1 an der Betriebsstätte verfügbar zu halten und der zuständigen Behörde und ihren Beauftragten auf Verlangen vorzulegen. Bei Tätigkeiten an wechselnden Standorten genügt die Vorlage einer beglaubigten Abschrift oder einer beglaubigten Kopie.</P><P>(6) Im Falle der Geschäftsunfähigkeit oder der beschränkten Geschäftsfähigkeit treffen die Verpflichtungen nach Absatz 1 Satz 1 Nr. 2 und Absatz 2 denjenigen, dem die Sorge für die Person zusteht. Die gleiche Verpflichtung trifft auch den Betreuer, soweit die Sorge für die Person zu seinem Aufgabenkreis gehört. Die den Arbeitgeber oder Dienstherrn betreffenden Verpflichtungen nach dieser Vorschrift gelten entsprechend für Personen, die die in § 42 Abs. 1 genannten Tätigkeiten selbständig ausüben.</P><P>(7) Das Bundesministerium für Gesundheit wird ermächtigt, durch Rechtsverordnung mit Zustimmung des Bundesrates Untersuchungen und weitergehende Anforderungen vorzuschreiben oder Anforderungen einzuschränken, wenn Rechtsakte der Europäischen Union dies erfordern.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 43 Abs. 1 Satz 1** (Bescheinigung und Belehrung vor erstmaliger Ausübung einer Tätigkeit nach § 42 Abs. 1). The rule reads `Personen dürfen ... erstmalig nur dann ausüben ..., wenn durch eine nicht mehr als drei Monate alte Bescheinigung ... nachgewiesen ist, dass sie ... belehrt wurden und ... in Textform erklärt haben`. The other subsections are out of scope: Abs. 1 Satz 2 (ärztliches Zeugnis bei Anhaltspunkten), Abs. 2 (Mitteilungspflicht), Abs. 3 (Maßnahmen des Arbeitgebers), Abs. 4 (zweijährige Wiederholung und Dokumentation), Abs. 5 (Aufbewahrung und Vorlage), Abs. 6 (Geschäftsunfähigkeit und Betreuer) and Abs. 7 (Verordnungsermächtigung).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `first_engagement` (trigger) | BOOL | `gewerbsmäßig die in § 42 Abs. 1 bezeichneten Tätigkeiten erstmalig ... ausüben und mit diesen Tätigkeiten erstmalig ... beschäftigt werden` (both alternatives in one element) | `firstEngagement` |
| `certificate_current` | BOOL | `durch eine nicht mehr als drei Monate alte Bescheinigung ... nachgewiesen ist` | `certificateCurrent` |
| `instructed` | BOOL | `über die in § 42 Abs. 1 genannten Tätigkeitsverbote ... belehrt wurden` (Nr. 1) | `instructed` |
| `textform_declaration` | BOOL | `nach der Belehrung im Sinne der Nummer 1 in Textform erklärt haben, dass ihnen keine Tatsachen für ein Tätigkeitsverbot bei ihnen bekannt sind` (Nr. 2) | `textformDeclaration` |

No element is an integer. The period `nicht mehr als drei Monate` is a period in months, so it enters as the Boolean `certificate_current` and not as an integer. The performer of the instruction (`vom Gesundheitsamt oder von einem ... beauftragten Arzt`), the issuer of the certificate and the content of the duties in Abs. 2, 4 and 5 that the instruction covers are not modelled as conditions. The consequence (`ausüben`, `beschäftigt werden`) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met.

## Verdict rule

- **`Holds`:** `certificate_current`, `instructed` and `textform_declaration` all hold.
- **`Negated`:** `first_engagement` holds but at least one of the three conditions fails.
- **`Silent`:** `first_engagement` fails. The first-engagement case of Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.IfsgS43`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same first engagement with all conditions met (`Holds`) versus the same case with `textform_declaration` absent (`Negated`). Only `textform_declaration` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_first_engagement`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/person.json` (Person, die die Tätigkeit erstmalig aufnehmen will) and `seats/behoerde.json` (Behörde). `tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (several failures), `Silent` (trigger absent, all false), `Silent` (trigger absent, certificate present), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; the three conditions give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It takes the facts as established and does not check whether a certificate is genuine. The second sentence of Abs. 1 (ärztliches Zeugnis bei Anhaltspunkten für Hinderungsgründe) and the later subsections are out of scope.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
