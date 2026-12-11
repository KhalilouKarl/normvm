# SGB 11 § 22 — Befreiung von der Versicherungspflicht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgb_11, § 22, 203960, 205171, 3ea35ac49ff03b68a865d16303a7a95995f5e3ade770873f17e9d43496108965) -->
```xml-slice
<Content><P>(1) Personen, die nach § 20 Abs. 3 in der sozialen Pflegeversicherung versicherungspflichtig sind, können auf Antrag von der Versicherungspflicht befreit werden, wenn sie nachweisen, daß sie bei einem privaten Versicherungsunternehmen gegen Pflegebedürftigkeit versichert sind und für sich und ihre Angehörigen oder Lebenspartner, die bei Versicherungspflicht nach § 25 versichert wären, Leistungen beanspruchen können, die nach Art und Umfang den Leistungen des Vierten Kapitels gleichwertig sind. Die befreiten Personen sind verpflichtet, den Versicherungsvertrag aufrechtzuerhalten, solange sie krankenversichert sind. Personen, die bei Pflegebedürftigkeit Beihilfeleistungen erhalten, sind zum Abschluß einer entsprechenden anteiligen Versicherung im Sinne des Satzes 1 verpflichtet.</P><P>(2) Der Antrag kann nur innerhalb von drei Monaten nach Beginn der Versicherungspflicht bei der Pflegekasse gestellt werden. Die Befreiung wirkt vom Beginn der Versicherungspflicht an, wenn seit diesem Zeitpunkt noch keine Leistungen in Anspruch genommen wurden, sonst vom Beginn des Kalendermonats an, der auf die Antragstellung folgt. Die Befreiung kann nicht widerrufen werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 22 Abs. 1 Satz 1** (Befreiung auf Antrag für Personen, die nach § 20 Abs. 3 in der sozialen Pflegeversicherung versicherungspflichtig sind, bei Nachweis einer gleichwertigen privaten Versicherung). Out of scope: § 22 Abs. 1 Satz 2 (Pflicht zur Aufrechterhaltung des Versicherungsvertrags), § 22 Abs. 1 Satz 3 (Beihilfeempfänger und anteilige Versicherung) and § 22 Abs. 2 (Antragsfrist von drei Monaten, Wirkungsbeginn, Unwiderruflichkeit). The legal consequence („können … von der Versicherungspflicht befreit werden“) is not an element; `Holds` means that the conditions of Satz 1 are met.

| Element id | Words of the slice (Abs. 1 Satz 1) | Kind | Role |
|---|---|---|---|
| `pflegeversicherungspflichtig_nach_20_3` | „Personen, die nach § 20 Abs. 3 in der sozialen Pflegeversicherung versicherungspflichtig sind“ | BOOL | `trigger` |
| `antrag_gestellt` | „können auf Antrag von der Versicherungspflicht befreit werden“ (only the words „auf Antrag“ are the condition) | BOOL | condition in `holds` |
| `gleichwertiger_privatschutz_nachgewiesen` | „wenn sie nachweisen, daß sie bei einem privaten Versicherungsunternehmen gegen Pflegebedürftigkeit versichert sind und für sich und ihre Angehörigen oder Lebenspartner, die bei Versicherungspflicht nach § 25 versichert wären, Leistungen beanspruchen können, die nach Art und Umfang den Leistungen des Vierten Kapitels gleichwertig sind“ | BOOL | condition in `holds` |

The proof („nachweisen“) of private cover, the extension to Angehörige and Lebenspartner, and the equivalence „nach Art und Umfang“ form one statutory proof requirement and are kept as one Boolean element. The slice states no number in Abs. 1 Satz 1, so no integer element is used.

## Verdict rule

- **`Silent`:** `pflegeversicherungspflichtig_nach_20_3` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `antrag_gestellt` and `gleichwertiger_privatschutz_nachgewiesen` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, one Silent with no trigger, one Negated with both conditions false, and one isolated flip per element from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `antragGestellt` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/versicherte_person.json` (Versicherte Person) and `seats/pflegekasse.json` (Pflegekasse, bei der der Antrag gestellt wird) map the same three core fields. The trigger question names the § 20 Abs. 3 alternative. The application question names „auf Antrag“. The proof question names every alternative of its element: private Versicherungsunternehmen, Pflegebedürftigkeit, the insured person, Angehörige or Lebenspartner, § 25, Leistungen, „nach Art und Umfang“, and „Vierten Kapitels“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
