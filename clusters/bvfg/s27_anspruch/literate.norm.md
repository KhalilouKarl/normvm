# BVFG § 27 — Anspruch

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bvfg, § 27, 39612, 42924, a85b27087d32cd86f2551399430405dc1247cb2441c0d5c0eac1187d9652f238) -->
```xml-slice
<Content><P>(1) Der Aufnahmebescheid wird auf Antrag Personen mit Wohnsitz in den Aussiedlungsgebieten erteilt, die nach Begründung des ständigen Aufenthalts im Geltungsbereich des Gesetzes die Voraussetzungen als Spätaussiedler erfüllen (Bezugspersonen). Abweichend hiervon kann Personen, die sich ohne Aufnahmebescheid im Geltungsbereich des Gesetzes aufhalten, ein Aufnahmebescheid erteilt oder es kann die Eintragung nach Absatz 2 Satz 1 nachgeholt werden, wenn die Versagung eine besondere Härte bedeuten würde und die sonstigen Voraussetzungen vorliegen. Der Wohnsitz im Aussiedlungsgebiet gilt als fortbestehend, wenn ein Antrag nach Satz 2 abgelehnt wurde und der Antragsteller für den Folgeantrag nach Satz 1 erneut Wohnsitz in den Aussiedlungsgebieten begründet hat.</P><P>(2) Der im Aussiedlungsgebiet lebende Ehegatte, sofern die Ehe seit mindestens drei Jahren besteht, oder der im Aussiedlungsgebiet lebende Abkömmling werden zum Zweck der gemeinsamen Aussiedlung in den Aufnahmebescheid der Bezugsperson einbezogen, wenn in ihrer Person kein Ausschlussgrund im Sinne des § 5 vorliegt und die Bezugsperson die Einbeziehung ausdrücklich beantragt; Ehegatten und volljährige Abkömmlinge müssen auch Grundkenntnisse der deutschen Sprache besitzen. Die Einbeziehung wird nachgeholt, wenn ein Abkömmling einer Bezugsperson nicht mehr im Aussiedlungsgebiet, sondern während des Aussiedlungsvorganges und vor Ausstellung der Bescheinigung nach § 15 Absatz 1 geboren wird. Abweichend von Satz 1 kann der im Aussiedlungsgebiet verbliebene Ehegatte oder Abkömmling eines Spätaussiedlers, der seinen ständigen Aufenthalt im Geltungsbereich des Gesetzes hat, nachträglich nach Satz 1 in den Aufnahmebescheid des Spätaussiedlers einbezogen werden, wenn die sonstigen Voraussetzungen vorliegen. Die Einbeziehung von minderjährigen Abkömmlingen in den Aufnahmebescheid ist nur gemeinsam mit der Einbeziehung der Eltern oder des sorgeberechtigten Elternteils zulässig. Ein Ehegatte oder volljähriger Abkömmling wird abweichend von Satz 1 einbezogen, wenn er wegen einer körperlichen, geistigen oder seelischen Krankheit oder wegen einer Behinderung im Sinne des § 2 Absatz 1 Satz 1 des Neunten Buches Sozialgesetzbuch keine Grundkenntnisse der deutschen Sprache besitzen kann. Die Einbeziehung in den Aufnahmebescheid wird insbesondere dann unwirksam, wenn die Ehe aufgelöst wird, bevor beide Ehegatten die Aussiedlungsgebiete verlassen haben, oder die Bezugsperson verstirbt, bevor die einbezogenen Personen Aufnahme im Sinne von § 4 Absatz 3 Satz 2 gefunden haben.</P><P>(3) Der Antrag auf Wiederaufgreifen eines unanfechtbar abgeschlossenen Verfahrens auf Erteilung eines Aufnahmebescheides oder auf Einbeziehung ist nicht an eine Frist gebunden. § 8 Absatz 2 und § 9 Absatz 4 Satz 2 gelten für Familienangehörige der nach Absatz 2 Satz 3 nachträglich einbezogenen Personen entsprechend.</P><P>(4) Für jedes Kalenderjahr dürfen so viele Aufnahmebescheide erteilt werden, dass die Zahl der aufzunehmenden Spätaussiedler, Ehegatten und Abkömmlinge die Zahl der vom Bundesverwaltungsamt im Jahre 1998 verteilten Personen im Sinne der §§ 4, 7 nicht überschreitet. Das Bundesverwaltungsamt kann hiervon um bis zu 10 vom Hundert nach oben oder unten abweichen.</P></Content>
```


## Modelled subsection

Modelled: § 27 Absatz 1 Satz 1 (Aufnahmebescheid auf Antrag). Out of scope: § 27 Absatz 1 Satz 2 bis 4 (Abweichung bei besonderer Härte, Fortbestand des Wohnsitzes), Absatz 2 (Einbeziehung von Ehegatten und Abkömmlingen), Absatz 3 (Wiederaufgreifen) und Absatz 4 (Zahl der Aufnahmebescheide je Kalenderjahr). The criteria for Spätaussiedler, which Satz 1 refers to, are not modelled; they enter as one Boolean fact.

## Tatbestand → elements

| Element id | Kind | Slice words | Role |
|---|---|---|---|
| `antrag_gestellt` | BOOL | "wird auf Antrag" | trigger (E1) |
| `wohnsitz_aussiedlungsgebiet` | BOOL | "Personen mit Wohnsitz in den Aussiedlungsgebieten" | condition (E2) |
| `staendiger_aufenthalt_begruendet` | BOOL | "nach Begründung des ständigen Aufenthalts im Geltungsbereich des Gesetzes" | condition (E3) |
| `spaetaussiedler_voraussetzungen` | BOOL | "die Voraussetzungen als Spätaussiedler erfüllen" | condition (E4) |

No integer element: Satz 1 states no number. The consequence "wird … erteilt" is not an element; the `Holds` verdict is that consequence.

## Verdict rule

- `Silent`: `antrag_gestellt` is false. The norm is not engaged.
- `Holds`: `antrag_gestellt` is true and `wohnsitz_aussiedlungsgebiet`, `staendiger_aufenthalt_begruendet` and `spaetaussiedler_voraussetzungen` are all true.
- `Negated`: `antrag_gestellt` is true and at least one of E2 to E4 is false.

The slice word "nach" is modelled as one Boolean fact. The order of the two events is not checked.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the two inputs differ only in `spaetaussiedler_voraussetzungen`; the verdict flips from `Negated` to `Holds`.
- `holds_requires_all_elements` and `silent_requires_no_application` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds seven cases: C1 (Holds), C2 to C5 (one element flipped each from the Holds vector; C2 is the trigger and gives Silent), C6 (all false, Silent) and C7 (two conditions missing, Negated).

## Opposing seats

`seats/behoerde.json` (issuing authority) and `seats/antragsteller.json` (applicant, reference person) both map the same four core fields under different wording.

## Open points

- `domain_id` is set to `admin_data_env`, since § 27 is administrative procedure law on admission. This choice is not settled by the slice and is open to review.
- The criteria for Spätaussiedler and the exclusion ground in § 5 (Ausschlussgrund) are not modelled here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
