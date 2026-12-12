# ZPO § 540 — Inhalt des Berufungsurteils

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 540, 646139, 646875, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Anstelle von Tatbestand und Entscheidungsgründen enthält das Urteil <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Bezugnahme auf die tatsächlichen Feststellungen im angefochtenen Urteil mit Darstellung etwaiger Änderungen oder Ergänzungen,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">eine kurze Begründung für die Abänderung, Aufhebung oder Bestätigung der angefochtenen Entscheidung.</LA></DD> </DL>Wird das Urteil in dem Termin, in dem die mündliche Verhandlung geschlossen worden ist, verkündet, so können die nach Satz 1 erforderlichen Darlegungen auch in das Protokoll aufgenommen werden.</P><P>(2) Die §§ 313a, 313b gelten entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 540 Abs. 1 Satz 1** (the two numbered alternatives Nr. 1 and Nr. 2 in the slice above). Out of scope: Abs. 1 Satz 2 (the option to record the statements in the Protokoll) and Abs. 2 (the cross-reference to §§ 313a, 313b). Those sentences are not modelled and no verdict is computed for them.

| Element id | Words of the slice | Kind | Role | Lean argument |
|---|---|---|---|---|
| `is_berufungsurteil` | `Anstelle von Tatbestand und Entscheidungsgründen enthält das Urteil` | BOOL | trigger | 1st |
| `bezugnahme_feststellungen` | `die Bezugnahme auf die tatsächlichen Feststellungen im angefochtenen Urteil mit Darstellung etwaiger Änderungen oder Ergänzungen,` (Nr. 1) | BOOL | holds condition | 2nd |
| `kurze_begruendung` | `eine kurze Begründung für die Abänderung, Aufhebung oder Bestätigung der angefochtenen Entscheidung.` (Nr. 2) | BOOL | holds condition | 3rd |

No integer element is used: the modelled sentence states no number, amount, period or rate.

## Verdict rule

- `Silent`: `is_berufungsurteil` is false. § 540 Abs. 1 Satz 1 is not engaged.
- `Holds`: `is_berufungsurteil` is true and both `bezugnahme_feststellungen` and `kurze_begruendung` are true.
- `Negated`: `is_berufungsurteil` is true and at least one of the two Nr. 1 / Nr. 2 conditions is false.

The kernel rule is `holds = all(is_berufungsurteil, bezugnahme_feststellungen, kurze_begruendung)` with trigger `is_berufungsurteil`.

## Witnesses

`core.lean`:
- `holds_witness`: all three elements true, verdict `Holds`.
- `negated_witness`: Nr. 2 missing (`kurze_begruendung` false), verdict `Negated`.
- `silent_witness`: no Berufungsurteil, verdict `Silent`.
- `boundary_witness`: the two inputs that differ only in `kurze_begruendung` (true versus false) give `Holds` versus `Negated`.
- `holds_requires_each_element` and `silent_requires_not_engaged`: structural lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Seats and tests

Two opposing seats, `seats/berufungsklaeger.json` and `seats/berufungsbeklagter.json`, map the same three element ids. Each seat question covers every alternative named in its element: `Änderungen oder Ergänzungen` for `bezugnahme_feststellungen` and `Abänderung, Aufhebung oder Bestätigung` for `kurze_begruendung`. `tests/mirror_cases.json` holds six cases: one Holds base vector, one Silent base vector, one Negated vector with both Nr. 1 and Nr. 2 missing, and one isolated flip per element from the Holds vector (Negated for Nr. 1 and Nr. 2, Silent for the trigger).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
