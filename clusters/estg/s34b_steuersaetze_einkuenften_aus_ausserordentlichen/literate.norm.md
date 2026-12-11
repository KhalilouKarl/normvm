# EStG § 34b — Steuersätze bei Einkünften aus außerordentlichen Holznutzungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 34b, 748340, 751746, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) Außerordentliche Holznutzungen sind <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Holznutzungen, die aus volks- oder staatswirtschaftlichen Gründen erfolgt sind. <SUP class="Rec">2</SUP>Sie liegen nur insoweit vor, als sie durch gesetzlichen oder behördlichen Zwang veranlasst sind;</LA></DD><DT>2.</DT><DD Font="normal"><LA>Holznutzungen infolge höherer Gewalt (Kalamitätsnutzungen). <SUP class="Rec">2</SUP>Sie sind durch Eis-, Schnee-, Windbruch oder Windwurf, Erdbeben, Bergrutsch, Insektenfraß, Brand oder durch Naturereignisse mit vergleichbaren Folgen verursacht. <SUP class="Rec">3</SUP>Hierzu gehören nicht die Schäden, die in der Forstwirtschaft regelmäßig entstehen.</LA></DD></DL></P><P>(2) <SUP class="Rec">1</SUP>Zur Ermittlung der Einkünfte aus außerordentlichen Holznutzungen sind von den Einnahmen sämtlicher Holznutzungen die damit in sachlichem Zusammenhang stehenden Betriebsausgaben abzuziehen. <SUP class="Rec">2</SUP>Das nach Satz 1 ermittelte Ergebnis ist auf die ordentlichen und außerordentlichen Holznutzungsarten aufzuteilen, in dem die außerordentlichen Holznutzungen zur gesamten Holznutzung ins Verhältnis gesetzt wird. <SUP class="Rec">3</SUP>Bei einer Gewinnermittlung durch Betriebsvermögensvergleich sind die im Wirtschaftsjahr veräußerten Holzmengen maßgebend. <SUP class="Rec">4</SUP>Bei einer Gewinnermittlung nach den Grundsätzen des § 4 Absatz 3 ist von den Holzmengen auszugehen, die den im Wirtschaftsjahr zugeflossenen Einnahmen zugrunde liegen. <SUP class="Rec">5</SUP>Die Sätze 1 bis 4 gelten für entnommenes Holz entsprechend.</P><P>(3) Die Einkommensteuer bemisst sich für die Einkünfte aus außerordentlichen Holznutzungen im Sinne des Absatzes 1 <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>nach der Hälfte des durchschnittlichen Steuersatzes, der sich ergäbe, wenn die tarifliche Einkommensteuer nach dem gesamten zu versteuernden Einkommen zuzüglich der dem Progressionsvorbehalt unterliegenden Einkünfte zu bemessen wäre;</LA></DD><DT>2.</DT><DD Font="normal"><LA>nach dem halben Steuersatz der Nummer 1, soweit sie den Nutzungssatz (§ 68 der Einkommensteuer-Durchführungsverordnung) übersteigen.</LA></DD></DL></P><P>(4) Einkünfte aus außerordentlichen Holznutzungen sind nur anzuerkennen, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>das im Wirtschaftsjahr veräußerte oder entnommene Holz mengenmäßig getrennt nach ordentlichen und außerordentlichen Holznutzungen nachgewiesen wird und</LA></DD><DT>2.</DT><DD Font="normal"><LA>Schäden infolge höherer Gewalt unverzüglich nach Feststellung des Schadensfalls der zuständigen Finanzbehörde mitgeteilt und nach der Aufarbeitung mengenmäßig nachgewiesen werden.</LA></DD></DL></P><P>(5) Die Bundesregierung wird ermächtigt, durch Rechtsverordnung mit Zustimmung des Bundesrates <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>die Steuersätze abweichend von Absatz 3 für ein Wirtschaftsjahr aus sachlichen Billigkeitsgründen zu regeln,</LA></DD><DT>2.</DT><DD Font="normal"><LA>die Anwendung des § 4a des Forstschäden-Ausgleichsgesetzes für ein Wirtschaftsjahr aus sachlichen Billigkeitsgründen zu regeln,</LA></DD></DL>wenn besondere Schadensereignisse nach Absatz 1 Nummer 2 vorliegen und eine Einschlagsbeschränkung (§ 1 Absatz 1 des Forstschäden-Ausgleichsgesetzes) nicht angeordnet wurde.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 34b Abs. 4** (Anerkennung von Einkünften aus außerordentlichen Holznutzungen, Satz mit den Nummern 1 und 2). Abs. 1 is used only for the trigger, whose words name the two kinds of extraordinary felling (Nr. 1 and Nr. 2). The statute gives no amount, period or count in Abs. 4, so no element is an integer.

