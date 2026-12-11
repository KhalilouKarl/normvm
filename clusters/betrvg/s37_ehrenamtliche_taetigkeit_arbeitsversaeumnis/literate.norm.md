# BetrVG § 37 — Ehrenamtliche Tätigkeit, Arbeitsversäumnis

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 37, 66505, 70574, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>(1) Die Mitglieder des Betriebsrats führen ihr Amt unentgeltlich als Ehrenamt.</P><P>(2) Mitglieder des Betriebsrats sind von ihrer beruflichen Tätigkeit ohne Minderung des Arbeitsentgelts zu befreien, wenn und soweit es nach Umfang und Art des Betriebs zur ordnungsgemäßen Durchführung ihrer Aufgaben erforderlich ist.</P><P>(3) Zum Ausgleich für Betriebsratstätigkeit, die aus betriebsbedingten Gründen außerhalb der Arbeitszeit durchzuführen ist, hat das Betriebsratsmitglied Anspruch auf entsprechende Arbeitsbefreiung unter Fortzahlung des Arbeitsentgelts. Betriebsbedingte Gründe liegen auch vor, wenn die Betriebsratstätigkeit wegen der unterschiedlichen Arbeitszeiten der Betriebsratsmitglieder nicht innerhalb der persönlichen Arbeitszeit erfolgen kann. Die Arbeitsbefreiung ist vor Ablauf eines Monats zu gewähren; ist dies aus betriebsbedingten Gründen nicht möglich, so ist die aufgewendete Zeit wie Mehrarbeit zu vergüten.</P><P>(4) Das Arbeitsentgelt von Mitgliedern des Betriebsrats darf einschließlich eines Zeitraums von einem Jahr nach Beendigung der Amtszeit nicht geringer bemessen werden als das Arbeitsentgelt vergleichbarer Arbeitnehmer mit betriebsüblicher beruflicher Entwicklung. Dies gilt auch für allgemeine Zuwendungen des Arbeitgebers. Zur Bestimmung der vergleichbaren Arbeitnehmer nach Satz 1 ist auf den Zeitpunkt der Übernahme des Betriebsratsamtes abzustellen, soweit nicht ein sachlicher Grund für eine spätere Neubestimmung vorliegt. Arbeitgeber und Betriebsrat können in einer Betriebsvereinbarung ein Verfahren zur Festlegung vergleichbarer Arbeitnehmer regeln. Die Konkretisierung der Vergleichbarkeit in einer solchen Betriebsvereinbarung kann nur auf grobe Fehlerhaftigkeit überprüft werden; Gleiches gilt für die Festlegung der Vergleichspersonen, soweit sie einvernehmlich zwischen Arbeitgeber und Betriebsrat erfolgt und in Textform dokumentiert ist.</P><P>(5) Soweit nicht zwingende betriebliche Notwendigkeiten entgegenstehen, dürfen Mitglieder des Betriebsrats einschließlich eines Zeitraums von einem Jahr nach Beendigung der Amtszeit nur mit Tätigkeiten beschäftigt werden, die den Tätigkeiten der in Absatz 4 genannten Arbeitnehmer gleichwertig sind.</P><P>(6) Die Absätze 2 und 3 gelten entsprechend für die Teilnahme an Schulungs- und Bildungsveranstaltungen, soweit diese Kenntnisse vermitteln, die für die Arbeit des Betriebsrats erforderlich sind. Betriebsbedingte Gründe im Sinne des Absatzes 3 liegen auch vor, wenn wegen Besonderheiten der betrieblichen Arbeitszeitgestaltung die Schulung des Betriebsratsmitglieds außerhalb seiner Arbeitszeit erfolgt; in diesem Fall ist der Umfang des Ausgleichsanspruchs unter Einbeziehung der Arbeitsbefreiung nach Absatz 2 pro Schulungstag begrenzt auf die Arbeitszeit eines vollzeitbeschäftigten Arbeitnehmers. Der Betriebsrat hat bei der Festlegung der zeitlichen Lage der Teilnahme an Schulungs- und Bildungsveranstaltungen die betrieblichen Notwendigkeiten zu berücksichtigen. Er hat dem Arbeitgeber die Teilnahme und die zeitliche Lage der Schulungs- und Bildungsveranstaltungen rechtzeitig bekannt zu geben. Hält der Arbeitgeber die betrieblichen Notwendigkeiten für nicht ausreichend berücksichtigt, so kann er die Einigungsstelle anrufen. Der Spruch der Einigungsstelle ersetzt die Einigung zwischen Arbeitgeber und Betriebsrat.</P><P>(7) Unbeschadet der Vorschrift des Absatzes 6 hat jedes Mitglied des Betriebsrats während seiner regelmäßigen Amtszeit Anspruch auf bezahlte Freistellung für insgesamt drei Wochen zur Teilnahme an Schulungs- und Bildungsveranstaltungen, die von der zuständigen obersten Arbeitsbehörde des Landes nach Beratung mit den Spitzenorganisationen der Gewerkschaften und der Arbeitgeberverbände als geeignet anerkannt sind. Der Anspruch nach Satz 1 erhöht sich für Arbeitnehmer, die erstmals das Amt eines Betriebsratsmitglieds übernehmen und auch nicht zuvor Jugend- und Auszubildendenvertreter waren, auf vier Wochen. Absatz 6 Satz 2 bis 6 findet Anwendung.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 37 Abs. 3 Satz 1 und 2** (Arbeitsbefreiung zum Ausgleich für Betriebsratstätigkeit außerhalb der Arbeitszeit). The other subsections (Abs. 1, 2, 4, 5, 6 and 7) are out of scope for this cluster.

