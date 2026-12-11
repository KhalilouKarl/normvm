# FamFG § 70 — Statthaftigkeit der Rechtsbeschwerde

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 70, 201505, 203359, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Die Rechtsbeschwerde eines Beteiligten ist statthaft, wenn sie das Beschwerdegericht oder das Oberlandesgericht im ersten Rechtszug in dem Beschluss zugelassen hat.</P><P>(2) Die Rechtsbeschwerde ist zuzulassen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Rechtssache grundsätzliche Bedeutung hat oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Fortbildung des Rechts oder die Sicherung einer einheitlichen Rechtsprechung eine Entscheidung des Rechtsbeschwerdegerichts erfordert.</LA></DD></DL>Das Rechtsbeschwerdegericht ist an die Zulassung gebunden.</P><P>(3) Die Rechtsbeschwerde gegen einen Beschluss des Beschwerdegerichts ist ohne Zulassung statthaft in <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Betreuungssachen zur Bestellung eines Betreuers, zur Aufhebung einer Betreuung, zur Anordnung oder Aufhebung eines Einwilligungsvorbehalts,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Unterbringungssachen und Verfahren nach § 151 Nr. 6 und 7 sowie</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Freiheitsentziehungssachen.</LA></DD></DL>In den Fällen des Satzes 1 Nr. 2 und 3 gilt dies nur, wenn sich die Rechtsbeschwerde gegen den Beschluss richtet, der die Unterbringungsmaßnahme oder die Freiheitsentziehung anordnet. In den Fällen des Satzes 1 Nummer 3 ist die Rechtsbeschwerde abweichend von Satz 2 auch dann ohne Zulassung statthaft, wenn sie sich gegen den eine freiheitsentziehende Maßnahme ablehnenden oder zurückweisenden Beschluss in den in § 417 Absatz 2 Satz 2 Nummer 5 genannten Verfahren richtet.</P><P>(4) Gegen einen Beschluss im Verfahren über die Anordnung, Abänderung oder Aufhebung einer einstweiligen Anordnung oder eines Arrests findet die Rechtsbeschwerde nicht statt.</P></Content>
```

## Modelled subsection

Modelled: **§ 70 Abs. 1** (Zulassung durch das Beschwerdegericht oder das Oberlandesgericht im ersten Rechtszug). Abs. 2 (Zulassungsgründe), Abs. 3 (Zulassungsfreie Beschwerden in Betreuungs-, Unterbringungs- und Freiheitsentziehungssachen) und Abs. 4 (einstweilige Anordnung, Arrest) sind außerhalb dieses Clusters.

## Tatbestand → elements

| Element id | Statutory words (Abs. 1) | Kind |
|---|---|---|
| `rechtsbeschwerde_eines_beteiligten` (trigger, E1) | „Die Rechtsbeschwerde eines Beteiligten" | BOOL |
| `zulassung_durch_beschwerdegericht_oder_olg` (E2) | „wenn sie das Beschwerdegericht oder das Oberlandesgericht im ersten Rechtszug … zugelassen hat" | BOOL |
| `zulassung_in_dem_beschluss` (E3) | „in dem Beschluss zugelassen hat" | BOOL |

The consequence „ist statthaft" is not an element. It is the verdict `Holds`.

No element is an integer. Abs. 1 states no number, period or amount.

## Verdict rule

- `Silent`: E1 is false. No Rechtsbeschwerde of a party is present, so § 70 Abs. 1 is not engaged.
- `Holds`: E1, E2 and E3 are all true.
- `Negated`: E1 is true, and E2 or E3 is false.

Lean: `section70Verdict` in `core.lean`; `evalVerdict` in `export.lean` with the same order of arguments as `tatbestand.elements`.

## Witnesses

`core.lean`:
- `silent_witness`: no party's Rechtsbeschwerde (E1 false).
- `negated_witness`: party's Rechtsbeschwerde with no admission (E2, E3 false).
- `holds_witness`: party's Rechtsbeschwerde admitted in the decision (E1, E2, E3 true).
- `boundary_witness`: flipping E3 from true to false moves the verdict from `Holds` to `Negated`, and the count of satisfied conditions from 3 to 2.
- `holds_requires_all_elements` and `silent_requires_no_appeal` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds six vectors: `Holds` (C1), `Negated` for each isolated flip of E2 (C2) and E3 (C3), `Silent` for the flip of E1 (C4), and two further distinct vectors (C5 `Negated`, C6 `Silent`).

## Opposing seats

- `seats/rechtsbeschwerdefuehrer.json`: the party filing the Rechtsbeschwerde.
- `seats/gegenseite.json`: the other party to the proceedings.

Both seats map the three core fields and list every alternative of E2 (Beschwerdegericht and Oberlandesgericht im ersten Rechtszug).

## Scope limits

- Only § 70 Abs. 1 is modelled. The other subsections are out of scope (see above).
- Whether an admission was made correctly, or whether a Rechtsbeschwerde is admissible for other reasons (Frist, Form, Beschwer), is not decided here. The cluster takes E1 to E3 as Boolean inputs.
- The Lean witnesses cover the modelled conditions only.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
