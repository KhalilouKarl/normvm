# EStG § 1 — Steuerpflicht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 1, 49868, 54727, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Natürliche Personen, die im Inland einen Wohnsitz oder ihren gewöhnlichen Aufenthalt haben, sind unbeschränkt einkommensteuerpflichtig. <SUP class="Rec">2</SUP>Zum Inland im Sinne dieses Gesetzes gehört auch der der Bundesrepublik Deutschland zustehende Anteil <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">an der ausschließlichen Wirtschaftszone, soweit dort <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">die lebenden und nicht lebenden natürlichen Ressourcen der Gewässer über dem Meeresboden, des Meeresbodens und seines Untergrunds erforscht, ausgebeutet, erhalten oder bewirtschaftet werden,</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">andere Tätigkeiten zur wirtschaftlichen Erforschung oder Ausbeutung der ausschließlichen Wirtschaftszone ausgeübt werden, wie beispielsweise die Energieerzeugung aus Wasser, Strömung und Wind oder</LA></DD><DT>c)</DT><DD Font="normal"><LA Size="normal">künstliche Inseln errichtet oder genutzt werden und Anlagen und Bauwerke für die in den Buchstaben a und b genannten Zwecke errichtet oder genutzt werden, und</LA></DD></DL></LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">am Festlandsockel, soweit dort <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">dessen natürliche Ressourcen erforscht oder ausgebeutet werden; natürliche Ressourcen in diesem Sinne sind die mineralischen und sonstigen nicht lebenden Ressourcen des Meeresbodens und seines Untergrunds sowie die zu den sesshaften Arten gehörenden Lebewesen, die im nutzbaren Stadium entweder unbeweglich auf oder unter dem Meeresboden verbleiben oder sich nur in ständigem körperlichen Kontakt mit dem Meeresboden oder seinem Untergrund fortbewegen können; oder</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">künstliche Inseln errichtet oder genutzt werden und Anlagen und Bauwerke für die in Buchstabe a genannten Zwecke errichtet oder genutzt werden.</LA></DD></DL></LA></DD></DL></P><P>(2) <SUP class="Rec">1</SUP>Unbeschränkt einkommensteuerpflichtig sind auch deutsche Staatsangehörige, die <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">im Inland weder einen Wohnsitz noch ihren gewöhnlichen Aufenthalt haben und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">zu einer inländischen juristischen Person des öffentlichen Rechts in einem Dienstverhältnis stehen und dafür Arbeitslohn aus einer inländischen öffentlichen Kasse beziehen,</LA></DD></DL>sowie zu ihrem Haushalt gehörende Angehörige, die die deutsche Staatsangehörigkeit besitzen oder keine Einkünfte oder nur Einkünfte beziehen, die ausschließlich im Inland einkommensteuerpflichtig sind. <SUP class="Rec">2</SUP>Dies gilt nur für natürliche Personen, die in dem Staat, in dem sie ihren Wohnsitz oder ihren gewöhnlichen Aufenthalt haben, lediglich in einem der beschränkten Einkommensteuerpflicht ähnlichen Umfang zu einer Steuer vom Einkommen herangezogen werden.</P><P>(3) <SUP class="Rec">1</SUP>Auf Antrag werden auch natürliche Personen als unbeschränkt einkommensteuerpflichtig behandelt, die im Inland weder einen Wohnsitz noch ihren gewöhnlichen Aufenthalt haben, soweit sie inländische Einkünfte im Sinne des § 49 haben. <SUP class="Rec">2</SUP>Dies gilt nur, wenn ihre Einkünfte im Kalenderjahr mindestens zu 90 Prozent der deutschen Einkommensteuer unterliegen oder die nicht der deutschen Einkommensteuer unterliegenden Einkünfte den Grundfreibetrag nach § 32a Absatz 1 Satz 2 Nummer 1 nicht übersteigen; dieser Betrag ist zu kürzen, soweit es nach den Verhältnissen im Wohnsitzstaat des Steuerpflichtigen notwendig und angemessen ist. <SUP class="Rec">3</SUP>Inländische Einkünfte, die nach einem Abkommen zur Vermeidung der Doppelbesteuerung nur der Höhe nach beschränkt besteuert werden dürfen, gelten hierbei als nicht der deutschen Einkommensteuer unterliegend. <SUP class="Rec">4</SUP>Unberücksichtigt bleiben bei der Ermittlung der Einkünfte nach Satz 2 nicht der deutschen Einkommensteuer unterliegende Einkünfte, die im Ausland nicht besteuert werden, soweit vergleichbare Einkünfte im Inland steuerfrei sind. <SUP class="Rec">5</SUP>Weitere Voraussetzung ist, dass die Höhe der nicht der deutschen Einkommensteuer unterliegenden Einkünfte durch eine Bescheinigung der zuständigen ausländischen Steuerbehörde nachgewiesen wird. <SUP class="Rec">6</SUP>Der Steuerabzug nach § 50a ist ungeachtet der Sätze 1 bis 4 vorzunehmen.</P><P>(4) Natürliche Personen, die im Inland weder einen Wohnsitz noch ihren gewöhnlichen Aufenthalt haben, sind vorbehaltlich der Absätze 2 und 3 und des § 1a beschränkt einkommensteuerpflichtig, wenn sie inländische Einkünfte im Sinne des § 49 haben.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 1 Abs. 4** (beschränkte Einkommensteuerpflicht natürlicher Personen ohne Wohnsitz und ohne gewöhnlichen Aufenthalt im Inland, wenn sie inländische Einkünfte im Sinne des § 49 haben). Abs. 1, Abs. 2 and Abs. 3 are out of scope as operative rules; Abs. 2 and Abs. 3 enter only through the reservation `vorbehaltlich der Absätze 2 und 3 und des § 1a` in Abs. 4. The cross-reference to `§ 1a` and the definition in `§ 49` are not modelled beyond the Boolean elements below.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `inlaendische_einkuenfte` (trigger) | BOOL | `inländische Einkünfte im Sinne des § 49 haben` (Abs. 4) | `inlaendischeEinkuenfte` |
| `kein_wohnsitz_aufenthalt_inland` | BOOL | `Natürliche Personen, die im Inland weder einen Wohnsitz noch ihren gewöhnlichen Aufenthalt haben` (Abs. 4) | `keinWohnsitzAufenthaltInland` |
| `vorbehalt_nicht_greift` | BOOL | `vorbehaltlich der Absätze 2 und 3 und des § 1a` (Abs. 4, reservation; the element is true when this reservation does not displace the rule) | `vorbehaltNichtGreift` |

