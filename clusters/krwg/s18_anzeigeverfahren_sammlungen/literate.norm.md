# KrWG § 18 — Anzeigeverfahren für Sammlungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(krwg, § 18, 92696, 97373, 8c1f0c66328a316b42361ebfcc9d89b7c426e3096c941cd4912ef10c21c5b9dc) -->
```xml-slice
<Content><P>(1) Gemeinnützige Sammlungen im Sinne des § 17 Absatz 2 Satz 1 Nummer 3 und gewerbliche Sammlungen im Sinne des § 17 Absatz 2 Satz 1 Nummer 4 sind spätestens drei Monate vor ihrer beabsichtigten Aufnahme durch ihren Träger der zuständigen Behörde nach Maßgabe der Absätze 2 und 3 anzuzeigen.</P><P>(2) Der Anzeige einer gewerblichen Sammlung sind beizufügen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Angaben über die Größe und Organisation des Sammlungsunternehmens,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Angaben über Art, Ausmaß und Dauer, insbesondere über den größtmöglichen Umfang und die Mindestdauer der Sammlung,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Angaben über Art, Menge und Verbleib der zu verwertenden Abfälle,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">eine Darlegung der innerhalb des angezeigten Zeitraums vorgesehenen Verwertungswege einschließlich der erforderlichen Maßnahmen zur Sicherstellung ihrer Kapazitäten sowie</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">eine Darlegung, wie die ordnungsgemäße und schadlose Verwertung der gesammelten Abfälle im Rahmen der Verwertungswege nach Nummer 4 gewährleistet wird.</LA></DD></DL></P><P>(3) Der Anzeige der gemeinnützigen Sammlung sind beizufügen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Angaben über die Größe und Organisation des Trägers der gemeinnützigen Sammlung sowie gegebenenfalls des Dritten, der mit der Sammlung beauftragt wird, sowie</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Angaben über Art, Ausmaß und Dauer der Sammlung.</LA></DD></DL>Die Behörde kann verlangen, dass der Anzeige der gemeinnützigen Sammlung Unterlagen entsprechend Absatz 2 Nummer 3 bis 5 beizufügen sind.</P><P>(4) Die zuständige Behörde fordert den von der gewerblichen oder gemeinnützigen Sammlung betroffenen öffentlich-rechtlichen Entsorgungsträger auf, für seinen Zuständigkeitsbereich eine Stellungnahme innerhalb einer Frist von zwei Monaten abzugeben. Hat der öffentlich-rechtliche Entsorgungsträger bis zum Ablauf dieser Frist keine Stellungnahme abgegeben, ist davon auszugehen, dass sich dieser nicht äußern will.</P><P>(5) Die zuständige Behörde kann die angezeigte Sammlung von Bedingungen abhängig machen, sie zeitlich befristen oder Auflagen für sie vorsehen, soweit dies erforderlich ist, um die Erfüllung der Voraussetzungen nach § 17 Absatz 2 Satz 1 Nummer 3 oder Nummer 4 sicherzustellen. Die zuständige Behörde hat die Durchführung der angezeigten Sammlung zu untersagen, wenn Tatsachen bekannt sind, aus denen sich Bedenken gegen die Zuverlässigkeit des Anzeigenden oder der für die Leitung und Beaufsichtigung der Sammlung verantwortlichen Personen ergeben, oder die Einhaltung der in § 17 Absatz 2 Satz 1 Nummer 3 oder Nummer 4 genannten Voraussetzungen anders nicht zu gewährleisten ist.</P><P>(6) Die zuständige Behörde kann bestimmen, dass eine gewerbliche Sammlung mindestens für einen bestimmten Zeitraum durchzuführen ist; dieser Zeitraum darf drei Jahre nicht überschreiten. Wird die gewerbliche Sammlung vor Ablauf des nach Satz 1 bestimmten Mindestzeitraums eingestellt oder innerhalb dieses Zeitraums in ihrer Art und ihrem Ausmaß in Abweichung von den von der Behörde nach Absatz 5 Satz 1 festgelegten Bedingungen oder Auflagen wesentlich eingeschränkt, ist der Träger der gewerblichen Sammlung dem betroffenen öffentlich-rechtlichen Entsorgungsträger gegenüber zum Ersatz der Mehraufwendungen verpflichtet, die für die Sammlung und Verwertung der bislang von der gewerblichen Sammlung erfassten Abfälle erforderlich sind. Zur Absicherung des Ersatzanspruchs kann die zuständige Behörde dem Träger der gewerblichen Sammlung eine Sicherheitsleistung auferlegen.</P><P>(7) Soweit eine gewerbliche Sammlung, die zum Zeitpunkt des Inkrafttretens dieses Gesetzes bereits durchgeführt wurde, die Funktionsfähigkeit des öffentlich-rechtlichen Entsorgungsträgers, des von diesem beauftragten Dritten oder des auf Grund einer Rechtsverordnung nach § 25 eingerichteten Rücknahmesystems bislang nicht gefährdet hat, ist bei Anordnungen nach Absatz 5 oder 6 der Grundsatz der Verhältnismäßigkeit, insbesondere ein schutzwürdiges Vertrauen des Trägers der Sammlung auf ihre weitere Durchführung, zu beachten.</P><P>(8) Der von der gewerblichen Sammlung betroffene öffentlich-rechtliche Entsorgungsträger hat einen Anspruch darauf, dass die für gewerbliche Sammlungen geltenden Bestimmungen des Anzeigeverfahrens eingehalten werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 18 Absatz 1 Satz 1** (Anzeigepflicht für gemeinnützige und gewerbliche Sammlungen). The subsections Absatz 2 to 8 are out of scope for this cluster and are not modelled here.

| Element | Words of the slice (Absatz 1) | Kind |
|---|---|---|
| `collection_in_scope` (E1, trigger) | „Gemeinnützige Sammlungen im Sinne des § 17 Absatz 2 Satz 1 Nummer 3 und gewerbliche Sammlungen im Sinne des § 17 Absatz 2 Satz 1 Nummer 4“ | BOOL |
| `filed_by_carrier` (E2) | „durch ihren Träger“ | BOOL |
| `filed_with_competent_authority` (E3) | „der zuständigen Behörde“ | BOOL |
| `filed_three_months_before_start` (E4) | „spätestens drei Monate vor ihrer beabsichtigten Aufnahme“ | BOOL |

The period „drei Monate“ is a period in months and is therefore modelled as a BOOL condition (E4), not as an integer. No integer element is needed for this subsection.

### Verdict rule

- **`Silent`:** E1 is false. The collection is neither a gemeinnützige nor a gewerbliche Sammlung in the sense of § 17 Absatz 2 Satz 1 Nummer 3 or 4, so § 18 Absatz 1 is not engaged.
- **`Holds`:** E1 to E4 all hold. The notification duty of § 18 Absatz 1 Satz 1 is satisfied as to form, addressee, filer and timing.
- **`Negated`:** E1 holds, but at least one of E2 to E4 fails.

The verdict states whether the conditions of the stated subsection are met. It does not state any legal consequence.

### Verified witnesses

`core.lean`:
- `silent_witness`, `negated_witness` (notification not made by the carrier), `holds_witness`.
- `boundary_witness`: the same in-scope notification is Holds with timing satisfied and Negated when the timing condition E4 is false (4 of 4 versus 3 of 4 conditions).
- `holds_requires_all_elements` and `silent_requires_no_collection` as structural lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

### Opposing seats

`seats/behoerde.json` (competent authority, receiving the notification) and `seats/traeger.json` (carrier of the collection, notifying party) map the same four core fields. The E1 question covers both statutory alternatives, Nummer 3 and Nummer 4.

### Scope limits

- Out of scope: § 18 Absatz 2 and 3 (lists of documents to be attached), Absatz 4 (two-month statement period for the Entsorgungsträger), Absatz 5 (conditions, time limits, prohibition), Absatz 6 (minimum period, Ersatzanspruch, Sicherheitsleistung), Absatz 7 (Vertrauensschutz) and Absatz 8.
- The facts behind § 17 Absatz 2 (the referenced collection categories) are taken as Boolean inputs and are not modelled here.
- Recognized doctrinal splits are not recorded in `registers/forks.json` for this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
