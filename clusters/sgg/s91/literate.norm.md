# SGG § 91 — Fristwahrung bei Eingang an anderer Stelle

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 91, 132176, 132731, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Die Frist für die Erhebung der Klage gilt auch dann als gewahrt, wenn die Klageschrift innerhalb der Frist statt bei dem zuständigen Gericht der Sozialgerichtsbarkeit bei einer anderen inländischen Behörde oder bei einem Versicherungsträger oder bei einer deutschen Konsularbehörde oder, soweit es sich um die Versicherung von Seeleuten handelt, auch bei einem deutschen Seemannsamt im Ausland eingegangen ist.</P><P>(2) Die Klageschrift ist unverzüglich an das zuständige Gericht der Sozialgerichtsbarkeit abzugeben.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 91 Abs. 1** (Frist für die Erhebung der Klage gilt als gewahrt, wenn die Klageschrift innerhalb der Frist statt bei dem zuständigen Gericht bei einer in Abs. 1 genannten Stelle eingegangen ist). Out of scope: **§ 91 Abs. 2** (unverzügliche Abgabe der Klageschrift an das zuständige Gericht). The legal consequence („gilt auch dann als gewahrt“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `klageschrift_statt_gericht` | „wenn die Klageschrift … statt bei dem zuständigen Gericht der Sozialgerichtsbarkeit … eingegangen ist“ | BOOL | `trigger` (and condition in `holds`) |
| `eingang_bei_genannter_stelle` | „bei einer anderen inländischen Behörde oder bei einem Versicherungsträger oder bei einer deutschen Konsularbehörde oder, soweit es sich um die Versicherung von Seeleuten handelt, auch bei einem deutschen Seemannsamt im Ausland“ | BOOL | condition in `holds` |
| `innerhalb_der_frist` | „innerhalb der Frist“ | BOOL | condition in `holds` |

The slice states no number, so no integer element is used.

## Verdict rule

- **`Silent`:** `klageschrift_statt_gericht` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `eingang_bei_genannter_stelle` and `innerhalb_der_frist` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, one Silent with no alternative filing, one Negated base case, and one isolated flip per element from the Holds vector (trigger flip gives Silent, the other two give Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `innerhalb_der_frist` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter) map the same three core fields. The filing-body question on each seat names every alternative of the element: andere inländische Behörde, Versicherungsträger, deutsche Konsularbehörde, and deutsches Seemannsamt im Ausland (soweit Versicherung von Seeleuten).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
