# SGB 11 § 34 — Ruhen der Leistungsansprüche

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgb_11, § 34, 238895, 242021, 3ea35ac49ff03b68a865d16303a7a95995f5e3ade770873f17e9d43496108965) -->
```xml-slice
<Content><P>(1) Der Anspruch auf Leistungen ruht: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">solange sich der Versicherte im Ausland aufhält. Bei vorübergehendem Auslandsaufenthalt von bis zu acht Wochen im Kalenderjahr ist das Pflegegeld nach § 37 oder anteiliges Pflegegeld nach § 38 weiter zu gewähren. Für die Pflegesachleistung gilt dies nur, soweit die Pflegekraft, die ansonsten die Pflegesachleistung erbringt, den Pflegebedürftigen während des Auslandsaufenthaltes begleitet,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">soweit Versicherte Entschädigungsleistungen wegen Pflegebedürftigkeit aus der gesetzlichen Unfallversicherung, nach dem Soldatenentschädigungsgesetz oder aus öffentlichen Kassen auf Grund gesetzlich geregelter Unfallversorgung oder Unfallfürsorge erhalten. Dies gilt auch, wenn vergleichbare Leistungen aus dem Ausland oder von einer zwischenstaatlichen oder überstaatlichen Einrichtung bezogen werden.</LA></DD></DL></P><P>(1a) Der Anspruch auf Pflegegeld nach § 37 oder anteiliges Pflegegeld nach § 38 ruht nicht bei pflegebedürftigen Versicherten, die sich in einem Mitgliedstaat der Europäischen Union, einem Vertragsstaat des Abkommens über den Europäischen Wirtschaftsraum oder der Schweiz aufhalten.</P><P>(2) Der Anspruch auf Leistungen bei häuslicher Pflege ruht darüber hinaus, soweit im Rahmen des Anspruchs auf häusliche Krankenpflege (§ 37 des Fünften Buches) auch Anspruch auf Leistungen besteht, deren Inhalt den Leistungen nach § 36 entspricht, sowie für die Dauer des stationären Aufenthalts in einer Einrichtung im Sinne des § 71 Abs. 4, soweit § 39 nichts Abweichendes bestimmt. Pflegegeld nach § 37 oder anteiliges Pflegegeld nach § 38 ist in den ersten acht Wochen einer vollstationären Krankenhausbehandlung, einer häuslichen Krankenpflege mit Anspruch auf Leistungen, deren Inhalt den Leistungen nach § 36 entspricht, oder einer Aufnahme in Vorsorge- oder Rehabilitationseinrichtungen nach § 107 Absatz 2 des Fünften Buches weiter zu zahlen; bei Pflegebedürftigen, die ihre Pflege durch von ihnen beschäftigte besondere Pflegekräfte sicherstellen und bei denen § 63b Absatz 6 Satz 1 des Zwölften Buches Anwendung findet, wird das Pflegegeld nach § 37 oder anteiliges Pflegegeld nach § 38 auch über die ersten acht Wochen hinaus weiter gezahlt.</P><P>(3) Die Leistungen zur sozialen Sicherung nach den §§ 44 und 44a ruhen nicht <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">für die Dauer der häuslichen Krankenpflege,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">bei vorübergehendem Auslandsaufenthalt des Versicherten von bis zu acht Wochen im Kalenderjahr,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">bei Erholungsurlaub der Pflegeperson von bis zu acht Wochen im Kalenderjahr sowie</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">in den ersten acht Wochen einer vollstationären Krankenhausbehandlung oder einer stationären Leistung zur medizinischen Vorsorge oder Rehabilitation.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 34 Abs. 1 Nr. 2** (Ruhen des Anspruchs auf Leistungen, soweit Versicherte Entschädigungsleistungen wegen Pflegebedürftigkeit aus bestimmten Quellen erhalten, einschließlich des Satzes über vergleichbare Leistungen). Out of scope: § 34 Abs. 1 Nr. 1 (Auslandsaufenthalt und die Ausnahmen dazu), Abs. 1a, Abs. 2 und Abs. 3. The legal consequence „Der Anspruch auf Leistungen ruht“ is not an element; `Holds` means that the consequence of Nr. 2 applies. The extent of the reduction („soweit“) is not modelled as an amount.

| Element id | Words of the slice (Abs. 1 Nr. 2) | Kind | Role |
|---|---|---|---|
| `entschaedigung_pflegebeduerftigkeit_erhalten` | „soweit Versicherte Entschädigungsleistungen wegen Pflegebedürftigkeit“ … „erhalten“ | BOOL | `trigger` and condition in `holds` |
| `quelle_inlaendisch_benannt` | „aus der gesetzlichen Unfallversicherung, nach dem Soldatenentschädigungsgesetz oder aus öffentlichen Kassen auf Grund gesetzlich geregelter Unfallversorgung oder Unfallfürsorge“ | BOOL | alternative inside `any` in `holds` |
| `quelle_vergleichbar_ausland_oder_zwischenstaatlich` | „Dies gilt auch, wenn vergleichbare Leistungen aus dem Ausland oder von einer zwischenstaatlichen oder überstaatlichen Einrichtung bezogen werden.“ | BOOL | alternative inside `any` in `holds` |

The slice states no number in Abs. 1 Nr. 2, so no integer element is used.

## Verdict rule

- **`Silent`:** `entschaedigung_pflegebeduerftigkeit_erhalten` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and at least one of `quelle_inlaendisch_benannt` and `quelle_vergleichbar_ausland_oder_zwischenstaatlich` is true.
- **`Negated`:** the trigger is true, but neither source alternative is true.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases (three Holds, one Negated, three Silent). Each isolated boundary case starts from a Holds vector and flips one element. For the comparable-benefit element, the flip starts from the comparable-only vector, because with both source alternatives true a single flip does not change the verdict.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the domestic-source Holds case, and the same case with only `quelle_inlaendisch_benannt` set to false, which gives Negated.
- `boundary_witness_comparable`: the comparable-only Holds case, and the same case with only the comparable element set to false, which gives Negated.
- `holds_requires_trigger_and_source` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/pflegekasse.json` (Pflegekasse als Leistungsträger) and `seats/versicherte_person.json` (versicherte Person) map the same three core fields. The trigger question on each seat names the compensation for the care need. The source question on each seat names every alternative of Satz 1 (gesetzliche Unfallversicherung, Soldatenentschädigungsgesetz, öffentliche Kassen auf Grund gesetzlich geregelter Unfallversorgung oder Unfallfürsorge), and the comparable-benefit question names both Ausland and zwischenstaatliche oder überstaatliche Einrichtung.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
