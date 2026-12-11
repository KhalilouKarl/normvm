# ZPO § 114 — Voraussetzungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 114, 240902, 241689, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Eine Partei, die nach ihren persönlichen und wirtschaftlichen Verhältnissen die Kosten der Prozessführung nicht, nur zum Teil oder nur in Raten aufbringen kann, erhält auf Antrag Prozesskostenhilfe, wenn die beabsichtigte Rechtsverfolgung oder Rechtsverteidigung hinreichende Aussicht auf Erfolg bietet und nicht mutwillig erscheint. Für die grenzüberschreitende Prozesskostenhilfe innerhalb der Europäischen Union gelten ergänzend die §§ 1076 bis 1078.</P><P>(2) Mutwillig ist die Rechtsverfolgung oder Rechtsverteidigung, wenn eine Partei, die keine Prozesskostenhilfe beansprucht, bei verständiger Würdigung aller Umstände von der Rechtsverfolgung oder Rechtsverteidigung absehen würde, obwohl eine hinreichende Aussicht auf Erfolg besteht.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 114 Abs. 1 Satz 1** (the operative rule). Abs. 1 Satz 2 (cross-border Prozesskostenhilfe within the EU, §§ 1076 bis 1078) and Abs. 2 (definition of *mutwillig*) are out of scope. Abs. 2 is not decided here: the element `nicht_mutwillig` takes the outcome as a Boolean input.

| Element id | Kind | Words of the slice (Abs. 1 Satz 1) |
|---|---|---|
| `antrag_gestellt` (E1, trigger) | BOOL | "erhält auf Antrag" |
| `kosten_nicht_aufbringbar` (E2) | BOOL | "nach ihren persönlichen und wirtschaftlichen Verhältnissen die Kosten der Prozessführung nicht, nur zum Teil oder nur in Raten aufbringen kann" |
| `hinreichende_erfolgsaussicht` (E3) | BOOL | "wenn die beabsichtigte Rechtsverfolgung oder Rechtsverteidigung hinreichende Aussicht auf Erfolg bietet" |
| `nicht_mutwillig` (E4) | BOOL | "und nicht mutwillig erscheint" |

No element is an integer: the slice states no number that serves as a threshold for Abs. 1 Satz 1 (the only numbers, in "§§ 1076 bis 1078", are a cross-reference outside the modelled rule). The consequence "erhält ... Prozesskostenhilfe" is not an element.

## Verdict rule

- **`Silent`:** `antrag_gestellt` is false. No application is filed, so § 114 is not engaged. (`trigger`)
- **`Holds`:** `antrag_gestellt` and `kosten_nicht_aufbringbar` and `hinreichende_erfolgsaussicht` and `nicht_mutwillig` all hold (`holds.all`).
- **`Negated`:** `antrag_gestellt` holds but at least one of E2 to E4 fails.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no application filed.
- `negated_witness`: application filed, the applicant can pay the costs (E2 fails), 3 of 4 conditions.
- `holds_witness`: all four conditions hold, 4 of 4.
- `boundary_witness`: 3 versus 4 satisfied conditions; restoring E2 flips `Negated` to `Holds`.
- `holds_requires_all_elements` and `silent_requires_no_application` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json`: seven fixtures covering Holds, Negated (each failing element in turn), and Silent (single-element flip of E1 against the Holds case).

## Opposing seats

`seats/antragsteller.json` (applicant party) and `seats/gegenpartei.json` (opposing party) map the same four core fields to distinct wording. Both use `eval_tatbestand_v1`.

## Scope and limits

- Only Abs. 1 Satz 1 is modelled. Abs. 1 Satz 2 and Abs. 2 are out of scope.
- The element `nicht_mutwillig` is a Boolean input. Its content (Abs. 2) is not modelled.
- The verdict states whether the Abs. 1 conditions are met as entered. It does not decide the merits of any proceeding.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
