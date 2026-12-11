# SGB 11 § 26 — Weiterversicherung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgb_11, § 26, 215996, 217622, 3ea35ac49ff03b68a865d16303a7a95995f5e3ade770873f17e9d43496108965) -->
```xml-slice
<Content><P>(1) Personen, die aus der Versicherungspflicht nach § 20, § 21 oder § 21a Absatz 1 ausgeschieden sind und in den letzten fünf Jahren vor dem Ausscheiden mindestens 24 Monate oder unmittelbar vor dem Ausscheiden mindestens zwölf Monate versichert waren, können sich auf Antrag in der sozialen Pflegeversicherung weiterversichern, sofern für sie keine Versicherungspflicht nach § 23 Abs. 1 eintritt. Dies gilt auch für Personen, deren Familienversicherung nach § 25 erlischt oder nur deswegen nicht besteht, weil die Voraussetzungen des § 25 Abs. 3 vorliegen. Der Antrag ist in den Fällen des Satzes 1 innerhalb von drei Monaten nach Beendigung der Mitgliedschaft, in den Fällen des Satzes 2 nach Beendigung der Familienversicherung oder nach Geburt des Kindes bei der zuständigen Pflegekasse zu stellen.</P><P>(2) Personen, die wegen der Verlegung ihres Wohnsitzes oder gewöhnlichen Aufenthaltes ins Ausland aus der Versicherungspflicht ausscheiden, können sich auf Antrag weiterversichern. Der Antrag ist bis spätestens einen Monat nach Ausscheiden aus der Versicherungspflicht bei der Pflegekasse zu stellen, bei der die Versicherung zuletzt bestand. Die Weiterversicherung erstreckt sich auch auf die nach § 25 versicherten Familienangehörigen oder Lebenspartner, die gemeinsam mit dem Mitglied ihren Wohnsitz oder gewöhnlichen Aufenthalt in das Ausland verlegen. Für Familienangehörige oder Lebenspartner, die im Inland verbleiben, endet die Familienversicherung nach § 25 mit dem Tag, an dem das Mitglied seinen Wohnsitz oder gewöhnlichen Aufenthalt ins Ausland verlegt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 26 Abs. 2** (Personen, die wegen der Verlegung ihres Wohnsitzes oder gewöhnlichen Aufenthaltes ins Ausland aus der Versicherungspflicht ausscheiden, können sich auf Antrag weiterversichern, und die Antragsfrist). The other parts are out of scope: § 26 Abs. 1 (Weiterversicherung nach Ausscheiden aus den §§ 20, 21, 21a mit Vorversicherungszeiten in Monaten und der Dreimonatsfrist), the Familienversicherung extension of Abs. 1 Satz 2, and the Satz 3 and Satz 4 sentences of Abs. 2 (Erstreckung auf Familienangehörige und Lebenspartner und das Ende der Familienversicherung im Inland).

The legal consequence of Abs. 2 Satz 1 (die Weiterversicherung, „können sich … weiterversichern“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 2) | Kind | Role |
|---|---|---|---|
| `auslandsverlegung_ausscheiden` | „Personen, die wegen der Verlegung ihres Wohnsitzes oder gewöhnlichen Aufenthaltes ins Ausland aus der Versicherungspflicht ausscheiden“ | BOOL | `trigger` |
| `antrag_gestellt` | „können sich auf Antrag weiterversichern“ | BOOL | condition in `holds` |
| `antrag_frist_eingehalten` | „Der Antrag ist bis spätestens einen Monat nach Ausscheiden aus der Versicherungspflicht bei der Pflegekasse zu stellen, bei der die Versicherung zuletzt bestand“ | BOOL | condition in `holds` |

No integer element is used. The one-month deadline is a period stated in months, so it is modelled as the Boolean element `antrag_frist_eingehalten` (innerhalb der Frist), not as an integer. The Pflegekasse addressee is part of the same deadline sentence and is kept in that element.

## Verdict rule

- **`Silent`:** `auslandsverlegung_ausscheiden` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `antrag_gestellt` and `antrag_frist_eingehalten` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds (C1), one Negated base case (C3), one Silent base case (C2), and one isolated flip per element from the Holds vector: the trigger (C4, Silent), the application (C5, Negated) and the deadline (C6, Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `antrag_frist_eingehalten` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/versicherte_person.json` (versicherte Person) and `seats/pflegekasse.json` (Pflegekasse) map the same three core fields. The trigger question on each seat names both alternatives of the trigger, Wohnsitz and gewöhnlicher Aufenthalt. The deadline question on each seat names both alternatives of the timing and addressee condition, the one-month period and the Pflegekasse where the insurance last existed.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
