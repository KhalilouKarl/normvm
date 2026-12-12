# TzBfG § 18 — Information über unbefristete Arbeitsplätze

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tzbfg, § 18, 32801, 33599, 3bea4321d31330fba7a0dea7ee4d70c85c7ce8b70d881c22fa0def8461b35800) -->
```xml-slice
<Content><P>(1) Der Arbeitgeber hat die befristet beschäftigten Arbeitnehmer über entsprechende unbefristete Arbeitsplätze zu informieren, die besetzt werden sollen. Die Information kann durch allgemeine Bekanntgabe an geeigneter, den Arbeitnehmern zugänglicher Stelle im Betrieb und Unternehmen erfolgen.</P><P>(2) Der Arbeitgeber hat einem Arbeitnehmer, dessen Arbeitsverhältnis länger als sechs Monate bestanden und der ihm in Textform den Wunsch nach einem auf unbestimmte Zeit geschlossenen Arbeitsvertrag angezeigt hat, innerhalb eines Monats nach Zugang der Anzeige eine begründete Antwort in Textform mitzuteilen. Satz 1 gilt nicht, sofern der Arbeitnehmer dem Arbeitgeber diesen Wunsch in den letzten zwölf Monaten vor Zugang der Anzeige bereits einmal angezeigt hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 18 Abs. 2** (Antwort des Arbeitgebers auf den Wunsch eines Arbeitnehmers nach einem unbefristeten Arbeitsvertrag), including the exception in Satz 2. Out of scope: § 18 Abs. 1 (Information über unbefristete Arbeitsplätze). The legal consequence of Satz 1 (der Arbeitgeber hat ... mitzuteilen, innerhalb eines Monats, begründet, in Textform) is not an element; `Holds` means that the consequence applies. The one-month period and the required reasoning are not modelled.

| Element id | Words of the slice (Abs. 2) | Kind | Role |
|---|---|---|---|
| `wunsch_in_textform_angezeigt` | „der ihm in Textform den Wunsch nach einem auf unbestimmte Zeit geschlossenen Arbeitsvertrag angezeigt hat“ | BOOL | `trigger` |
| `arbeitsverhaeltnis_laenger_sechs_monate` | „dessen Arbeitsverhältnis länger als sechs Monate bestanden“ | BOOL | condition in `holds` |
| `vorherige_anzeige_zwoelf_monate` | „Satz 1 gilt nicht, sofern der Arbeitnehmer dem Arbeitgeber diesen Wunsch in den letzten zwölf Monaten vor Zugang der Anzeige bereits einmal angezeigt hat“ | BOOL | exception (negated in `holds`) |

The six-month period is stated in months, so it is a Boolean element and not an integer. The twelve-month exception is likewise a Boolean element. The element is true when the exception of Satz 2 applies.

## Verdict rule

- **`Silent`:** `wunsch_in_textform_angezeigt` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `arbeitsverhaeltnis_laenger_sechs_monate` is true, and `vorherige_anzeige_zwoelf_monate` is false.
- **`Negated`:** the trigger is true, but the six-month condition fails or the Satz 2 exception applies.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Negated base cases, one Negated boundary case with both failing, one Silent base case, and one isolated flip per element from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only the six-month element set to false, which gives Negated.
- `exception_witness`: the Holds case with the Satz 2 element set to true, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/arbeitgeber.json` (Arbeitgeber) and `seats/arbeitnehmer.json` (Arbeitnehmer) map the same three core fields. The trigger question names the Textform of the wish and the open-ended contract. The six-month question names the existing employment relationship. The exception question names the twelve months before receipt of the notice.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
