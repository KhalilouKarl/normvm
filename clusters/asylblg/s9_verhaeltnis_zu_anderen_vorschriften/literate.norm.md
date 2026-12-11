# AsylbLG § 9 — Verhältnis zu anderen Vorschriften

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(asylblg, § 9, 50282, 52709, 942669b883762001bc835d73d8c2b07430f0bb70ea13d9156dab9f6a2463b1e3) -->
```xml-slice
<Content><P>(1) Leistungsberechtigte erhalten keine Leistungen nach dem Zwölften Buch Sozialgesetzbuch oder vergleichbaren Landesgesetzen.</P><P>(2) Leistungen anderer, besonders Unterhaltspflichtiger, der Träger von Sozialleistungen oder der Länder im Rahmen ihrer Pflicht nach § 44 Abs. 1 des Asylgesetzes werden durch dieses Gesetz nicht berührt.</P><P>(3) Die §§ 60 bis 67 des Ersten Buches Sozialgesetzbuch über die Mitwirkung des Leistungsberechtigten sind entsprechend anzuwenden. Als Mitwirkung im Sinne des § 60 Absatz 1 des Ersten Buches Sozialgesetzbuch gilt auch, dass Personen, die Leistungen nach diesem Gesetz als Leistungsberechtigte nach § 1 Absatz 1 Nummer 1, 2, 4, 5 oder 7 beantragen oder beziehen, auf Verlangen der zuständigen Leistungsbehörde die Abnahme ihrer Fingerabdrücke zu dulden haben, wenn dies nach § 11 Absatz 3a zur Prüfung ihrer Identität erforderlich ist.</P><P>(4) Folgende Bestimmungen des Zehnten Buches Sozialgesetzbuch sind entsprechend anzuwenden: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die §§ 44 bis 50 über die Rücknahme, den Widerruf und die Aufhebung eines Verwaltungsakts sowie über die Erstattung zu Unrecht erbrachter Leistungen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der § 99 über die Auskunftspflicht von Angehörigen, Unterhaltspflichtigen oder sonstigen Personen und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die §§ 102 bis 114 über Erstattungsansprüche der Leistungsträger untereinander.</LA></DD></DL>§ 44 des Zehnten Buches Sozialgesetzbuch gilt jedoch nur mit der Maßgabe, dass <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">rechtswidrige nicht begünstigende Verwaltungsakte nach den Absätzen 1 und 2 nicht später als vier Jahre nach Ablauf des Jahres, in dem der Verwaltungsakt bekanntgegeben wurde, zurückzunehmen sind; ausreichend ist, wenn die Rücknahme innerhalb dieses Zeitraums beantragt wird,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">anstelle des Zeitraums von vier Jahren nach Absatz 4 Satz 1 ein Zeitraum von einem Jahr tritt.</LA></DD></DL></P><P>(5) Die §§ 117 und 118 des Zwölften Buches Sozialgesetzbuch sowie die auf Grund des § 120 Abs. 1 des Zwölften Buches Sozialgesetzbuch oder des § 117 des Bundessozialhilfegesetzes erlassenen Rechtsverordnungen sind entsprechend anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 9 Abs. 3 Satz 2** (Als Mitwirkung gilt auch die Pflicht von Personen, die Leistungen als Leistungsberechtigte nach § 1 Abs. 1 Nr. 1, 2, 4, 5 oder 7 beantragen oder beziehen, auf Verlangen der zuständigen Leistungsbehörde die Abnahme ihrer Fingerabdrücke zu dulden, wenn dies nach § 11 Abs. 3a zur Prüfung ihrer Identität erforderlich ist). The other parts are out of scope: § 9 Abs. 1 (Leistungsausschluss nach dem Zwölften Buch SGB), § 9 Abs. 2 (Nichtberührung von Leistungen anderer Träger), the first sentence of Abs. 3 (Verweis auf §§ 60 bis 67 SGB I), § 9 Abs. 4 (Verweis auf §§ 44 bis 50, 99, 102 bis 114 SGB X and the Maßgabe for § 44 SGB X) and § 9 Abs. 5 (Verweis auf §§ 117, 118 SGB XII). The legal consequence of Satz 2 (die Pflicht, die Abnahme der Fingerabdrücke zu dulden) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 3 Satz 2) | Kind | Role |
|---|---|---|---|
| `verlangen_leistungsbehoerde` | „auf Verlangen der zuständigen Leistungsbehörde“ | BOOL | `trigger` |
| `leistungsberechtigter_kategorie` | „Personen, die Leistungen nach diesem Gesetz als Leistungsberechtigte nach § 1 Absatz 1 Nummer 1, 2, 4, 5 oder 7 beantragen oder beziehen“ | BOOL | condition in `holds` |
| `identitaetspruefung_erforderlich` | „wenn dies nach § 11 Absatz 3a zur Prüfung ihrer Identität erforderlich ist“ | BOOL | condition in `holds` |

The slice states no number in Abs. 3 Satz 2 (no period, no amount), so no integer element is used. The category is one Boolean element covering all listed alternatives (Nummer 1, 2, 4, 5, 7) and both alternatives „beantragen oder beziehen“.

## Verdict rule

- **`Silent`:** `verlangen_leistungsbehoerde` is false. No demand by the Leistungsbehörde, so the duty is not engaged.
- **`Holds`:** the trigger is true, and `leistungsberechtigter_kategorie` and `identitaetspruefung_erforderlich` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: one Holds, three Negated and three Silent, including one isolated flip per element from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `identitaetspruefung_erforderlich` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/party_a.json` (zuständige Leistungsbehörde) and `seats/party_b.json` (leistungsberechtigte Person) map the same three core fields. The category question on each seat names every alternative: § 1 Abs. 1 Nr. 1, 2, 4, 5 and 7, and both „beantragen“ and „beziehen“. The identity question names § 11 Abs. 3a and „zur Prüfung ihrer Identität“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
