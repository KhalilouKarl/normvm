# RVG § 15 — Abgeltungsbereich der Gebühren

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(rvg, § 15, 39162, 41065, be5571d1735031133f154071b08a77ccdb89f3e047330ed057a494dfd128f5d1) -->
```xml-slice
<Content><P>(1) Die Gebühren entgelten, soweit dieses Gesetz nichts anderes bestimmt, die gesamte Tätigkeit des Rechtsanwalts vom Auftrag bis zur Erledigung der Angelegenheit.</P><P>(2) Der Rechtsanwalt kann die Gebühren in derselben Angelegenheit nur einmal fordern.</P><P>(3) Sind für Teile des Gegenstands verschiedene Gebührensätze anzuwenden, entstehen für die Teile gesondert berechnete Gebühren, jedoch nicht mehr als die aus dem Gesamtbetrag der Wertteile nach dem höchsten Gebührensatz berechnete Gebühr.</P><P>(4) Auf bereits entstandene Gebühren ist es, soweit dieses Gesetz nichts anderes bestimmt, ohne Einfluss, wenn sich die Angelegenheit vorzeitig erledigt oder der Auftrag endigt, bevor die Angelegenheit erledigt ist.</P><P>(5) Wird der Rechtsanwalt, nachdem er in einer Angelegenheit tätig geworden ist, beauftragt, in derselben Angelegenheit weiter tätig zu werden, erhält er nicht mehr an Gebühren, als er erhalten würde, wenn er von vornherein hiermit beauftragt worden wäre. Ist der frühere Auftrag seit mehr als zwei Kalenderjahren erledigt, gilt die weitere Tätigkeit als neue Angelegenheit und in diesem Gesetz bestimmte Anrechnungen von Gebühren entfallen. Satz 2 gilt entsprechend, wenn ein Vergleich mehr als zwei Kalenderjahre nach seinem Abschluss angefochten wird oder wenn mehr als zwei Kalenderjahre nach Zustellung eines Beschlusses nach § 26 Absatz 3 Satz 1 des Kapitalanleger-Musterverfahrensgesetzes der Kläger einen Antrag nach § 26 Absatz 4 des Kapitalanleger-Musterverfahrensgesetzes auf Wiedereröffnung des Verfahrens stellt.</P><P>(6) Ist der Rechtsanwalt nur mit einzelnen Handlungen oder mit Tätigkeiten, die nach § 19 zum Rechtszug oder zum Verfahren gehören, beauftragt, erhält er nicht mehr an Gebühren als der mit der gesamten Angelegenheit beauftragte Rechtsanwalt für die gleiche Tätigkeit erhalten würde.</P></Content>
```

## Tatbestand → elements

Formal specification of `RVG § 15 Abs. 4` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`.

**Modelled subsection:** Abs. 4 only. Abs. 1 (Abgeltungsbereich), Abs. 2 (einmalige Forderung), Abs. 3 (verschiedene Gebührensätze), Abs. 5 (weitere Tätigkeit in derselben Angelegenheit, Anrechnung, Kalenderjahre) and Abs. 6 (Einzelhandlungen) are out of scope for this cluster.

Abs. 4 has no numeric threshold in the slice, so all elements are BOOL.

## Element mapping (Abs. 4)

| Element id | Slice words (Abs. 4) | Kind | Role |
|---|---|---|---|
| `fees_already_arisen` | "Auf bereits entstandene Gebühren" | BOOL | trigger (E1) |
| `early_end_or_mandate_end` | "wenn sich die Angelegenheit vorzeitig erledigt oder der Auftrag endigt, bevor die Angelegenheit erledigt ist" | BOOL | condition (E2) |
| `no_contrary_provision` | "soweit dieses Gesetz nichts anderes bestimmt" | BOOL | condition (E3) |

E2 covers both statutory alternatives in one element: (a) die Angelegenheit erledigt sich vorzeitig, and (b) der Auftrag endigt, bevor die Angelegenheit erledigt ist. The seats ask about both alternatives.

The consequence "ohne Einfluss" is not an element. `Holds` means that the consequence applies.

## Verdict rule

- **`Silent`:** `fees_already_arisen` is false. § 15 Abs. 4 is not engaged.
- **`Holds`:** `fees_already_arisen`, `early_end_or_mandate_end` and `no_contrary_provision` all hold.
- **`Negated`:** `fees_already_arisen` holds, but at least one of E2 or E3 fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the normal-end case (`Negated`, 2 of 3 conditions) versus the early-end case (`Holds`, 3 of 3), with the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_fees` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and mirror invariance

Two seats project onto the same three core fields: `seats/rechtsanwalt.json` (Rechtsanwalt) and `seats/mandant.json` (Mandant). `tests/mirror_cases.json` holds six fixtures: the Holds vector, an isolated flip of each element (E2 gives Negated, E3 gives Negated, E1 gives Silent), a further all-false Silent vector, and a Negated vector in which E2 and E3 both fail.

## Scope limits

- Only Abs. 4 is modelled. Its consequence is not an element.
- The Satz "soweit dieses Gesetz nichts anderes bestimmt" is modelled as the single BOOL E3. The other provisions it refers to are not evaluated here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
