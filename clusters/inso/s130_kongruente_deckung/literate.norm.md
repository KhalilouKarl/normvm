# InsO § 130 — Kongruente Deckung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(inso, § 130, 182212, 183774, 0d9d8900a42f7a597979a82f32652bf8ffb6f2c5c52ad03c0f3c75ac8582e9e7) -->
```xml-slice
<Content><P>(1) Anfechtbar ist eine Rechtshandlung, die einem Insolvenzgläubiger eine Sicherung oder Befriedigung gewährt oder ermöglicht hat, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn sie in den letzten drei Monaten vor dem Antrag auf Eröffnung des Insolvenzverfahrens vorgenommen worden ist, wenn zur Zeit der Handlung der Schuldner zahlungsunfähig war und wenn der Gläubiger zu dieser Zeit die Zahlungsunfähigkeit kannte oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">wenn sie nach dem Eröffnungsantrag vorgenommen worden ist und wenn der Gläubiger zur Zeit der Handlung die Zahlungsunfähigkeit oder den Eröffnungsantrag kannte.</LA></DD> </DL>Dies gilt nicht, soweit die Rechtshandlung auf einer Sicherungsvereinbarung beruht, die die Verpflichtung enthält, eine Finanzsicherheit, eine andere oder eine zusätzliche Finanzsicherheit im Sinne des § 1 Abs. 17 des Kreditwesengesetzes zu bestellen, um das in der Sicherungsvereinbarung festgelegte Verhältnis zwischen dem Wert der gesicherten Verbindlichkeiten und dem Wert der geleisteten Sicherheiten wiederherzustellen (Margensicherheit).</P><P>(2) Der Kenntnis der Zahlungsunfähigkeit oder des Eröffnungsantrags steht die Kenntnis von Umständen gleich, die zwingend auf die Zahlungsunfähigkeit oder den Eröffnungsantrag schließen lassen.</P><P>(3) Gegenüber einer Person, die dem Schuldner zur Zeit der Handlung nahestand (§ 138), wird vermutet, daß sie die Zahlungsunfähigkeit oder den Eröffnungsantrag kannte.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 130 Abs. 1 Satz 1 Nr. 1** only. Abs. 1 Satz 1 Nr. 2 (Handlung nach dem Eröffnungsantrag), the Margensicherheit exception ("Dies gilt nicht, soweit …"), Abs. 2 (Kenntnis von Umständen, die zwingend schließen lassen) and Abs. 3 (Vermutung gegenüber nahestehenden Personen) are out of scope for this cluster.

| Element (id) | Kind | Statutory words in the slice |
|---|---|---|
| `gewaehrt_sicherung_oder_befriedigung` (trigger, E1) | BOOL | "eine Rechtshandlung, die einem Insolvenzgläubiger eine Sicherung oder Befriedigung gewährt oder ermöglicht hat" |
| `in_drei_monaten_vor_antrag` (E2) | BOOL | "wenn sie in den letzten drei Monaten vor dem Antrag auf Eröffnung des Insolvenzverfahrens vorgenommen worden ist" |
| `schuldner_zahlungsunfaehig` (E3) | BOOL | "wenn zur Zeit der Handlung der Schuldner zahlungsunfähig war" |
| `glaeubiger_kannte_zahlungsunfaehigkeit` (E4) | BOOL | "und wenn der Gläubiger zu dieser Zeit die Zahlungsunfähigkeit kannte" |

The period "drei Monate" is a period stated in months, so it is modelled as a BOOL (E2), not as an integer. The consequence word "Anfechtbar ist" is not an element. `Holds` already means that the consequence applies.

Verdict rule (`tatbestand`):
- **Silent:** E1 is false. The norm is not engaged.
- **Holds:** E1 and E2 and E3 and E4 are all true.
- **Negated:** E1 is true and at least one of E2 to E4 is false.

Witnesses in `core.lean`: `silent_witness` (all false), `negated_witness` (E1, E2 and E3 true, E4 false), `holds_witness` (all true), `boundary_witness` (the all-true act with E2 flipped to false changes Holds to Negated). Structural theorems: `holds_requires_all_elements` and `silent_requires_no_grant`. `export.lean` restates the verdict as `evalVerdict` with export holds, negated and silent witnesses.

Opposing seats: `seats/insolvenzverwalter.json` (challenging party) and `seats/glaeubiger.json` (creditor against whom the act is challenged). Both map the same four core fields. The E1 seat questions cover both alternatives of the slice ("gewährt" and "ermöglicht", "Sicherung" and "Befriedigung").

Tests (`tests/mirror_cases.json`): seven distinct input vectors. Base cases are Holds, Negated (E1 only) and Silent (all false). Four further cases flip one element from the Holds vector (flipping E1 gives Silent, flipping E2, E3 or E4 gives Negated).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
