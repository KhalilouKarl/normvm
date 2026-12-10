# Cross-Code Bridge: InsO § 15b × StGB § 266a × AO § 69

Formal verification of the statutory double bind created by the SanInsFoG (2021) transition from `§ 64 GmbHG a.F.` to `§ 15b InsO`: while `§ 15b Abs. 8 InsO` explicitly shields timely-filing managers from tax liability under `§§ 34, 69 AO`, it omits employee social-security contributions (`§ 266a Abs. 1 StGB`).

## Official Statutory Texts (`§ 5 UrhG`)

### § 15a Abs. 1 InsO — Filing Duty & 21-Day / 42-Day Ceilings
<!-- @ref(inso, § 15a Abs. 1, 39856, 40639, 0d9d8900a42f7a597979a82f32652bf8ffb6f2c5c52ad03c0f3c75ac8582e9e7) -->
```xml-slice
<P>(1) Wird eine juristische Person zahlungsunfähig oder überschuldet, haben die Mitglieder des Vertretungsorgans oder die Abwickler ohne schuldhaftes Zögern einen Eröffnungsantrag zu stellen. Der Antrag ist spätestens drei Wochen nach Eintritt der Zahlungsunfähigkeit und sechs Wochen nach Eintritt der Überschuldung zu stellen. Das Gleiche gilt für die organschaftlichen Vertreter der zur Vertretung der Gesellschaft ermächtigten Gesellschafter oder die Abwickler bei einer rechtsfähigen Personengesellschaft, bei der kein persönlich haftender Gesellschafter eine natürliche Person ist; dies gilt nicht, wenn zu den persönlich haftenden Gesellschaftern eine andere Gesellschaft gehört, bei der ein persönlich haftender Gesellschafter eine natürliche Person ist.</P>
```

### § 15b Abs. 1 InsO — General Payment Prohibition Post-Illiquidity
<!-- @ref(inso, § 15b Abs. 1, 42615, 43016, 0d9d8900a42f7a597979a82f32652bf8ffb6f2c5c52ad03c0f3c75ac8582e9e7) -->
```xml-slice
<P>(1) Die nach § 15a Absatz 1 Satz 1 antragspflichtigen Mitglieder des Vertretungsorgans und Abwickler einer juristischen Person dürfen nach dem Eintritt der Zahlungsunfähigkeit oder der Überschuldung der juristischen Person keine Zahlungen mehr für diese vornehmen. Dies gilt nicht für Zahlungen, die mit der Sorgfalt eines ordentlichen und gewissenhaften Geschäftsleiters vereinbar sind.</P>
```

### § 15b Abs. 8 InsO — Tax Privilege & Statutory Omission of § 266a StGB
<!-- @ref(inso, § 15b Abs. 8, 46047, 46889, 0d9d8900a42f7a597979a82f32652bf8ffb6f2c5c52ad03c0f3c75ac8582e9e7) -->
```xml-slice
<P>(8) Eine Verletzung steuerrechtlicher Zahlungspflichten liegt nicht vor, wenn zwischen dem Eintritt der Zahlungsunfähigkeit nach § 17 oder der Überschuldung nach § 19 und der Entscheidung des Insolvenzgerichts über den Insolvenzantrag Ansprüche aus dem Steuerschuldverhältnis nicht oder nicht rechtzeitig erfüllt werden, sofern die Antragspflichtigen ihren Verpflichtungen nach § 15a nachkommen. Wird entgegen der Verpflichtung nach § 15a ein Insolvenzantrag verspätet gestellt, gilt dies nur für die nach Bestellung eines vorläufigen Insolvenzverwalters oder Anordnung der vorläufigen Eigenverwaltung fällig werdenden Ansprüche aus dem Steuerschuldverhältnis. Wird das Insolvenzverfahren nicht eröffnet und ist dies auf eine Pflichtverletzung der Antragspflichtigen zurückzuführen, gelten die Sätze 1 und 2 nicht.</P>
```

### § 266a Abs. 1, 6 StGB — Withholding of Social-Security Contributions & Contrary-to-Duty Cure
<!-- @ref(stgb, § 266a Abs. 1, 679715, 679992, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<P>(1) Wer als Arbeitgeber der Einzugsstelle Beiträge des Arbeitnehmers zur Sozialversicherung einschließlich der Arbeitsförderung, unabhängig davon, ob Arbeitsentgelt gezahlt wird, vorenthält, wird mit Freiheitsstrafe bis zu fünf Jahren oder mit Geldstrafe bestraft.</P>
```
<!-- @ref(stgb, § 266a Abs. 6, 682668, 683485, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<P>(6) In den Fällen der Absätze 1 und 2 kann das Gericht von einer Bestrafung nach dieser Vorschrift absehen, wenn der Arbeitgeber spätestens im Zeitpunkt der Fälligkeit oder unverzüglich danach der Einzugsstelle schriftlich <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Höhe der vorenthaltenen Beiträge mitteilt und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">darlegt, warum die fristgemäße Zahlung nicht möglich ist, obwohl er sich darum ernsthaft bemüht hat.</LA></DD></DL>Liegen die Voraussetzungen des Satzes 1 vor und werden die Beiträge dann nachträglich innerhalb der von der Einzugsstelle bestimmten angemessenen Frist entrichtet, wird der Täter insoweit nicht bestraft. In den Fällen des Absatzes 3 gelten die Sätze 1 und 2 entsprechend.</P>
```

### § 69 AO — Statutory Representative Fiscal Liability
<!-- @ref(ao_1977, § 69, 272983, 273448, 01215acde0a41fa75fe49924f03ef2d69f217f69e699f48668562076d0c8c597) -->
```xml-slice
<P>Die in den §§ 34 und 35 bezeichneten Personen haften, soweit Ansprüche aus dem Steuerschuldverhältnis (§ 37) infolge vorsätzlicher oder grob fahrlässiger Verletzung der ihnen auferlegten Pflichten nicht oder nicht rechtzeitig festgesetzt oder erfüllt oder soweit infolgedessen Steuervergütungen oder Steuererstattungen ohne rechtlichen Grund gezahlt werden. Die Haftung umfasst auch die infolge der Pflichtverletzung zu zahlenden Säumniszuschläge.</P>
```

## Three-Valued Verdict & Verified Witnesses
- **`Holds`:** Timely § 15a petition + provisional administrator consent (§ 15b(2) S. 3) + written self-disclosure (§ 266a(6) StGB) establishes universal safety across all 32 doctrinal/burden worlds (`FORK-C1-0..4`).
- **`Negated`:** Post-deadline unfiled continuation or unshielded payment breaches `§ 15b Abs. 1 InsO` / triggers `§ 266a StGB` across contradictory corners.
- **`Silent`:** Outside insolvency (`< 10%` short-term payment delay and positive going-concern asset coverage), `§ 15b InsO` payment prohibitions are silent.

> **Verification Notice (`§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB`):** Scientific *research artifact* providing **no legal or tax advice** and creating no confidentiality obligation under `§ 203 StGB`. Verbatim statutory slices quoted under `§ 5 UrhG`.
