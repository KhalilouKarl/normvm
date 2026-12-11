# PatG § 9 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(patg, § 9, 17888, 18996, c6503f7fea18b652a582c7426a2e6b6d9855e71f9dff07307ec9cb33e5222bae) -->
```xml-slice
<Content><P>Das Patent hat die Wirkung, dass allein der Patentinhaber befugt ist, die patentierte Erfindung im Rahmen des geltenden Rechts zu benutzen. Jedem Dritten ist es verboten, ohne seine Zustimmung <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">ein Erzeugnis, das Gegenstand des Patents ist, herzustellen, anzubieten, in Verkehr zu bringen oder zu gebrauchen oder zu den genannten Zwecken entweder einzuführen oder zu besitzen;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">ein Verfahren, das Gegenstand des Patents ist, anzuwenden oder, wenn der Dritte weiß oder es auf Grund der Umstände offensichtlich ist, daß die Anwendung des Verfahrens ohne Zustimmung des Patentinhabers verboten ist, zur Anwendung im Geltungsbereich dieses Gesetzes anzubieten;</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">das durch ein Verfahren, das Gegenstand des Patents ist, unmittelbar hergestellte Erzeugnis anzubieten, in Verkehr zu bringen oder zu gebrauchen oder zu den genannten Zwecken entweder einzuführen oder zu besitzen.</LA></DD> </DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 9 Satz 2 Nr. 1** (Erzeugnis, das Gegenstand des Patents ist). The sentence "Das Patent hat die Wirkung, dass allein der Patentinhaber befugt ist, die patentierte Erfindung im Rahmen des geltenden Rechts zu benutzen." and the process rules in Nr. 2 and Nr. 3 are out of scope for this cluster. Nr. 2 and Nr. 3 (Verfahren, unmittelbar hergestelltes Erzeugnis) are not modelled.

| Element id | Statutory words (verbatim from the slice) | Kind |
|---|---|---|
| `patented_product` | "ein Erzeugnis, das Gegenstand des Patents ist" | BOOL |
| `third_party` | "Jedem Dritten ist es verboten" | BOOL |
| `without_consent` | "ohne seine Zustimmung" | BOOL |
| `listed_act` | "herzustellen, anzubieten, in Verkehr zu bringen oder zu gebrauchen oder zu den genannten Zwecken entweder einzuführen oder zu besitzen" | BOOL |

The prohibition itself ("ist es verboten") is the legal consequence and is not an input element. `Holds` means that the consequence of Nr. 1 applies.

Integer elements: none. The slice states no number, period or amount, so every element is a BOOL.

## Verdict rule

- **Trigger:** `patented_product`. If false, the verdict is `Silent` (Nr. 1 is not engaged).
- **Holds:** `patented_product`, `third_party`, `without_consent` and `listed_act` all hold.
- **Negated:** `patented_product` holds but at least one of `third_party`, `without_consent`, `listed_act` fails.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no patented product (`Silent`).
- `negated_witness`: the act is done with consent (`Negated`).
- `holds_witness`: all four conditions hold (`Holds`).
- `boundary_witness`: 3 of 4 conditions (with consent, `Negated`) versus 4 of 4 conditions (without consent, `Holds`), with the count rising by exactly one.
- `holds_requires_all_elements`: a general lemma that `Holds` forces all four elements.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six fixtures: the Holds vector, the all-false Silent vector, and one isolated flip of each element from the Holds vector (the trigger flip yields Silent, the other three yield Negated).

## Opposing seats

- `seats/patentinhaber.json`: the patent holder's view.
- `seats/dritter.json`: the view of the acting person.

Both seats map the same four core fields and cover every alternative of `listed_act` (herstellen, anbieten, in Verkehr bringen, gebrauchen, einführen, besitzen).

## Scope and limits

- Only PatG § 9 Satz 2 Nr. 1 is modelled. Nr. 2 (Verfahren), Nr. 3 (unmittelbar hergestelltes Erzeugnis), the knowledge and offering conditions of Nr. 2, and the exceptions in other sections of the PatG are not part of this cluster.
- The conditions are taken as Boolean facts. Whether a fact holds in a concrete case is not decided by this cluster.
- The verdict covers only the Nr. 1 prohibition. It does not decide claims, remedies or limitation periods.

## Contested doctrine

Not modelled in this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