Out of scope: the full definitions of Abs. 1, the income computation of Abs. 2, the tax rates of Abs. 3 (including the `Nutzungssatz` cross-reference), and the ordinance authority of Abs. 5.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `extraordinary_income_claimed` (trigger) | BOOL | `Einkünfte aus außerordentlichen Holznutzungen` (Abs. 4), `außerordentliche Holznutzungen` with `volks- oder staatswirtschaftlichen Gründen` (Abs. 1 Nr. 1) or `höherer Gewalt` (Abs. 1 Nr. 2) | `extraordinaryIncomeClaimed` |
| `quantity_proven_separately` | BOOL | `mengenmäßig getrennt nach ordentlichen und außerordentlichen Holznutzungen nachgewiesen wird` (Abs. 4 Nr. 1) | `quantityProvenSeparately` |
| `calamity_damage_present` | BOOL | `Holznutzungen infolge höherer Gewalt (Kalamitätsnutzungen)`, `Eis-, Schnee-, Windbruch oder Windwurf, Erdbeben, Bergrutsch, Insektenfraß, Brand`, `Hierzu gehören nicht die Schäden, die in der Forstwirtschaft regelmäßig entstehen` (Abs. 1 Nr. 2), `Schäden infolge höherer Gewalt` (Abs. 4 Nr. 2) | `calamityDamagePresent` |
| `calamity_damage_reported_and_quantified` | BOOL | `Schäden infolge höherer Gewalt unverzüglich nach Feststellung des Schadensfalls der zuständigen Finanzbehörde mitgeteilt und nach der Aufarbeitung mengenmäßig nachgewiesen werden` (Abs. 4 Nr. 2) | `calamityDamageReportedAndQuantified` |

Notes on the mapping:
- Nr. 2 is split into `calamity_damage_present` (whether the damage is a force-majeure damage at all, a classification from Abs. 1 Nr. 2) and `calamity_damage_reported_and_quantified` (the two requirements joined by `und` in one element). The first is needed because Nr. 2 applies only to such damage; without it, ordinary felling would wrongly fail the reporting requirement.
- The consequence `nur anzuerkennen` (recognition) is not an input element. `Holds` means that the conditions are met and recognition applies.

## Verdict rule

- **`Holds`:** `extraordinary_income_claimed` holds, `quantity_proven_separately` holds, and either `calamity_damage_present` does not hold or `calamity_damage_reported_and_quantified` holds (`holds` = `all` of the trigger and the quantity proof, and an `any` of `not calamity_damage_present` and the reporting element).
- **`Negated`:** the trigger holds but the quantity proof is missing, or calamity damage is present without reporting and quantification.
- **`Silent`:** the trigger fails. No extraordinary felling income is claimed, so Abs. 4 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS34b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same claim with the quantity proof present (`Holds`) versus absent (`Negated`). Only `quantity_proven_separately` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the quantity proof, and the calamity alternative.
- `silent_requires_no_claim`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzamt.json` (Finanzamt). Each seat question covers every statutory alternative of its element: the Nr. 1 and Nr. 2 grounds and the listed natural events for the trigger, and both reporting and quantification for the calamity element.

`tests/mirror_cases.json` holds eight cases: two `Holds` base vectors, `Negated` cases, `Silent` cases, and one isolated flip per element from a Holds vector. The trigger flip from the ordinary Holds vector gives `Silent`. The quantity flip gives `Negated`. The calamity flip from the ordinary vector and the reporting flip from the calamity vector give the same input vector, so they are one case (`ESTG34B-C4`). Removing calamity damage from the calamity vector leaves the verdict `Holds` (the reporting element is irrelevant without calamity damage), so that case is `Holds`, not `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 4 are met in the input facts. It does not model how the facts are established, the amount of recognised income, the rates under Abs. 3, or the procedure for the Mitteilung.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
