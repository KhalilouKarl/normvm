# TierSchG § 10 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tierschg, § 10, 70915, 74081, 97f1c4bf8cf136d3e5646dfa27a911e8d8df0e7dce8729f48e4642db90b93c1c) -->
```xml-slice
<Content><P>(1) Einrichtungen und Betriebe, in denen Wirbeltiere oder Kopffüßer, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die dazu bestimmt sind, in Tierversuchen verwendet zu werden, oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">deren Organe oder Gewebe dazu bestimmt sind, zu wissenschaftlichen Zwecken verwendet zu werden,</LA></DD></DL>gehalten oder verwendet werden, müssen über Tierschutzbeauftragte sowie, soweit dies in einer Rechtsverordnung, die das Bundesministerium im Einvernehmen mit dem Bundesministerium für Bildung und Forschung mit Zustimmung des Bundesrates erlassen hat, bestimmt ist, weitere Personen verfügen, die verpflichtet sind, in besonderem Maße auf den Schutz der Tiere zu achten. Satz 1 gilt auch für Einrichtungen und Betriebe, in denen die dort genannten Tiere gezüchtet oder zum Zwecke der Abgabe an Dritte gehalten werden. Einrichtungen und Betriebe, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">in denen Wirbeltiere nach § 4 Absatz 3 zu wissenschaftlichen Zwecken getötet werden oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">in denen Eingriffe nach § 6 Absatz 1 Satz 2 Nummer 4 vorgenommen werden,</LA></DD></DL>müssen ebenfalls über Tierschutzbeauftragte nach Satz 1 verfügen.</P><P>(2) Die Tierschutzbeauftragten und die weiteren Personen nehmen ihre Aufgaben insbesondere durch Beratung der Einrichtung oder des Betriebes, für die oder für den sie tätig sind, und der dort beschäftigten Personen sowie durch die Abgabe von Stellungnahmen wahr. Das Bundesministerium wird ermächtigt, im Einvernehmen mit dem Bundesministerium für Bildung und Forschung durch Rechtsverordnung mit Zustimmung des Bundesrates das Nähere über die Tierschutzbeauftragten und weiteren Personen zu regeln und dabei Vorschriften über <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">das Verfahren ihrer Bestellung,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">ihre Sachkunde,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">ihre Aufgaben und Verpflichtungen, insbesondere im Hinblick auf die Sicherstellung einer sachkundigen und tiergerechten Haltung, Tötung und Verwendung der Tiere, und</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">innerbetriebliche Maßnahmen und Vorkehrungen zur Sicherstellung einer wirksamen Wahrnehmung der in Nummer 3 genannten Aufgaben und Verpflichtungen</LA></DD></DL>zu erlassen. Dabei kann das Bundesministerium <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bestimmen, dass die Tierschutzbeauftragten und weiteren Personen im Rahmen von Ausschüssen zusammenwirken,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">das Nähere über die Aufgaben und die Zusammensetzung, einschließlich der Leitung, der Ausschüsse nach Nummer 1 regeln und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">vorschreiben, dass über die Tätigkeit der Ausschüsse nach Nummer 1 Aufzeichnungen zu machen, aufzubewahren und der zuständigen Behörde auf Verlangen vorzulegen sind.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 10 Abs. 1 Satz 1** (Pflicht zur Bestellung von Tierschutzbeauftragten für Einrichtungen und Betriebe, in denen Wirbeltiere oder Kopffüßer gehalten oder verwendet werden). The other sentences and subsections are out of scope: Satz 2 (Zucht oder Abgabe an Dritte), Satz 3 (Tötung nach § 4 Abs. 3 oder Eingriffe nach § 6 Abs. 1 Satz 2 Nr. 4), Abs. 2 (Ermächtigung und Aufgaben).

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `facility_holds_or_uses_animals` | BOOL | `Einrichtungen und Betriebe, in denen Wirbeltiere oder Kopffüßer, … gehalten oder verwendet werden` | trigger |
| `animals_designated_for_experiments` | BOOL | `die dazu bestimmt sind, in Tierversuchen verwendet zu werden, oder` (Nr. 1) | holds, alternative |
| `organs_designated_for_scientific_use` | BOOL | `deren Organe oder Gewebe dazu bestimmt sind, zu wissenschaftlichen Zwecken verwendet zu werden,` (Nr. 2) | holds, alternative |

No element is an integer: the slice states no number, period or amount for this rule. The consequence (`müssen über Tierschutzbeauftragte … verfügen`) is not an input element; `Holds` means that the conditions of Satz 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of Nr. 1 or Nr. 2 holds (`holds` = `all` of the trigger and `any` of the two designations).
- **`Negated`:** the trigger holds but neither designation holds.
- **`Silent`:** the trigger fails. No establishment holds or uses the listed animals, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.TierschgS10`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsHolds` (Nr. 1 designation present) versus `factsNegated` (no designation). Only `animals_designated_for_experiments` differs, and the verdict changes from `Holds` to `Negated`.
- `holds_requires_all_elements`: `Holds` forces the trigger and at least one designation.
- `silent_requires_no_facility`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/einrichtungsbetreiber.json` (Einrichtungs- oder Betriebsbetreiber) and `seats/zustaendige_behoerde.json` (Zuständige Behörde). `tests/mirror_cases.json` holds six cases: `Holds` by Nr. 1 alone, `Holds` by Nr. 2 alone, `Holds` with both, `Negated` (no designation), and `Silent` with the trigger absent (two vectors). The isolated trigger flip from the Nr. 1 `Holds` vector is `Silent`. The isolated flip of Nr. 1 from that vector is `Negated`, and the isolated flip of Nr. 2 from the Nr. 2 `Holds` vector gives the same `Negated` vector, which is listed once.

## Scope and limits

The verdict only states whether the conditions of § 10 Abs. 1 Satz 1 are met in the input facts. It does not model the extension to breeding or transfer in Satz 2, the Satz 3 facilities, the content of any Rechtsverordnung under Abs. 2, or the duties of the Tierschutzbeauftragten. Facts are taken as given and are not verified.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