The consequence `beschränkt einkommensteuerpflichtig` is not an input element. `Holds` means that the conditions of Abs. 4 are met and the consequence applies. No element is an integer: the slice states no amount, period or count for Abs. 4.

## Verdict rule

- **`Holds`:** `inlaendische_einkuenfte`, `kein_wohnsitz_aufenthalt_inland` and `vorbehalt_nicht_greift` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two other elements fails. Examples: `Negated` with a domestic Wohnsitz present (`factsMultiFail` for the multiple-failure case, `factsVorbehalt` for the reservation).
- **`Silent`:** the trigger fails. Without inländische Einkünfte im Sinne des § 49, Abs. 4 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS1`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same person with all conditions met, `Holds`, versus the same person with the reservation applicable, `Negated`. Only `vorbehalt_nicht_greift` differs.
- `holds_requires_all_elements`: `Holds` forces every element to be true.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger is absent.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtige_person.json` (Steuerpflichtige Person) and `seats/finanzamt.json` (Finanzamt). The seat questions cover each alternative of the element they map to: `kein_wohnsitz_aufenthalt_inland` covers both the Wohnsitz and the gewöhnlicher Aufenthalt alternative, and `vorbehalt_nicht_greift` covers Abs. 2, Abs. 3 and § 1a.

`tests/mirror_cases.json` holds six cases with six distinct input vectors: `Holds` (all true), `Negated` (domestic-residence and reservation failing), `Silent` (no trigger, all false), one `Silent` isolated flip of the trigger, and one `Negated` isolated flip per remaining element from the `Holds` vector.

## Scope and limits

The verdict only states whether the conditions of Abs. 4 are met in the input facts. It does not decide whether the § 49 income exists, whether Abs. 2, Abs. 3 or § 1a apply in a concrete case, or what follows from a request under Abs. 3. Abs. 1 (unbeschränkte Steuerpflicht bei Wohnsitz oder gewöhnlichem Aufenthalt) and the Abs. 2 and Abs. 3 rules as operative provisions are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
