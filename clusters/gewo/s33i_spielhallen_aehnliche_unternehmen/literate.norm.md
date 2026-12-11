# GewO § 33i — Spielhallen und ähnliche Unternehmen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(gewo, § 33i, 157577, 159149, 7fc53f8e2dedec00f9f43c8b71e0d043615d0e2be20463c56d5b360846f64bdb) -->
```xml-slice
<Content><P>(1) Wer gewerbsmäßig eine Spielhalle oder ein ähnliches Unternehmen betreiben will, das ausschließlich oder überwiegend der Aufstellung von Spielgeräten oder der Veranstaltung anderer Spiele im Sinne des § 33c Abs. 1 Satz 1 oder des § 33d Abs. 1 Satz 1 dient, bedarf der Erlaubnis der zuständigen Behörde. Die Erlaubnis kann mit einer Befristung erteilt und mit Auflagen verbunden werden, soweit dies zum Schutze der Allgemeinheit, der Gäste oder der Bewohner des Betriebsgrundstücks oder der Nachbargrundstücke vor Gefahren, erheblichen Nachteilen oder erheblichen Belästigungen erforderlich ist; unter denselben Voraussetzungen ist auch die nachträgliche Aufnahme, Änderung und Ergänzung von Auflagen zulässig.</P><P>(2) Die Erlaubnis ist zu versagen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die in § 33c Absatz 2 Nummer 1 oder § 33d Absatz 3 genannten Versagungsgründe vorliegen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die zum Betrieb des Gewerbes bestimmten Räume wegen ihrer Beschaffenheit oder Lage den polizeilichen Anforderungen nicht genügen oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">der Betrieb des Gewerbes eine Gefährdung der Jugend, eine übermäßige Ausnutzung des Spieltriebs, schädliche Umwelteinwirkungen im Sinne des Bundes-Immissionsschutzgesetzes oder sonst eine nicht zumutbare Belästigung der Allgemeinheit, der Nachbarn oder einer im öffentlichen Interesse bestehenden Einrichtung befürchten läßt.</LA></DD></DL></P></Content>
```

## Modelled subsection

Modelled: **§ 33i Abs. 2** (Versagung der Erlaubnis), the refusal rule with the clearest conditions in the slice: three alternative grounds (Nr. 1, Nr. 2, Nr. 3) and one consequence ("ist zu versagen"). The consequence is not an element: `Holds` means that the refusal applies.

Out of scope: § 33i Abs. 1 Satz 1 (permit requirement, as a rule of its own), Abs. 1 Satz 2 (Befristung, Auflagen, nachträgliche Auflagen), and the Versagungsgründe in § 33c Abs. 2 Nr. 1 and § 33d Abs. 3 (only referred to, not modelled). Abs. 1 Satz 1 appears in this cluster only as the scope element E1.

## Tatbestand → elements

Four cumulative conditions. Numbers in the slice are only list numerals (1., 2., 3.); no threshold is stated, so all elements are BOOL. No integer element is used.

| Element id | Kind | Statutory words in the slice | Role |
|---|---|---|---|
| `trigger_spielhalle` (E1) | BOOL | "Wer gewerbsmäßig eine Spielhalle oder ein ähnliches Unternehmen betreiben will, das ausschließlich oder überwiegend der Aufstellung von Spielgeräten oder der Veranstaltung anderer Spiele … dient" (Abs. 1 Satz 1) | trigger |
| `versagungsgrund_33c_33d` (E2) | BOOL | "die in § 33c Absatz 2 Nummer 1 oder § 33d Absatz 3 genannten Versagungsgründe vorliegen" (Abs. 2 Nr. 1) | alternative |
| `raeume_polizeilich_ungenuegend` (E3) | BOOL | "die zum Betrieb des Gewerbes bestimmten Räume wegen ihrer Beschaffenheit oder Lage den polizeilichen Anforderungen nicht genügen" (Abs. 2 Nr. 2) | alternative |
| `betrieb_gefahr_oder_belaestigung` (E4) | BOOL | "der Betrieb des Gewerbes eine Gefährdung der Jugend, eine übermäßige Ausnutzung des Spieltriebs, schädliche Umwelteinwirkungen im Sinne des Bundes-Immissionsschutzgesetzes oder sonst eine nicht zumutbare Belästigung der Allgemeinheit, der Nachbarn oder einer im öffentlichen Interesse bestehenden Einrichtung befürchten läßt" (Abs. 2 Nr. 3) | alternative |

E4 bundles the four alternatives of Nr. 3 into one BOOL. Each alternative is named in the seat questions (`seats/betreiber.json`, `seats/behoerde.json`).

## Verdict rule

- `trigger` = E1. If E1 is false, the verdict is `Silent`.
- `holds` = E1 **and** (E2 **or** E3 **or** E4). Abs. 2 says "zu versagen, wenn" followed by the three alternatives, so any one of them suffices.
- Otherwise (E1 true, E2 to E4 all false) the verdict is `Negated`.

Lean: `evalVerdict` in `export.lean` and `gewoS33iVerdict` in `core.lean` implement exactly this rule.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no Spielhalle (E1 false), all other elements false.
- `negated_witness`: Spielhalle with no refusal ground.
- `holds_witness`: Spielhalle with a refusal ground under E2.
- `boundary_witness`: E2 alone flips from false (`Negated`) to true (`Holds`); E1, E3 and E4 are unchanged.
- `holds_requires_scope_and_ground` and `silent_requires_no_scope` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures:
- C1, C2, C3: Holds, each with one refusal ground true (E2, E3 or E4 alone).
- C4: Holds, all three grounds true.
- C5: Negated. This is the isolated boundary for E2, E3 and E4. From C1, C2 or C3, flipping the one true ground gives the same vector (only E1 true), so the three flips coincide in one fixture.
- C6: Silent. This is the isolated boundary for E1 (C1 with E1 flipped).
- C7: Silent, no element true.

## Opposing Seats

- `seats/betreiber.json` (operator, applicant for the permit) and `seats/behoerde.json` (competent permit authority). Both map the four core fields under their own wording. The seat questions for E4 cover all four alternatives: Gefährdung der Jugend, übermäßige Ausnutzung des Spieltriebs, schädliche Umwelteinwirkungen im Sinne des BImSchG, and nicht zumutbare Belästigung.

## Scope and Context

- The slice contains no amount, period or rate, so no integer element is needed.
- Whether a Versagungsgrund under § 33c or § 33d is present (E2) is an input. This cluster does not model those norms.
- Whether the premises meet police requirements (E3) and whether the operation is feared to cause the listed harms (E4) are factual inputs. This cluster does not model how the authority assesses them.
- Auflagen and Befristung under Abs. 1 Satz 2 are not modelled.

## Contested Doctrine (*Streitstand*)

No doctrinal split is recorded for this subsection. The meaning of "befürchten läßt" (E4) is a prognosis standard, and this cluster takes E4 as a Boolean input without deciding how it is assessed.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
