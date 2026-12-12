# SGG § 102 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 102, 139467, 140251, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Der Kläger kann die Klage bis zur Rechtskraft des Urteils zurücknehmen. Die Klagerücknahme erledigt den Rechtsstreit in der Hauptsache.</P><P>(2) Die Klage gilt als zurückgenommen, wenn der Kläger das Verfahren trotz Aufforderung des Gerichts länger als drei Monate nicht betreibt. Absatz 1 gilt entsprechend. Der Kläger ist in der Aufforderung auf die sich aus Satz 1 und gegebenenfalls aus § 197a Abs. 1 Satz 1 in Verbindung mit § 155 Abs. 2 der Verwaltungsgerichtsordnung ergebenden Rechtsfolgen hinzuweisen.</P><P>(3) Ist die Klage zurückgenommen oder gilt sie als zurückgenommen, so stellt das Gericht das Verfahren auf Antrag durch Beschluss ein und entscheidet über Kosten, soweit diese entstanden sind. Der Beschluss ist unanfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 102 Abs. 2 Satz 1** (fiktive Klagerücknahme: „Die Klage gilt als zurückgenommen, wenn der Kläger das Verfahren trotz Aufforderung des Gerichts länger als drei Monate nicht betreibt.“). Out of scope: § 102 Abs. 1 (Klagerücknahme bis zur Rechtskraft), § 102 Abs. 2 Satz 2 (Verweis auf Abs. 1), § 102 Abs. 2 Satz 3 (Hinweispflicht in der Aufforderung) and § 102 Abs. 3 (Einstellungsbeschluss und Kosten). The legal consequence („gilt als zurückgenommen“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `verfahren_nicht_betrieben` | „der Kläger das Verfahren … nicht betreibt“ | BOOL | `trigger` |
| `trotz_aufforderung_des_gerichts` | „trotz Aufforderung des Gerichts“ | BOOL | condition in `holds` |
| `laenger_als_drei_monate` | „länger als drei Monate“ (period runs from the court's „Aufforderung“; total inactivity before the request does not count) | BOOL | condition in `holds` |

The period is stated in months, so per the protocol it is modelled as one Boolean element (`laenger_als_drei_monate`), not as an integer. No integer element is used.

## Verdict rule

- **`Silent`:** `verfahren_nicht_betrieben` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `trotz_aufforderung_des_gerichts` and `laenger_als_drei_monate` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Negated base cases, one Silent case, and the isolated flips of the Holds vector (one Silent flip for the trigger, two Negated flips for the conditions).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `laenger_als_drei_monate` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/party_a.json` (Kläger) and `seats/party_b.json` (Beklagter) map the same three core fields. The trigger question on the Kläger seat asks about the non-pursuit of the proceedings; the Beklagter seat asks the same as a question about the plaintiff. The court-request question names both the „Aufforderung des Gerichts“ and the continued non-pursuit after it.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
