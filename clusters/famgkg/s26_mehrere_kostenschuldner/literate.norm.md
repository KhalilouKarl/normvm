# FamGKG § 26 — Mehrere Kostenschuldner

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famgkg, § 26, 43324, 45409, 2e8974b9acf3e4e385f40006eedf66e534651a482eab424d85894f6d456c9cd3) -->
```xml-slice
<Content><P>(1) Mehrere Kostenschuldner haften als Gesamtschuldner.</P><P>(2) Soweit ein Kostenschuldner aufgrund von § 24 Nr. 1 oder Nr. 2 (Erstschuldner) haftet, soll die Haftung eines anderen Kostenschuldners nur geltend gemacht werden, wenn eine Zwangsvollstreckung in das bewegliche Vermögen des ersteren erfolglos geblieben ist oder aussichtslos erscheint. Zahlungen des Erstschuldners mindern seine Haftung aufgrund anderer Vorschriften dieses Gesetzes auch dann in voller Höhe, wenn sich seine Haftung nur auf einen Teilbetrag bezieht.</P><P>(3) Soweit einem Kostenschuldner, der aufgrund von § 24 Nr. 1 haftet (Entscheidungsschuldner), Verfahrenskostenhilfe bewilligt worden ist, darf die Haftung eines anderen Kostenschuldners nicht geltend gemacht werden; von diesem bereits erhobene Kosten sind zurückzuzahlen, soweit es sich nicht um eine Zahlung nach § 13 Abs. 1 und 3 des Justizvergütungs- und -entschädigungsgesetzes handelt und die Partei, der die Verfahrenskostenhilfe bewilligt worden ist, der besonderen Vergütung zugestimmt hat. Die Haftung eines anderen Kostenschuldners darf auch nicht geltend gemacht werden, soweit dem Entscheidungsschuldner ein Betrag für die Reise zum Ort einer Verhandlung, Anhörung oder Untersuchung und für die Rückreise gewährt worden ist.</P><P>(4) Absatz 3 ist entsprechend anzuwenden, soweit der Kostenschuldner aufgrund des § 24 Nummer 2 haftet, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>der Kostenschuldner die Kosten in einem vor Gericht abgeschlossenen, gegenüber dem Gericht angenommenen oder in einem gerichtlich gebilligten Vergleich übernommen hat,</LA></DD><DT>2.</DT><DD Font="normal"><LA>der Vergleich einschließlich der Verteilung der Kosten, bei einem gerichtlich gebilligten Vergleich allein die Verteilung der Kosten, von dem Gericht vorgeschlagen worden ist und</LA></DD><DT>3.</DT><DD Font="normal"><LA>das Gericht in seinem Vergleichsvorschlag ausdrücklich festgestellt hat, dass die Kostenregelung der sonst zu erwartenden Kostenentscheidung entspricht.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 26 Abs. 4** (entsprechende Anwendung des Abs. 3 bei einer Haftung nach § 24 Nummer 2, wenn ein Vergleich die Voraussetzungen Nr. 1 bis 3 erfüllt). The other parts are out of scope: § 26 Abs. 1 (Gesamtschuld), § 26 Abs. 2 (Vollstreckungsvorrang und Zahlungen des Erstschuldners), § 26 Abs. 3 (Verfahrenskostenhilfe und Reisebetrag) and the Rückzahlungsanordnung in Abs. 3 Satz 1. The legal consequence (die Anwendung von Abs. 3, d. h. die Haftung eines anderen Kostenschuldners darf nicht geltend gemacht werden) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 4) | Kind | Role |
|---|---|---|---|
| `haftung_nach_24_nr2` | „soweit der Kostenschuldner aufgrund des § 24 Nummer 2 haftet“ | BOOL | `trigger` |
| `kosten_in_gerichtlichem_vergleich_uebernommen` | „der Kostenschuldner die Kosten in einem vor Gericht abgeschlossenen, gegenüber dem Gericht angenommenen oder in einem gerichtlich gebilligten Vergleich übernommen hat“ (Nr. 1) | BOOL | condition in `holds` |
| `vergleich_vom_gericht_vorgeschlagen` | „der Vergleich einschließlich der Verteilung der Kosten, bei einem gerichtlich gebilligten Vergleich allein die Verteilung der Kosten, von dem Gericht vorgeschlagen worden ist“ (Nr. 2) | BOOL | condition in `holds` |
| `kostenregelung_entspricht_kostenentscheidung` | „das Gericht in seinem Vergleichsvorschlag ausdrücklich festgestellt hat, dass die Kostenregelung der sonst zu erwartenden Kostenentscheidung entspricht“ (Nr. 3) | BOOL | condition in `holds` |

The three numbered conditions are joined by „und“ (Nr. 2 and Nr. 3) and the list is introduced by „wenn“, so they are cumulative and all three must hold. The alternatives inside Nr. 1 (vor Gericht abgeschlossen, gegenüber dem Gericht angenommen, gerichtlich gebilligt) and inside Nr. 2 (Vergleich insgesamt, or only the Kostenverteilung in a gerichtlich gebilligter Vergleich) are kept inside one Boolean each. The slice states no number, so no integer element is used.

## Verdict rule

- **`Silent`:** `haftung_nach_24_nr2` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and all three Nr. 1 to 3 conditions are true.
- **`Negated`:** the trigger is true, but at least one of the three conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: C1 Holds; C2 Silent (the trigger flipped from the Holds vector) and C3 Silent (no element); C4 Negated (base case, no settlement takeover); C5, C6 and C7 Negated (isolated flips of Nr. 1, Nr. 2 and Nr. 3 from the Holds vector). The trigger boundary is C2.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `kostenregelung_entspricht_kostenentscheidung` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/gerichtskasse.json` (Gerichtskasse, die die Kosten geltend macht) and `seats/kostenschuldner_nr2.json` (Kostenschuldner nach § 24 Nummer 2) map the same four core fields. The trigger question on each seat names the § 24 Nummer 2 alternative. The Nr. 1 question names all three forms of settlement (vor Gericht abgeschlossen, gegenüber dem Gericht angenommen, gerichtlich gebilligt). The Nr. 2 question names both the full settlement and the court-approved settlement limited to the Kostenverteilung. The Nr. 3 question names the expressly stated correspondence with the expected Kostenentscheidung.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
