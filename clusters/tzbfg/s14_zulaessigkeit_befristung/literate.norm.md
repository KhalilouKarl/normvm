# TzBfG § 14 — Zulässigkeit der Befristung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tzbfg, § 14, 25415, 29161, 3bea4321d31330fba7a0dea7ee4d70c85c7ce8b70d881c22fa0def8461b35800) -->
```xml-slice
<Content><P>(1) Die Befristung eines Arbeitsvertrages ist zulässig, wenn sie durch einen sachlichen Grund gerechtfertigt ist. Ein sachlicher Grund liegt insbesondere vor, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der betriebliche Bedarf an der Arbeitsleistung nur vorübergehend besteht,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Befristung im Anschluss an eine Ausbildung oder ein Studium erfolgt, um den Übergang des Arbeitnehmers in eine Anschlussbeschäftigung zu erleichtern,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">der Arbeitnehmer zur Vertretung eines anderen Arbeitnehmers beschäftigt wird,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die Eigenart der Arbeitsleistung die Befristung rechtfertigt,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">die Befristung zur Erprobung erfolgt,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">in der Person des Arbeitnehmers liegende Gründe die Befristung rechtfertigen,</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">der Arbeitnehmer aus Haushaltsmitteln vergütet wird, die haushaltsrechtlich für eine befristete Beschäftigung bestimmt sind, und er entsprechend beschäftigt wird oder</LA></DD><DT>8.</DT><DD Font="normal"><LA Size="normal">die Befristung auf einem gerichtlichen Vergleich beruht.</LA></DD></DL></P><P>(2) Die kalendermäßige Befristung eines Arbeitsvertrages ohne Vorliegen eines sachlichen Grundes ist bis zur Dauer von zwei Jahren zulässig; bis zu dieser Gesamtdauer von zwei Jahren ist auch die höchstens dreimalige Verlängerung eines kalendermäßig befristeten Arbeitsvertrages zulässig. Eine Befristung nach Satz 1 ist nicht zulässig, wenn mit demselben Arbeitgeber bereits zuvor ein befristetes oder unbefristetes Arbeitsverhältnis bestanden hat. Durch Tarifvertrag kann die Anzahl der Verlängerungen oder die Höchstdauer der Befristung abweichend von Satz 1 festgelegt werden. Im Geltungsbereich eines solchen Tarifvertrages können nicht tarifgebundene Arbeitgeber und Arbeitnehmer die Anwendung der tariflichen Regelungen vereinbaren.</P><P>(2a) In den ersten vier Jahren nach der Gründung eines Unternehmens ist die kalendermäßige Befristung eines Arbeitsvertrages ohne Vorliegen eines sachlichen Grundes bis zur Dauer von vier Jahren zulässig; bis zu dieser Gesamtdauer von vier Jahren ist auch die mehrfache Verlängerung eines kalendermäßig befristeten Arbeitsvertrages zulässig. Dies gilt nicht für Neugründungen im Zusammenhang mit der rechtlichen Umstrukturierung von Unternehmen und Konzernen. Maßgebend für den Zeitpunkt der Gründung des Unternehmens ist die Aufnahme einer Erwerbstätigkeit, die nach § 138 der Abgabenordnung der Gemeinde oder dem Finanzamt mitzuteilen ist. Auf die Befristung eines Arbeitsvertrages nach Satz 1 findet Absatz 2 Satz 2 bis 4 entsprechende Anwendung.</P><P>(3) Die kalendermäßige Befristung eines Arbeitsvertrages ohne Vorliegen eines sachlichen Grundes ist bis zu einer Dauer von fünf Jahren zulässig, wenn der Arbeitnehmer bei Beginn des befristeten Arbeitsverhältnisses das 52. Lebensjahr vollendet hat und unmittelbar vor Beginn des befristeten Arbeitsverhältnisses mindestens vier Monate beschäftigungslos im Sinne des § 138 Absatz 1 Nummer 1 des Dritten Buches Sozialgesetzbuch gewesen ist, Transferkurzarbeitergeld bezogen oder an einer öffentlich geförderten Beschäftigungsmaßnahme nach dem Zweiten oder Dritten Buch Sozialgesetzbuch teilgenommen hat. Bis zu der Gesamtdauer von fünf Jahren ist auch die mehrfache Verlängerung des Arbeitsvertrages zulässig.</P><P>(4) Die Befristung eines Arbeitsvertrages bedarf zu ihrer Wirksamkeit der Schriftform.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 14 Abs. 1 Satz 1 und Satz 2 Nr. 1, 3, 5** (the sachlicher Grund rule). Out of scope: § 14 Abs. 1 Nr. 2, 4, 6, 7, 8 as separate elements (folded into one element below), § 14 Abs. 2 (kalendermäßige Befristung ohne Grund, zwei Jahre, Verlängerung, Tarifvertrag), § 14 Abs. 2a (Neugründung, vier Jahre), § 14 Abs. 3 (ab 52 Jahren, fünf Jahre) and § 14 Abs. 4 (Schriftform). These are not modelled and have no effect on the verdict below.

| Element id | Kind | Statutory words (from the slice above) | Role |
|---|---|---|---|
| `befristung_arbeitsvertrag` | BOOL | "Die Befristung eines Arbeitsvertrages" (Abs. 1 Satz 1) | trigger |
| `grund_voruebergehender_bedarf` | BOOL | "der betriebliche Bedarf an der Arbeitsleistung nur vorübergehend besteht" (Nr. 1) | ground |
| `grund_vertretung` | BOOL | "der Arbeitnehmer zur Vertretung eines anderen Arbeitnehmers beschäftigt wird" (Nr. 3) | ground |
| `grund_erprobung` | BOOL | "die Befristung zur Erprobung erfolgt" (Nr. 5) | ground |
| `weiterer_sachlicher_grund` | BOOL | any of Nr. 2 ("im Anschluss an eine Ausbildung oder ein Studium"), Nr. 4 ("die Eigenart der Arbeitsleistung"), Nr. 6 ("in der Person des Arbeitnehmers liegende Gründe"), Nr. 7 ("aus Haushaltsmitteln vergütet wird"), Nr. 8 ("auf einem gerichtlichen Vergleich beruht"), or another sachlicher Grund ("insbesondere") | ground, aggregated |

The element `weiterer_sachlicher_grund` is one Boolean that is true when any further listed ground or any other sachlicher Grund is present. It does not model Nr. 2, 4, 6, 7 or 8 separately. A Boolean for "another sachlicher Grund" is the reading used here; the statute says "insbesondere", so the list is not closed.

## Verdict rule

- **trigger:** `befristung_arbeitsvertrag`. If false, the verdict is **Silent** (no Befristung of an Arbeitsvertrag, so § 14 Abs. 1 is not engaged).
- **holds:** `befristung_arbeitsvertrag` AND (`grund_voruebergehender_bedarf` OR `grund_vertretung` OR `grund_erprobung` OR `weiterer_sachlicher_grund`). If true, the verdict is **Holds** (the Befristung is zulässig under Abs. 1).
- Otherwise the verdict is **Negated** (a Befristung is at issue but none of the modelled grounds is present).

**Scope note on Negated:** Negated here means "no modelled ground is present". It does not state that no sachlicher Grund exists, because the statute's list is not exhaustive and the aggregated element covers only the Boolean reading described above.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.TzbfgS14`):
- `silent_witness`: no Befristung at issue (Silent).
- `negated_witness`: Befristung at issue, no ground (Negated).
- `holds_witness`: Befristung at issue with Nr. 1 ground (Holds).
- `boundary_witness`: the two inputs differ only in `grund_erprobung` (false → true); the verdict flips from Negated to Holds.
- `holds_requires_befristung_and_ground` (structural) and `silent_requires_no_befristung`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`, restating `evalVerdict` in element order.

## Opposing seats

`seats/arbeitgeber.json` (party that sets the Befristung) and `seats/arbeitnehmer.json` (employee). Both map the same five `core_field`s. The question for `weiterer_sachlicher_grund` lists every alternative (Nr. 2, 4, 6, 7, 8 and another reason). `tests/mirror_cases.json` holds nine fixtures: the Holds, Negated and Silent cases, the Erprobung boundary, and an isolated trigger flip. `expected_verdict` is checked against the kernel and the Lean export by `scripts/verify_tatbestand.py`.

## Isolated flips

From the Holds vector C1 (`befristung_arbeitsvertrag` true, `grund_voruebergehender_bedarf` true, the rest false):
- Flipping the trigger gives C9 (Silent).
- Flipping `grund_voruebergehender_bedarf` gives the no-ground vector, which is case C2 (Negated).
- The same no-ground vector is also the isolated flip for `grund_vertretung`, `grund_erprobung` and `weiterer_sachlicher_grund` from their single-ground Holds vectors (C5, C4, C6). Distinct ids for one input vector are not allowed, so C2 is the single Negated case for all four grounds.

## Scope and context

The verdict is a function of the five Boolean inputs only. No amounts, dates or periods are in Abs. 1, so no integer elements are used. The periods in Abs. 2, 2a and 3 are out of scope.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