### Element mapping

| Element id | Kind | Statutory words (verbatim from the slice) | Role |
|---|---|---|---|
| `br_taetigkeit` | BOOL | "Betriebsratstätigkeit, die ... durchzuführen ist" (Abs. 3 Satz 1) | trigger |
| `ausserhalb_arbeitszeit` | BOOL | "außerhalb der Arbeitszeit" (Abs. 3 Satz 1) | condition |
| `betriebsbedingte_gruende` | BOOL | "aus betriebsbedingten Gründen" (Abs. 3 Satz 1); "Betriebsbedingte Gründe liegen auch vor, wenn ... nicht innerhalb der persönlichen Arbeitszeit erfolgen kann" (Abs. 3 Satz 2) | condition |

Element 3 combines the two alternatives of Satz 1 and Satz 2 into one Boolean, because Satz 2 states when operational grounds are present. Both alternatives appear in the seat questions.

The consequence "Anspruch auf entsprechende Arbeitsbefreiung unter Fortzahlung des Arbeitsentgelts" is not an element. It is the outcome that `Holds` expresses.

### Verdict rule

- **`Silent`:** `br_taetigkeit` is false. § 37 Abs. 3 is not engaged.
- **`Holds`:** `br_taetigkeit`, `ausserhalb_arbeitszeit` and `betriebsbedingte_gruende` all hold.
- **`Negated`:** `br_taetigkeit` holds, but `ausserhalb_arbeitszeit` or `betriebsbedingte_gruende` fails.

No element is an integer. Abs. 3 states no amount, count or day period that the conditions depend on. The period "vor Ablauf eines Monats" is a duty in the second sentence, not a condition of the claim, so it is out of scope.

### Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same situation with only `ausserhalb_arbeitszeit` flipped, Holds versus Negated.
- `holds_requires_all_elements` and `silent_requires_no_activity` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

### Test vectors

`tests/mirror_cases.json` holds six distinct vectors. Three are single-element flips from the Holds vector: `BETRVG37-C2` (outside-hours flipped), `BETRVG37-C3` (operational grounds flipped) and `BETRVG37-C4` (trigger flipped, Silent).

### Scope and limits

- Abs. 1 (unentgeltliches Ehrenamt), Abs. 2 (Befreiung ohne Minderung des Arbeitsentgelts), Abs. 4 (Entgeltschutz), Abs. 5 (Tätigkeitsschutz), Abs. 6 (Schulungsveranstaltungen) and Abs. 7 (dreiwöchige bzw. vierwöchige Freistellung) are out of scope.
- The consequences in Abs. 3 Satz 3 ("vor Ablauf eines Monats zu gewähren"; Vergütung "wie Mehrarbeit") are not modelled.
- Seats are neutral questions about the same three conditions. They do not decide any fact.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
