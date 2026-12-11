# GWB § 19 — Verbotenes Verhalten von marktbeherrschenden Unternehmen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(gwb, § 19, 69552, 72060, c197e700268b91dbe191816de80c48f706e419856015be92454aeae6f29fa4cb) -->
```xml-slice
<Content><P>(1) Der Missbrauch einer marktbeherrschenden Stellung durch ein oder mehrere Unternehmen ist verboten.</P><P>(2) Ein Missbrauch liegt insbesondere vor, wenn ein marktbeherrschendes Unternehmen als Anbieter oder Nachfrager einer bestimmten Art von Waren oder gewerblichen Leistungen <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>ein anderes Unternehmen unmittelbar oder mittelbar unbillig behindert oder ohne sachlich gerechtfertigten Grund unmittelbar oder mittelbar anders behandelt als gleichartige Unternehmen;</LA></DD><DT>2.</DT><DD Font="normal"><LA>Entgelte oder sonstige Geschäftsbedingungen fordert, die von denjenigen abweichen, die sich bei wirksamem Wettbewerb mit hoher Wahrscheinlichkeit ergeben würden; hierbei sind insbesondere die Verhaltensweisen von Unternehmen auf vergleichbaren Märkten mit wirksamem Wettbewerb zu berücksichtigen;</LA></DD><DT>3.</DT><DD Font="normal"><LA>ungünstigere Entgelte oder sonstige Geschäftsbedingungen fordert, als sie das marktbeherrschende Unternehmen selbst auf vergleichbaren Märkten von gleichartigen Abnehmern fordert, es sei denn, dass der Unterschied sachlich gerechtfertigt ist;</LA></DD><DT>4.</DT><DD Font="normal"><LA>sich weigert, ein anderes Unternehmen gegen angemessenes Entgelt mit einer solchen Ware oder gewerblichen Leistung zu beliefern, insbesondere ihm Zugang zu Daten, zu Netzen oder anderen Infrastruktureinrichtungen zu gewähren, und die Belieferung oder die Gewährung des Zugangs objektiv notwendig ist, um auf einem vor- oder nachgelagerten Markt tätig zu sein und die Weigerung den wirksamen Wettbewerb auf diesem Markt auszuschalten droht, es sei denn, die Weigerung ist sachlich gerechtfertigt;</LA></DD><DT>5.</DT><DD Font="normal"><LA>andere Unternehmen dazu auffordert, ihm ohne sachlich gerechtfertigten Grund Vorteile zu gewähren; hierbei ist insbesondere zu berücksichtigen, ob die Aufforderung für das andere Unternehmen nachvollziehbar begründet ist und ob der geforderte Vorteil in einem angemessenen Verhältnis zum Grund der Forderung steht.</LA></DD></DL></P><P>(3) Absatz 1 in Verbindung mit Absatz 2 Nummer 1 und Nummer 5 gilt auch für Vereinigungen von miteinander im Wettbewerb stehenden Unternehmen im Sinne der §§ 2, 3 und 28 Absatz 1, § 30 Absatz 2a, 2b und § 31 Absatz 1 Nummer 1, 2 und 4. Absatz 1 in Verbindung mit Absatz 2 Nummer 1 gilt auch für Unternehmen, die Preise nach § 28 Absatz 2 oder § 30 Absatz 1 Satz 1 oder § 31 Absatz 1 Nummer 3 binden.</P></Content>
```

## Modelled subsection

This cluster models **§ 19 Abs. 2 Nr. 3** only: the case in which a market-dominant undertaking demands less favourable fees or business terms than it demands itself on comparable markets from similar customers, unless the difference is objectively justified. Abs. 1, the other numbers of Abs. 2 (Nr. 1, 2, 4, 5), and Abs. 3 are out of scope and are not modelled. Abs. 1 states only the general prohibition and contains no separate condition beyond the word *Missbrauch*, so it does not yield the set of testable conditions this cluster uses.

## Tatbestand → elements

Each element is a condition taken from the slice above. None of them states a legal consequence. `Holds` alone means that the conditions of Abs. 2 Nr. 3 are met.

| Element id | Kind | Slice words (verbatim) | Role |
|---|---|---|---|
| `marktbeherrschend` (E1) | BOOL | "ein marktbeherrschendes Unternehmen als Anbieter oder Nachfrager einer bestimmten Art von Waren oder gewerblichen Leistungen" | trigger |
| `vergleichsentgelte_bestehen` (E2) | BOOL | "selbst auf vergleichbaren Märkten von gleichartigen Abnehmern fordert" | holds |
| `ungunstiger_gefordert` (E3) | BOOL | "ungünstigere Entgelte oder sonstige Geschäftsbedingungen fordert, als sie das marktbeherrschende Unternehmen" | holds |
| `sachlich_gerechtfertigt` (E4) | BOOL | "es sei denn, dass der Unterschied sachlich gerechtfertigt ist" | holds, as `not` |

Mapping notes:
- E1 is the trigger. Without a market-dominant undertaking as supplier or buyer, the norm is not engaged and the verdict is `Silent`.
- E2 is the comparison term. The text compares the demanded terms with the terms the same undertaking demands on comparable markets from similar customers. The element records whether such a comparison set exists.
- E3 is the unfavourable demand. It records whether the terms demanded are less favourable than the comparison set in E2. The slice refers to "Entgelte oder sonstige Geschäftsbedingungen", and the element covers both alternatives.
- E4 is the exception "es sei denn, dass der Unterschied sachlich gerechtfertigt ist". The element is `true` when the difference is objectively justified. `holds` uses `not` on E4.
- The slice states no number, so the cluster has no integer element. No threshold is invented.

## Verdict rule

- **`Silent`:** E1 is false. The norm is not engaged.
- **`Holds`:** E1, E2 and E3 are true and E4 is false (`all` of E1, E2, E3, `not` E4).
- **`Negated`:** E1 is true and at least one of E2, E3 or E4 fails the `Holds` condition.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.GwbS19`):
- `silent_witness`: E1 false, verdict `Silent`.
- `negated_witness`: E1 true, E2 false (no comparison set), verdict `Negated`.
- `holds_witness`: E1, E2, E3 true, E4 false, verdict `Holds`.
- `boundary_witness`: two inputs differing only in E3 (true versus false) yield `Holds` and `Negated`.
- `justification_witness`: two inputs differing only in E4 (false versus true) yield `Holds` and `Negated`.
- `holds_requires_all_elements` and `silent_requires_not_dominant` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

Two seats map the same four core fields: `seats/marktbeherrschendes_unternehmen.json` (the market-dominant undertaking) and `seats/betroffenes_unternehmen.json` (the affected counterparty). `tests/mirror_cases.json` holds six fixtures: `Holds` (C1), `Negated` by an isolated flip of each of E2, E3 and E4 (C2, C3, C5), and `Silent` by an isolated flip of E1 (C4), plus the all-false `Silent` fixture (C6).

## Scope and limits

- Only Abs. 2 Nr. 3 is modelled. The other provisions named above are out of scope.
- The text uses the term *marktbeherrschend* without a definition in the slice. E1 records the fact that the undertaking is market-dominant as a Boolean input. This cluster does not decide how that fact is established.
- The cluster does not model the causal or effect conditions of other provisions, nor any consequence under the GWB.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
