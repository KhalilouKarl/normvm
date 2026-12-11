# EStG § 21 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 21, 590290, 592228, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Einkünfte aus Vermietung und Verpachtung sind <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Einkünfte aus Vermietung und Verpachtung von unbeweglichem Vermögen, insbesondere von Grundstücken, Gebäuden, Gebäudeteilen, Schiffen, die in ein Schiffsregister eingetragen sind, und Rechten, die den Vorschriften des bürgerlichen Rechts über Grundstücke unterliegen (z. B. Erbbaurecht, Mineralgewinnungsrecht);</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Einkünfte aus Vermietung und Verpachtung von Sachinbegriffen, insbesondere von beweglichem Betriebsvermögen;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Einkünfte aus zeitlich begrenzter Überlassung von Rechten, insbesondere von schriftstellerischen, künstlerischen und gewerblichen Urheberrechten, von gewerblichen Erfahrungen und von Gerechtigkeiten und Gefällen;</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Einkünfte aus der Veräußerung von Miet- und Pachtzinsforderungen, auch dann, wenn die Einkünfte im Veräußerungspreis von Grundstücken enthalten sind und die Miet- oder Pachtzinsen sich auf einen Zeitraum beziehen, in dem der Veräußerer noch Besitzer war.</LA></DD></DL> <SUP class="Rec">2</SUP>§§ 15a und 15b sind sinngemäß anzuwenden.</P><P>(2) <SUP class="Rec">1</SUP>Beträgt das Entgelt für die Überlassung einer Wohnung zu Wohnzwecken weniger als 50 Prozent der ortsüblichen Marktmiete, so ist die Nutzungsüberlassung in einen entgeltlichen und einen unentgeltlichen Teil aufzuteilen. <SUP class="Rec">2</SUP>Beträgt das Entgelt bei auf Dauer angelegter Wohnungsvermietung mindestens 66 Prozent der ortsüblichen Miete, gilt die Wohnungsvermietung als entgeltlich.</P><P>(3) Einkünfte der in den Absätzen 1 und 2 bezeichneten Art sind Einkünften aus anderen Einkunftsarten zuzurechnen, soweit sie zu diesen gehören.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 21 Abs. 2 Satz 1** (Aufteilung der Nutzungsüberlassung). The rule reads `Beträgt das Entgelt für die Überlassung einer Wohnung zu Wohnzwecken weniger als 50 Prozent der ortsüblichen Marktmiete, so ist die Nutzungsüberlassung in einen entgeltlichen und einen unentgeltlichen Teil aufzuteilen.` The consequence (`aufzuteilen`) is not an input element; `Holds` means that the split applies.

Out of scope: Abs. 1 (the list of income types, with the cross-reference to §§ 15a and 15b), Abs. 2 Satz 2 (the 66 percent rule for lasting residential letting, which deems the letting as paid), and Abs. 3 (attribution to other income types). The 66 percent threshold of Satz 2 is a separate rule with its own consequence and is not modelled here.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `wohnung_zu_wohnzwecken` (trigger) | BOOL | `die Überlassung einer Wohnung zu Wohnzwecken` | `wohnungZuWohnzwecken` |
| `entgelt_anteil_bps` | BPS (0 to 1000000) | `Beträgt das Entgelt … weniger als 50 Prozent der ortsüblichen Marktmiete` | `entgeltAnteilBps` |

The threshold `50 Prozent` is stored as `5000` basis points (`lt` against `int 5000`). The rent is expressed as a share of the local market rent in basis points, so the single integer element carries the whole comparison; no amount in euro is an input.

## Verdict rule

- **`Holds`:** the trigger holds and `entgelt_anteil_bps` is below 5000 (rent below 50 percent of the local market rent).
- **`Negated`:** the trigger holds and `entgelt_anteil_bps` is 5000 or more.
- **`Silent`:** the trigger fails. No dwelling is let for residential purposes, so Abs. 2 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS21`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: a rent of 4999 basis points (`Holds`) versus 5000 basis points (`Negated`), with the trigger held fixed.
- `holds_requires_all_elements`: `Holds` forces the trigger and a rent below 5000 basis points.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same two core fields: `seats/behoerde.json` (Finanzbehörde) and `seats/steuerpflichtiger.json` (steuerpflichtige Person als Vermieter). `tests/mirror_cases.json` holds six cases: two `Holds` cases (4999 and 0 basis points), two `Negated` cases (5000 and 6600 basis points), and two `Silent` cases (no residential letting, at 4999 and 0 basis points). The isolated flips are `ESTG21-C5` (trigger flipped from `ESTG21-C1`, giving `Silent`) and `ESTG21-C3` (threshold flipped from `ESTG21-C1`, giving `Negated`).

## Scope and limits

The verdict only states whether the Abs. 2 Satz 1 condition is met in the input facts. It does not establish the market rent (`ortsübliche Marktmiete`), does not determine the split between paid and unpaid use, and does not model the 66 percent rule of Satz 2 or the rules of Abs. 1 and Abs. 3. Rent is expressed in whole basis points, so a rent share between two basis points is not represented.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
