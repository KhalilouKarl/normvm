# EStG § 35b — Steuerermäßigung bei Belastung mit Erbschaftsteuer

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 35b, 783058, 783917, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P><SUP class="Rec">1</SUP>Sind bei der Ermittlung des Einkommens Einkünfte berücksichtigt worden, die im Veranlagungszeitraum oder in den vorangegangenen vier Veranlagungszeiträumen als Erwerb von Todes wegen der Erbschaftsteuer unterlegen haben, so wird auf Antrag die um sonstige Steuerermäßigungen gekürzte tarifliche Einkommensteuer, die auf diese Einkünfte entfällt, um den in Satz 2 bestimmten Prozentsatz ermäßigt. <SUP class="Rec">2</SUP>Der Prozentsatz bestimmt sich nach dem Verhältnis, in dem die festgesetzte Erbschaftsteuer zu dem Betrag steht, der sich ergibt, wenn dem steuerpflichtigen Erwerb (§ 10 Absatz 1 des Erbschaftsteuer- und Schenkungsteuergesetzes) die Freibeträge nach den §§ 16 und 17 und der steuerfreie Betrag nach § 5 des Erbschaftsteuer- und Schenkungsteuergesetzes hinzugerechnet werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 35b Abs. 1 Satz 1** (Ermäßigung der tariflichen Einkommensteuer auf Antrag bei Einkünften, die der Erbschaftsteuer unterlegen haben). Satz 2 (Bestimmung des Prozentsatzes aus dem Verhältnis der festgesetzten Erbschaftsteuer zu einem Betrag) is a measure of the consequence and is not modelled as an element. Abs. 1 is the only subsection in scope; the slice pinned here contains only Abs. 1 Satz 1 and Satz 2.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `einkuenfte_beruecksichtigt` (trigger) | BOOL | `Sind bei der Ermittlung des Einkommens Einkünfte berücksichtigt worden` | `einkuenfteBeruecksichtigt` |
| `erwerb_von_todes_wegen_unterlegen` | BOOL | `im Veranlagungszeitraum oder in den vorangegangenen vier Veranlagungszeiträumen als Erwerb von Todes wegen der Erbschaftsteuer unterlegen haben` | `erwerbVonTodesWegenUnterlegen` |
| `antrag_gestellt` | BOOL | `so wird auf Antrag` | `antragGestellt` |

No element is an integer: the slice states no amount, count or day period. The period of the window (Veranlagungszeitraum and four preceding Veranlagungszeiträume) is a single BOOL fact, not a numeric threshold. The consequence (`wird ... ermäßigt`) is not an input element. `Holds` means that the reduction applies in the sense of Abs. 1 Satz 1.

## Verdict rule

- **`Holds`:** the trigger holds, `erwerb_von_todes_wegen_unterlegen` holds and `antrag_gestellt` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the window condition or the Antrag condition fails.
- **`Silent`:** the trigger fails. No income items were taken into account, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS35b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with the Antrag filed, `Holds`, versus the same facts without the Antrag, `Negated`. Only `antrag_gestellt` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtige_person.json` (Steuerpflichtige Person) and `seats/finanzamt.json` (Finanzamt). The window question in each seat covers both alternatives of the statute (the Veranlagungszeitraum itself and the four preceding Veranlagungszeiträume).

`tests/mirror_cases.json` holds six cases with distinct input vectors: `Holds` (all true), `Negated` (multiple failures), `Silent` (nothing considered), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the window flip and the Antrag flip give `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 35b Abs. 1 Satz 1 are met in the input facts. It does not compute the reduced amount, the percentage of Satz 2, the amount of the tariff or the Erbschaftsteuer, or the procedural handling of an Antrag.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
