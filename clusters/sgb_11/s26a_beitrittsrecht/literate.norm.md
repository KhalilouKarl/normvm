# SGB 11 § 26a — Beitrittsrecht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgb_11, § 26a, 217870, 221270, 3ea35ac49ff03b68a865d16303a7a95995f5e3ade770873f17e9d43496108965) -->
```xml-slice
<Content><P>(1) Personen mit Wohnsitz im Inland, die nicht pflegeversichert sind, weil sie zum Zeitpunkt der Einführung der Pflegeversicherung am 1. Januar 1995 trotz Wohnsitz im Inland keinen Tatbestand der Versicherungspflicht oder der Mitversicherung in der sozialen oder privaten Pflegeversicherung erfüllten, sind berechtigt, die freiwillige Mitgliedschaft bei einer der nach § 48 Abs. 2 wählbaren sozialen Pflegekassen zu beantragen oder einen Pflegeversicherungsvertrag mit einem privaten Versicherungsunternehmen abzuschließen. Ausgenommen sind Personen, die laufende Hilfe zum Lebensunterhalt nach dem Zwölften Buch beziehen sowie Personen, die nicht selbst in der Lage sind, einen Beitrag zu zahlen. Der Beitritt ist gegenüber der gewählten Pflegekasse oder dem gewählten privaten Versicherungsunternehmen bis zum 30. Juni 2002 schriftlich zu erklären; er bewirkt einen Versicherungsbeginn rückwirkend zum 1. April 2001. Die Vorversicherungszeiten nach § 33 Abs. 2 gelten als erfüllt. Auf den privaten Versicherungsvertrag findet § 110 Abs. 1 Anwendung.</P><P>(2) Personen mit Wohnsitz im Inland, die erst ab einem Zeitpunkt nach dem 1. Januar 1995 bis zum Inkrafttreten dieses Gesetzes nicht pflegeversichert sind und keinen Tatbestand der Versicherungspflicht nach diesem Buch erfüllen, sind berechtigt, die freiwillige Mitgliedschaft bei einer der nach § 48 Abs. 2 wählbaren sozialen Pflegekassen zu beantragen oder einen Pflegeversicherungsvertrag mit einem privaten Versicherungsunternehmen abzuschließen. Vom Beitrittsrecht ausgenommen sind die in Absatz 1 Satz 2 genannten Personen sowie Personen, die nur deswegen nicht pflegeversichert sind, weil sie nach dem 1. Januar 1995 ohne zwingenden Grund eine private Kranken- und Pflegeversicherung aufgegeben oder von einer möglichen Weiterversicherung in der gesetzlichen Krankenversicherung oder in der sozialen Pflegeversicherung keinen Gebrauch gemacht haben. Der Beitritt ist gegenüber der gewählten Pflegekasse oder dem gewählten privaten Versicherungsunternehmen bis zum 30. Juni 2002 schriftlich zu erklären. Er bewirkt einen Versicherungsbeginn zum 1. Januar 2002. Auf den privaten Versicherungsvertrag findet § 110 Abs. 3 Anwendung.</P><P>(3) Ab dem 1. Juli 2002 besteht ein Beitrittsrecht zur sozialen oder privaten Pflegeversicherung nur für nicht pflegeversicherte Personen, die als Zuwanderer oder Auslandsrückkehrer bei Wohnsitznahme im Inland keinen Tatbestand der Versicherungspflicht nach diesem Buch erfüllen und das 65. Lebensjahr noch nicht vollendet haben, sowie für nicht versicherungspflichtige Personen mit Wohnsitz im Inland, bei denen die Ausschlussgründe nach Absatz 1 Satz 2 entfallen sind. Der Beitritt ist gegenüber der nach § 48 Abs. 2 gewählten Pflegekasse oder dem gewählten privaten Versicherungsunternehmen schriftlich innerhalb von drei Monaten nach Wohnsitznahme im Inland oder nach Wegfall der Ausschlussgründe nach Absatz 1 Satz 2 mit Wirkung vom 1. des Monats zu erklären, der auf die Beitrittserklärung folgt. Auf den privaten Versicherungsvertrag findet § 110 Abs. 3 Anwendung. Das Beitrittsrecht nach Satz 1 ist nicht gegeben in Fällen, in denen ohne zwingenden Grund von den in den Absätzen 1 und 2 geregelten Beitrittsrechten kein Gebrauch gemacht worden ist oder in denen die in Absatz 2 Satz 2 aufgeführten Ausschlussgründe vorliegen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 26a Abs. 1** (Beitrittsrecht für Personen mit Wohnsitz im Inland, die wegen fehlender Versicherungspflicht am 1. Januar 1995 nicht pflegeversichert sind), including the exclusions in Satz 2 and the declaration deadline in Satz 3. The other parts are out of scope: § 26a Abs. 2 (Beitrittsrecht für Zeiträume nach dem 1. Januar 1995), § 26a Abs. 3 (Beitrittsrecht ab dem 1. Juli 2002 für Zuwanderer und Auslandsrückkehrer), the rückwirkende Versicherungsbeginn (Satz 3, second clause), the Vorversicherungszeiten rule (Satz 4) and the § 110 reference (Satz 5). The legal consequence (die Berechtigung, die freiwillige Mitgliedschaft zu beantragen oder einen Pflegeversicherungsvertrag abzuschließen) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `wohnsitz_im_inland` | „Personen mit Wohnsitz im Inland“ | BOOL | `trigger` |
| `nicht_pflegeversichert_1995` | „die nicht pflegeversichert sind, weil sie zum Zeitpunkt der Einführung der Pflegeversicherung am 1. Januar 1995 trotz Wohnsitz im Inland keinen Tatbestand der Versicherungspflicht oder der Mitversicherung … erfüllten“ | BOOL | condition in `holds` |
| `laufende_hilfe_lebensunterhalt` | „Personen, die laufende Hilfe zum Lebensunterhalt nach dem Zwölften Buch beziehen“ | BOOL | exclusion, negated in `holds` |
| `nicht_selbst_beitragsfaehig` | „Personen, die nicht selbst in der Lage sind, einen Beitrag zu zahlen“ | BOOL | exclusion, negated in `holds` |
| `beitritt_frist_30_6_2002` | „Der Beitritt ist … bis zum 30. Juni 2002 schriftlich zu erklären“ (Satz 3) | BOOL | condition in `holds` |

Dates are modelled as Boolean facts („bis zum 30. Juni 2002“ is a single declaration-deadline fact), so no integer element is used. The slice states no monetary amount or day count in Abs. 1, so no integer kind is used. The Versicherungspflicht and Mitversicherung alternatives, and the soziale and private Pflegeversicherung alternatives, are kept inside the one element `nicht_pflegeversichert_1995` and are named in both seat questions.

## Verdict rule

- **`Silent`:** `wohnsitz_im_inland` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `nicht_pflegeversichert_1995` and `beitritt_frist_30_6_2002` are true, and neither exclusion (`laufende_hilfe_lebensunterhalt`, `nicht_selbst_beitragsfaehig`) applies.
- **`Negated`:** the trigger is true, but at least one condition fails or at least one exclusion applies.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds eight cases: the Holds vector, a Silent vector with every element false, and one isolated flip per element from the Holds vector (the trigger flip gives Silent, each other flip gives Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `laufende_hilfe_lebensunterhalt` set to true, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/antragsteller.json` (antragstellende Person) and `seats/pflegekasse.json` (gewählte Pflegekasse oder privates Versicherungsunternehmen als Empfänger der Beitrittserklärung) map the same five core fields. The trigger and the non-insurance condition name every alternative of the Abs. 1 text, including Versicherungspflicht und Mitversicherung, soziale und private Pflegeversicherung, the two exclusion alternatives of Satz 2, and the Satz 3 deadline.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
