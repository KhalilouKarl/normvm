# StBerG § 55 — Erlöschen, Rücknahme und Widerruf der Anerkennung; Abwickler

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 55, 195028, 197933, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Die Anerkennung erlischt durch <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Auflösung der Berufsausübungsgesellschaft oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">schriftlichen Verzicht auf die Rechte aus der Anerkennung gegenüber der zuständigen Steuerberaterkammer.</LA></DD></DL></P><P>(2) Die Anerkennung ist mit Wirkung für die Zukunft zurückzunehmen, wenn sich ergibt, dass die Anerkennung hätte versagt werden müssen. Von der Rücknahme der Anerkennung kann abweichend von Satz 1 abgesehen werden, wenn die Gründe, aus denen die Anerkennung hätte versagt werden müssen, nicht mehr bestehen.</P><P>(3) Die Anerkennung ist zu widerrufen, wenn die Berufsausübungsgesellschaft <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Voraussetzungen des § 49 Absatz 1 und 2, der §§ 50, 51 Absatz 5, der §§ 55a, 55b oder des § 55f nicht mehr erfüllt, es sei denn, dass sie innerhalb einer von der Steuerberaterkammer zu bestimmenden angemessenen Frist einen den genannten Vorschriften entsprechenden Zustand herbeiführt,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">in Vermögensverfall geraten ist, es sei denn, dass dadurch die Interessen der Personen, die Hilfeleistung in Steuersachen suchen, nicht gefährdet sind.</LA></DD></DL>Ein Vermögensverfall nach Satz 1 Nummer 2 wird vermutet, wenn ein Insolvenzverfahren über das Vermögen der Berufsausübungsgesellschaft eröffnet ist oder die Berufsausübungsgesellschaft in das Schuldnerverzeichnis (§ 882b der Zivilprozessordnung) eingetragen ist.</P><P>(4) Die Anerkennung der Berufsausübungsgesellschaft kann widerrufen werden, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">nicht innerhalb von drei Monaten nach der Anerkennung im Bezirk der Steuerberaterkammer nach § 55e Absatz 1 eine berufliche Niederlassung eingerichtet wird oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">keine berufliche Niederlassung nach § 55e Absatz 1 mehr besteht.</LA></DD></DL></P><P>(5) Ordnet die zuständige Steuerberaterkammer die sofortige Vollziehung der Verfügung an, sind § 139 Absatz 2, 4 und 5, § 140 Absatz 2 sowie § 145 entsprechend anzuwenden. Wird die Anerkennung widerrufen, weil die Berufsausübungsgesellschaft die vorgeschriebene Berufshaftpflichtversicherung nicht unterhält, ist die Anordnung der sofortigen Vollziehung in der Regel zu treffen.</P><P>(6) Hat die Berufsausübungsgesellschaft die Anerkennung verloren, kann für sie ein Abwickler bestellt werden, wenn die zur gesetzlichen Vertretung bestellten Personen keine hinreichende Gewähr zur ordnungsgemäßen Abwicklung der schwebenden Angelegenheiten bieten. § 70 ist entsprechend anzuwenden. Für die festgesetzte Vergütung des Abwicklers haften die Gesellschafter als Gesamtschuldner.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 55 Abs. 3 Satz 1 Nr. 2** (Widerruf der Anerkennung wegen Vermögensverfall). The rule reads `Die Anerkennung ist zu widerrufen, wenn die Berufsausübungsgesellschaft … in Vermögensverfall geraten ist, es sei denn, dass dadurch die Interessen der Personen, die Hilfeleistung in Steuersachen suchen, nicht gefährdet sind.` The other parts are out of scope: Abs. 1 (Erlöschen), Abs. 2 (Rücknahme), Abs. 3 Satz 1 Nr. 1 (nicht mehr erfüllte Voraussetzungen und Frist), Abs. 3 Satz 2 (gesetzliche Vermutung eines Vermögensverfalls, § 882b ZPO only as a cross-reference), Abs. 4, Abs. 5 and Abs. 6.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `recognition_in_force` (trigger) | BOOL | `Die Anerkennung ist … zu widerrufen` (the object of the revocation; the norm is engaged only while a recognition exists) | `recognitionInForce` |
| `vermoegensverfall` | BOOL | `in Vermögensverfall geraten ist` (Satz 1 Nummer 2) | `vermoegensverfall` |
| `clients_interests_not_endangered` | BOOL | `es sei denn, dass dadurch die Interessen der Personen, die Hilfeleistung in Steuersachen suchen, nicht gefährdet sind` (exception) | `clientsInterestsNotEndangered` |

No element is an integer: the slice states no amount, rate or day count for this subsection. The consequence (`zu widerrufen`) is not an input element. `Holds` means that the revocation condition of Abs. 3 Satz 1 Nr. 2 is met.

## Verdict rule

- **`Holds`:** the trigger holds, `vermoegensverfall` holds and `clients_interests_not_endangered` does not hold (`holds` = `all` of the trigger and `vermoegensverfall`, and `not` of the exception).
- **`Negated`:** the trigger holds but no Vermögensverfall is present, or the exception applies (the interests are not endangered).
- **`Silent`:** the trigger fails. No recognition is in force, so Abs. 3 Satz 1 Nr. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS55`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same company in Vermögensverfall with the interests endangered, `Holds`, versus the same case with the exception present (interests not endangered), `Negated`. Only `clients_interests_not_endangered` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, `vermoegensverfall` and the absence of the exception.
- `silent_requires_recognition`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerberaterkammer.json` (the competent Steuerberaterkammer) and `seats/berufsausuebungsgesellschaft.json` (the Berufsausübungsgesellschaft). The seat question for `vermoegensverfall` names both alternatives that the statute treats as proof of Vermögensverfall in the Satz 2 presumption (an opened insolvency proceeding and an entry in the Schuldnerverzeichnis), so that the question covers the statutory alternatives of the element. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (no Vermögensverfall; exception present; trigger present with mixed conditions), and `Silent` (trigger absent). Each element is flipped once from the `Holds` vector: the trigger flip gives `Silent`, the other flips give `Negated`.

## Scope and limits

The verdict only states whether the condition of Abs. 3 Satz 1 Nr. 2 is met in the input facts. It does not model how Vermögensverfall is established, the presumption of Abs. 3 Satz 2 as a rule, the Frist or the procedural consequences of a revocation (including the sofortige Vollziehung under Abs. 5).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
