# BEEG § 2 — Höhe des Elterngeldes

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(beeg, § 2, 10214, 12781, 4b4f14b75f9b03433133aa4fc348f1ae753aeb5f92c3fbc44a8b8c857f2bad55) -->
```xml-slice
<Content><P>(1) Elterngeld wird in Höhe von 67 Prozent des Einkommens aus Erwerbstätigkeit vor der Geburt des Kindes gewährt. Es wird bis zu einem Höchstbetrag von 1 800 Euro monatlich für volle Lebensmonate gezahlt, in denen die berechtigte Person kein Einkommen aus Erwerbstätigkeit hat. Das Einkommen aus Erwerbstätigkeit errechnet sich nach Maßgabe der §§ 2c bis 2f aus der um die Abzüge für Steuern und Sozialabgaben verminderten Summe der positiven Einkünfte aus <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">nichtselbständiger Arbeit nach § 2 Absatz 1 Satz 1 Nummer 4 des Einkommensteuergesetzes sowie</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Land- und Forstwirtschaft, Gewerbebetrieb und selbständiger Arbeit nach § 2 Absatz 1 Satz 1 Nummer 1 bis 3 des Einkommensteuergesetzes,</LA></DD></DL>die im Inland zu versteuern sind und die die berechtigte Person durchschnittlich monatlich im Bemessungszeitraum nach § 2b oder in Lebensmonaten der Bezugszeit nach § 2 Absatz 3 hat.</P><P>(2) In den Fällen, in denen das Einkommen aus Erwerbstätigkeit vor der Geburt geringer als 1 000 Euro war, erhöht sich der Prozentsatz von 67 Prozent um 0,1 Prozentpunkte für je 2 Euro, um die dieses Einkommen den Betrag von 1 000 Euro unterschreitet, auf bis zu 100 Prozent. In den Fällen, in denen das Einkommen aus Erwerbstätigkeit vor der Geburt höher als 1 200 Euro war, sinkt der Prozentsatz von 67 Prozent um 0,1 Prozentpunkte für je 2 Euro, um die dieses Einkommen den Betrag von 1 200 Euro überschreitet, auf bis zu 65 Prozent.</P><P>(3) Für Lebensmonate nach der Geburt des Kindes, in denen die berechtigte Person ein Einkommen aus Erwerbstätigkeit hat, das durchschnittlich geringer ist als das Einkommen aus Erwerbstätigkeit vor der Geburt, wird Elterngeld in Höhe des nach Absatz 1 oder 2 maßgeblichen Prozentsatzes des Unterschiedsbetrages dieser Einkommen aus Erwerbstätigkeit gezahlt. Als Einkommen aus Erwerbstätigkeit vor der Geburt ist dabei höchstens der Betrag von 2 770 Euro anzusetzen. Der Unterschiedsbetrag nach Satz 1 ist für das Einkommen aus Erwerbstätigkeit in Lebensmonaten, in denen die berechtigte Person Basiselterngeld in Anspruch nimmt, und in Lebensmonaten, in denen sie Elterngeld Plus im Sinne des § 4a Absatz 2 in Anspruch nimmt, getrennt zu berechnen.</P><P>(4) Elterngeld wird mindestens in Höhe von 300 Euro gezahlt. Dies gilt auch, wenn die berechtigte Person vor der Geburt des Kindes kein Einkommen aus Erwerbstätigkeit hat.</P></Content>
```

## Modelled subsection

Modelled: **§ 2 Abs. 2 Satz 1** (the increase of the percentage to up to 100 Prozent for pre-birth employment income below 1 000 Euro). Out of scope for this cluster: § 2 Abs. 1 (the 67 Prozent rule and the 1 800 Euro cap), § 2 Abs. 2 Satz 2 (the decrease for pre-birth income above 1 200 Euro), § 2 Abs. 3 (the Unterschiedsbetrag and the 2 770 Euro cap) and § 2 Abs. 4 (the 300 Euro minimum). The cluster takes the percentage computation as out of scope and models only the condition under which the Satz 1 increase applies.

## Tatbestand → elements

| Element | Kind | Slice words | Lean argument |
|---|---|---|---|
| `pre_birth_employment_income` (E1) | BOOL | „In den Fällen, in denen das Einkommen aus Erwerbstätigkeit vor der Geburt …“ (the Bezugsgröße; presupposes that such income exists) | `preBirthEmploymentIncome` / first argument of `evalVerdict` |
| `pre_birth_income_cents` (E2) | EUR_CENTS | „… geringer als 1 000 Euro war“ (threshold 1 000 Euro = 100 000 Eurocent, `{"int": 100000}`) | `preBirthIncomeCents` / second argument of `evalVerdict` |

The threshold `1 000 Euro` is the only numeric value of Satz 1 used by the cluster. Domain bounds `min 0` and `max 100000000` of E2 are technical limits for the integer kind and are not statutory values.

## Three-valued verdict

- **`Holds`:** E1 holds and E2 is below 100 000 Eurocent (1 000 Euro). The Satz 1 increase of the percentage applies.
- **`Negated`:** E1 holds and E2 is not below 100 000 Eurocent. The Satz 1 condition is not met.
- **`Silent`:** E1 does not hold. Abs. 2 Satz 1 is not engaged.

Trigger: `pre_birth_employment_income`. Holds: `all [ pre_birth_employment_income, lt(pre_birth_income_cents, 100000) ]`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 99 999 Eurocent (`Holds`) versus 100 000 Eurocent (`Negated`), differing in the single integer element.
- `holds_requires_income_and_threshold` (Holds implies E1 and E2 < 100 000) and `silent_requires_no_income` (Silent implies not E1).

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/berechtigte_person.json` (eligible person) and `seats/elterngeldstelle.json` (competent office) project onto the same two core fields with different wording.

## Scope and open points

- The cluster does not compute the percentage, the Höchstbetrag or the 300 Euro minimum.
- The trigger E1 is read as the presupposition of Satz 1 („das Einkommen … vor der Geburt“). The statute does not state it as a separate condition in those words. With E1 false the cluster returns `Silent`, with E1 true and E2 = 0 it returns `Holds`.

## Contested Doctrine (*Streitstand*)

No contested doctrine is recorded for this subsection in this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
