# VwGO § 113 Abs. 1 Satz 1 — Aufhebung des rechtswidrigen Verwaltungsakts (Formal Specification)

Formal specification of `VwGO § 113 Abs. 1 Satz 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. Modelled subsection: Abs. 1 Satz 1 only. The two conditions are decided as Boolean inputs; the consequence (Aufhebung) is not an input.

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 113, 157464, 160374, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Soweit der Verwaltungsakt rechtswidrig und der Kläger dadurch in seinen Rechten verletzt ist, hebt das Gericht den Verwaltungsakt und den etwaigen Widerspruchsbescheid auf. Ist der Verwaltungsakt schon vollzogen, so kann das Gericht auf Antrag auch aussprechen, daß und wie die Verwaltungsbehörde die Vollziehung rückgängig zu machen hat. Dieser Ausspruch ist nur zulässig, wenn die Behörde dazu in der Lage und diese Frage spruchreif ist. Hat sich der Verwaltungsakt vorher durch Zurücknahme oder anders erledigt, so spricht das Gericht auf Antrag durch Urteil aus, daß der Verwaltungsakt rechtswidrig gewesen ist, wenn der Kläger ein berechtigtes Interesse an dieser Feststellung hat.</P><P>(2) Begehrt der Kläger die Änderung eines Verwaltungsakts, der einen Geldbetrag festsetzt oder eine darauf bezogene Feststellung trifft, kann das Gericht den Betrag in anderer Höhe festsetzen oder die Feststellung durch eine andere ersetzen. Erfordert die Ermittlung des festzusetzenden oder festzustellenden Betrags einen nicht unerheblichen Aufwand, kann das Gericht die Änderung des Verwaltungsakts durch Angabe der zu Unrecht berücksichtigten oder nicht berücksichtigten tatsächlichen oder rechtlichen Verhältnisse so bestimmen, daß die Behörde den Betrag auf Grund der Entscheidung errechnen kann. Die Behörde teilt den Beteiligten das Ergebnis der Neuberechnung unverzüglich formlos mit; nach Rechtskraft der Entscheidung ist der Verwaltungsakt mit dem geänderten Inhalt neu bekanntzugeben.</P><P>(3) Hält das Gericht eine weitere Sachaufklärung für erforderlich, kann es, ohne in der Sache selbst zu entscheiden, den Verwaltungsakt und den Widerspruchsbescheid aufheben, soweit nach Art oder Umfang die noch erforderlichen Ermittlungen erheblich sind und die Aufhebung auch unter Berücksichtigung der Belange der Beteiligten sachdienlich ist. Auf Antrag kann das Gericht bis zum Erlaß des neuen Verwaltungsakts eine einstweilige Regelung treffen, insbesondere bestimmen, daß Sicherheiten geleistet werden oder ganz oder zum Teil bestehen bleiben und Leistungen zunächst nicht zurückgewährt werden müssen. Der Beschluß kann jederzeit geändert oder aufgehoben werden. Eine Entscheidung nach Satz 1 kann nur binnen sechs Monaten seit Eingang der Akten der Behörde bei Gericht ergehen.</P><P>(4) Kann neben der Aufhebung eines Verwaltungsakts eine Leistung verlangt werden, so ist im gleichen Verfahren auch die Verurteilung zur Leistung zulässig.</P><P>(5) Soweit die Ablehnung oder Unterlassung des Verwaltungsakts rechtswidrig und der Kläger dadurch in seinen Rechten verletzt ist, spricht das Gericht die Verpflichtung der Verwaltungsbehörde aus, die beantragte Amtshandlung vorzunehmen, wenn die Sache spruchreif ist. Andernfalls spricht es die Verpflichtung aus, den Kläger unter Beachtung der Rechtsauffassung des Gerichts zu bescheiden.</P></Content>
```

## Tatbestand → elements

### Modelled subsection and scope

Modelled: § 113 Abs. 1 Satz 1, first sentence (`Soweit der Verwaltungsakt rechtswidrig und der Kläger dadurch in seinen Rechten verletzt ist`). Out of scope: Abs. 1 Satz 2 to 4 (Vollziehung, Feststellung nach Erledigung), Abs. 2 (Geldbetrag), Abs. 3 (weitere Sachaufklärung, einstweilige Regelung), Abs. 4 (Leistung), Abs. 5 (Verpflichtungsklage). Element mapping in this file covers only the modelled sentence.

## Tatbestand → elements

| Element | Statutory words (slice) | Kind | Lean field |
|---|---|---|---|
| `rechtswidrig` (E1, trigger) | `Soweit der Verwaltungsakt rechtswidrig` | BOOL | `rechtswidrig` |
| `klaeger_in_rechten_verletzt` (E2) | `und der Kläger dadurch in seinen Rechten verletzt ist` | BOOL | `klaegerInRechtenVerletzt` |

The consequence `hebt das Gericht den Verwaltungsakt und den etwaigen Widerspruchsbescheid auf` is not an element. `holds` means that the consequence applies.

## Three-Valued Verdict

- **`Holds`:** E1 and E2 both hold.
- **`Negated`:** E1 holds and E2 fails (the act is unlawful but the plaintiff is not injured in their rights).
- **`Silent`:** E1 fails (the trigger is false; the act is not unlawful, so Abs. 1 Satz 1 is not engaged).

Integer elements: none. The slice of Abs. 1 Satz 1 states no number, so no integer kind is used.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: changing only E2 from false to true flips `Negated` to `Holds` (satisfied count 1 to 2).
- `holds_requires_all_elements` and `silent_requires_lawful` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing Seats and Mirror Invariance

Two seats project onto the same two core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (beklagte Behörde). `tests/mirror_cases.json` holds six fixtures covering Holds, Negated and Silent and both boundary flips.

## Scope and Context

Only the two Abs. 1 Satz 1 conditions are inputs. Whether a court would annul in a given case depends on facts that are not part of this Boolean model.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
