# SGG § 84 — Widerspruch: Frist und Form

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 84, 118656, 119749, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Der Widerspruch ist binnen eines Monats, nachdem der Verwaltungsakt dem Beschwerten bekanntgegeben worden ist, schriftlich, in elektronischer Form nach § 36a Absatz 2 des Ersten Buches Sozialgesetzbuch, schriftformersetzend nach § 36a Absatz 2a des Ersten Buches Sozialgesetzbuch und § 9a Absatz 5 des Onlinezugangsgesetzes oder zur Niederschrift bei der Stelle einzureichen, die den Verwaltungsakt erlassen hat. Die Frist beträgt bei Bekanntgabe im Ausland drei Monate.</P><P>(2) Die Frist zur Erhebung des Widerspruchs gilt auch dann als gewahrt, wenn die Widerspruchsschrift bei einer anderen inländischen Behörde oder bei einem Versicherungsträger oder bei einer deutschen Konsularbehörde oder, soweit es sich um die Versicherung von Seeleuten handelt, auch bei einem deutschen Seemannsamt eingegangen ist. Die Widerspruchsschrift ist unverzüglich der zuständigen Behörde oder dem zuständigen Versicherungsträger zuzuleiten, der sie der für die Entscheidung zuständigen Stelle vorzulegen hat. Im übrigen gelten die §§ 66 und 67 entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 84 Abs. 1 Satz 1 and Satz 2** (Frist und Form des Widerspruchs gegen einen Verwaltungsakt). Out of scope: the place of filing „bei der Stelle, die den Verwaltungsakt erlassen hat“ (Abs. 1, not modelled because Abs. 2 accepts filings at other authorities for the period), all of Abs. 2 (Fristwahrung bei anderen Behörden, Versicherungsträgern, Konsularbehörden und Seemannsämtern, Weiterleitung, Verweis auf §§ 66 und 67). The legal consequence (der Widerspruch ist einzureichen) is not an element; `Holds` means that the period and form conditions are met.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `verwaltungsakt_bekanntgegeben` | „nachdem der Verwaltungsakt dem Beschwerten bekanntgegeben worden ist“ | BOOL | `trigger` |
| `innerhalb_der_frist` | „binnen eines Monats“; „Die Frist beträgt bei Bekanntgabe im Ausland drei Monate“ | BOOL | condition in `holds` |
| `form_zulaessig` | „schriftlich, in elektronischer Form nach § 36a Absatz 2 des Ersten Buches Sozialgesetzbuch, schriftformersetzend nach § 36a Absatz 2a des Ersten Buches Sozialgesetzbuch und § 9a Absatz 5 des Onlinezugangsgesetzes oder zur Niederschrift“ | BOOL | condition in `holds` |

The period is stated in months, so no integer element is used (AGENTS rule: months are modelled as Boolean). The one-month period and the three-month period for announcements abroad are combined into the single Boolean `innerhalb_der_frist`. The four admissible forms are combined into the single Boolean `form_zulaessig`.

## Verdict rule

- **`Silent`:** `verwaltungsakt_bekanntgegeben` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `innerhalb_der_frist` and `form_zulaessig` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, one Silent without announcement, one Negated with both conditions failing, one Silent isolated flip of the trigger, and one Negated isolated flip for each of the two conditions.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `innerhalb_der_frist` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/beschwerter.json` (Beschwerter, Widerspruchsführer) and `seats/erlassende_behoerde.json` (erlassende Behörde) map the same three core fields. The form question names every alternative of the form element: schriftlich, elektronische Form (§ 36a Abs. 2 SGB I), schriftformersetzende Form (§ 36a Abs. 2a SGB I, § 9a Abs. 5 OZG) and zur Niederschrift. The period question names both alternatives: one month, and three months for an announcement abroad.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
