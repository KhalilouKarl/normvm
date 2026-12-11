# KSchG § 23 — Geltungsbereich

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(kschg, § 23, 39684, 41293, e4d9da79504ba8cda7ac849b01fd4e55232223ed2c5e40d982e670cfca3abdb5) -->
```xml-slice
<Content><P>(1) Die Vorschriften des Ersten und Zweiten Abschnitts gelten für Betriebe und Verwaltungen des privaten und des öffentlichen Rechts, vorbehaltlich der Vorschriften des § 24 für die Seeschiffahrts-, Binnenschiffahrts- und Luftverkehrsbetriebe. Die Vorschriften des Ersten Abschnitts gelten mit Ausnahme der §§ 4 bis 7 und des § 13 Abs. 1 Satz 1 und 2 nicht für Betriebe und Verwaltungen, in denen in der Regel fünf oder weniger Arbeitnehmer ausschließlich der zu ihrer Berufsbildung Beschäftigten beschäftigt werden. In Betrieben und Verwaltungen, in denen in der Regel zehn oder weniger Arbeitnehmer ausschließlich der zu ihrer Berufsbildung Beschäftigten beschäftigt werden, gelten die Vorschriften des Ersten Abschnitts mit Ausnahme der §§ 4 bis 7 und des § 13 Abs. 1 Satz 1 und 2 nicht für Arbeitnehmer, deren Arbeitsverhältnis nach dem 31. Dezember 2003 begonnen hat; diese Arbeitnehmer sind bei der Feststellung der Zahl der beschäftigten Arbeitnehmer nach Satz 2 bis zur Beschäftigung von in der Regel zehn Arbeitnehmern nicht zu berücksichtigen. Bei der Feststellung der Zahl der beschäftigten Arbeitnehmer nach den Sätzen 2 und 3 sind teilzeitbeschäftigte Arbeitnehmer mit einer regelmäßigen wöchentlichen Arbeitszeit von nicht mehr als 20 Stunden mit 0,5 und nicht mehr als 30 Stunden mit 0,75 zu berücksichtigen.</P><P>(2) Die Vorschriften des Dritten Abschnitts gelten für Betriebe und Verwaltungen des privaten Rechts sowie für Betriebe, die von einer öffentlichen Verwaltung geführt werden, soweit sie wirtschaftliche Zwecke verfolgen.</P></Content>
```

## Tatbestand → elements

This cluster models **§ 23 Abs. 2 Satz 1** only. The sentence in Abs. 2 is the operative rule of the norm, and it names three conditions. Abs. 1 (Erster und Zweiter Abschnitt, with the Ausnahmen for small undertakings and the § 24 reservation) and the other sentences are out of scope.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `betrieb_or_verwaltung` | BOOL | "Die Vorschriften des Dritten Abschnitts gelten für Betriebe und Verwaltungen" | trigger |
| `privat_or_oeffentlich_gefuehrt` | BOOL | "des privaten Rechts sowie für Betriebe, die von einer öffentlichen Verwaltung geführt werden" | condition |
| `wirtschaftliche_zwecke` | BOOL | "soweit sie wirtschaftliche Zwecke verfolgen" | condition |

- `betrieb_or_verwaltung` is the trigger. When it is false, § 23 Abs. 2 is not engaged and the verdict is `Silent`.
- `privat_or_oeffentlich_gefuehrt` combines the two alternatives named in the slice: an undertaking of private law, or an undertaking run by a public administration. Both alternatives are covered by the seat questions.
- `wirtschaftliche_zwecke` models the word "soweit": the Abschnitt applies to the extent that the undertaking pursues economic purposes.

No element is a legal consequence. The consequence in "Die Vorschriften des Dritten Abschnitts gelten für" is what `Holds` expresses.

Integer elements are not used. The slice of Abs. 2 states no number, so no threshold is modelled.

## Verdict rule

- **Trigger:** `betrieb_or_verwaltung`. If false, the verdict is `Silent`.
- **`Holds`:** `betrieb_or_verwaltung` and `privat_or_oeffentlich_gefuehrt` and `wirtschaftliche_zwecke`, all true.
- **`Negated`:** the trigger holds, but at least one of the two conditions fails.

Lean: `NormVM.Clusters.KschgS23.Export.evalVerdict`, mirrored in `core.lean` as `section23Verdict`.

## Witnesses

`core.lean`:
- `silent_witness`: no Betrieb or Verwaltung (`factsNoEntity`).
- `negated_witness`: an undertaking that does not pursue economic purposes (`factsNoEconomic`).
- `holds_witness`: a private-law undertaking pursuing economic purposes (`factsHolds`).
- `boundary_witness`: `factsHolds` and `factsNoEconomic` differ only in `wirtschaftliche_zwecke`, and the verdict changes from `Holds` to `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_entity` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

- `seats/arbeitgeber.json` asks the employer side whether the organisation is an undertaking or administration, whether it is under private law or run by a public administration, and whether it pursues economic purposes.
- `seats/arbeitnehmer.json` asks the employee side the same three questions about the employer.

Both seats map the same three core fields. `tests/mirror_cases.json` holds six cases: `Holds`, `Negated`, `Silent`, and one isolated boundary case per element (C2 flips `wirtschaftliche_zwecke`, C3 flips `privat_or_oeffentlich_gefuehrt`, C4 flips the trigger), plus C5 and C6 as further distinct input vectors.

## Scope and limits

- Only § 23 Abs. 2 Satz 1 is modelled. Abs. 1 and the other sentences are out of scope.
- The verdict says whether the Abs. 2 scope condition is met on the given facts. It does not decide whether a particular employment relationship is covered by the Dritten Abschnitt, or which of its provisions apply in a given case.
- The concepts "Betrieb", "Verwaltung" and "wirtschaftliche Zwecke" are taken as Boolean inputs. The cluster does not define them.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
