# GKG 2004 § 52 — Verfahren vor Gerichten der Verwaltungs-, Finanz- und Sozialgerichtsbarkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(gkg_2004, § 52, 92647, 96331, 06c73578bbf30cc2fc608efd70d88b153eec36f9a3c4d8b1a9920ba3d1f22658) -->
```xml-slice
<Content><P>(1) In Verfahren vor den Gerichten der Verwaltungs-, Finanz- und Sozialgerichtsbarkeit ist, soweit nichts anderes bestimmt ist, der Streitwert nach der sich aus dem Antrag des Klägers für ihn ergebenden Bedeutung der Sache nach Ermessen zu bestimmen.</P><P>(2) Bietet der Sach- und Streitstand für die Bestimmung des Streitwerts keine genügenden Anhaltspunkte, ist ein Streitwert von 5 000 Euro anzunehmen.</P><P>(3) Betrifft der Antrag des Klägers eine bezifferte Geldleistung oder einen hierauf bezogenen Verwaltungsakt, ist deren Höhe maßgebend. Hat der Antrag des Klägers offensichtlich absehbare Auswirkungen auf künftige Geldleistungen oder auf noch zu erlassende, auf derartige Geldleistungen bezogene Verwaltungsakte, ist die Höhe des sich aus Satz 1 ergebenden Streitwerts um den Betrag der offensichtlich absehbaren zukünftigen Auswirkungen für den Kläger anzuheben, wobei die Summe das Dreifache des Werts nach Satz 1 nicht übersteigen darf. In Verfahren in Kindergeldangelegenheiten vor den Gerichten der Finanzgerichtsbarkeit ist § 42 Absatz 1 Satz 1 und Absatz 3 entsprechend anzuwenden; an die Stelle des dreifachen Jahresbetrags tritt der einfache Jahresbetrag.</P><P>(4) In Verfahren <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>vor den Gerichten der Finanzgerichtsbarkeit, mit Ausnahme der Verfahren nach § 155 Satz 2 der Finanzgerichtsordnung und der Verfahren in Kindergeldangelegenheiten, darf der Streitwert nicht unter 1 500 Euro,</LA></DD><DT>2.</DT><DD Font="normal"><LA>vor den Gerichten der Sozialgerichtsbarkeit und bei Rechtsstreitigkeiten nach dem Krankenhausfinanzierungsgesetz nicht über 2 500 000 Euro,</LA></DD><DT>3.</DT><DD Font="normal"><LA>vor den Gerichten der Verwaltungsgerichtsbarkeit über Ansprüche nach dem Vermögensgesetz nicht über 500 000 Euro und</LA></DD><DT>4.</DT><DD Font="normal"><LA>bei Rechtsstreitigkeiten nach § 36 Absatz 6 Satz 1 des Pflegeberufegesetzes nicht über 1 500 000 Euro</LA></DD></DL>angenommen werden.</P><P>(5) Solange in Verfahren vor den Gerichten der Finanzgerichtsbarkeit der Wert nicht festgesetzt ist und sich der nach den Absätzen 3 und 4 Nummer 1 maßgebende Wert auch nicht unmittelbar aus den gerichtlichen Verfahrensakten ergibt, sind die Gebühren vorläufig nach dem in Absatz 4 Nummer 1 bestimmten Mindestwert zu bemessen.</P><P>(6) In Verfahren, die die Begründung, die Umwandlung, das Bestehen, das Nichtbestehen oder die Beendigung eines besoldeten öffentlich-rechtlichen Dienst- oder Amtsverhältnisses betreffen, ist Streitwert <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>die Summe der für ein Kalenderjahr zu zahlenden Bezüge mit Ausnahme nicht ruhegehaltsfähiger Zulagen, wenn Gegenstand des Verfahrens ein Dienst- oder Amtsverhältnis auf Lebenszeit ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA>im Übrigen die Hälfte der für ein Kalenderjahr zu zahlenden Bezüge mit Ausnahme nicht ruhegehaltsfähiger Zulagen.</LA></DD></DL>Maßgebend für die Berechnung ist das laufende Kalenderjahr. Bezügebestandteile, die vom Familienstand oder von Unterhaltsverpflichtungen abhängig sind, bleiben außer Betracht. Betrifft das Verfahren die Verleihung eines anderen Amts oder den Zeitpunkt einer Versetzung in den Ruhestand, ist Streitwert die Hälfte des sich nach den Sätzen 1 bis 3 ergebenden Betrags.</P><P>(7) Ist mit einem in Verfahren nach Absatz 6 verfolgten Klagebegehren ein aus ihm hergeleiteter vermögensrechtlicher Anspruch verbunden, ist nur ein Klagebegehren, und zwar das wertmäßig höhere, maßgebend.</P><P>(8) Dem Kläger steht gleich, wer sonst das Verfahren des ersten Rechtszugs beantragt hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 52 Abs. 5 Satz 1** (interim fee basis while the value of a finance-court proceeding is open). Out of scope: Abs. 1 (discretionary value, *nach Ermessen*), Abs. 2 (fallback value), Abs. 3 (amount and surcharge rules), Abs. 4 (minimum and maximum values, which Abs. 5 refers to but this cluster does not restate), Abs. 6 to 8 (civil-service proceedings and the plaintiff definition).

The statutory clause is `Solange in Verfahren vor den Gerichten der Finanzgerichtsbarkeit der Wert nicht festgesetzt ist und sich der nach den Absätzen 3 und 4 Nummer 1 maßgebende Wert auch nicht unmittelbar aus den gerichtlichen Verfahrensakten ergibt`. The consequence (`sind die Gebühren vorläufig nach dem in Absatz 4 Nummer 1 bestimmten Mindestwert zu bemessen`) is not an element. `Holds` means that this consequence applies.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `wert_nicht_festgesetzt` | BOOL | `Solange … der Wert nicht festgesetzt ist` | trigger (E1) |
| `fg_verfahren` | BOOL | `in Verfahren vor den Gerichten der Finanzgerichtsbarkeit` | condition (E2) |
| `wert_nicht_aus_akten` | BOOL | `der nach den Absätzen 3 und 4 Nummer 1 maßgebende Wert auch nicht unmittelbar aus den gerichtlichen Verfahrensakten ergibt` | condition (E3) |

No element is an integer. The slice of Abs. 5 states no amount, day count or rate; the 1 500 Euro minimum appears only in Abs. 4 Nr. 1, which is referenced and not restated here.

## Verdict rule

- **Silent:** E1 is false (`wert_nicht_festgesetzt`). The value is already fixed, so the interim rule is not engaged.
- **Holds:** E1, E2 and E3 all hold (`all`).
- **Negated:** E1 holds but E2 or E3 fails.

## Verified witnesses

`core.lean` proves `silent_witness`, `negated_witness` and `holds_witness` by `decide`, `boundary_witness` (Holds with 3 of 3 conditions against Negated with 2 of 3, differing only in E2), `holds_requires_all_elements` and `silent_requires_value_fixed`.

`export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (Kläger) and `seats/beklagter.json` (the opposing party) map the same three core fields under different wording. `tests/mirror_cases.json` holds six vectors: the Holds vector, one isolated flip of each element (E1 gives Silent, E2 and E3 give Negated), the vector with E2 and E3 both flipped (Negated), and the vector with all three flipped (Silent).

## Scope and Streitstand

The cluster takes E2 and E3 as given Boolean facts and does not decide how the court determines the relevant value. No doctrinal split is recorded in `registers/forks.json`, because this cluster does not decide one.


> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
