# SGB 3 § 52 — Förderungsberechtigte junge Menschen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgb_3, § 52, 182384, 184427, d2b9c815c462ea1ef24326b859d502a39e916b0f76fe6072a680720c68043a1a) -->
```xml-slice
<Content><P>(1) Förderungsberechtigt sind junge Menschen, <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>bei denen die berufsvorbereitende Bildungsmaßnahme zur Vorbereitung auf eine Berufsausbildung oder, wenn die Aufnahme einer Berufsausbildung wegen in ihrer Person liegender Gründe nicht möglich ist, zur beruflichen Eingliederung erforderlich ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA>die die Vollzeitschulpflicht nach den Gesetzen der Länder erfüllt haben und</LA></DD><DT>3.</DT><DD Font="normal"><LA>deren Fähigkeiten erwarten lassen, dass sie das Ziel der Maßnahme erreichen.</LA></DD></DL></P><P>(2) Ausländerinnen und Ausländer sind förderungsberechtigt, wenn die Voraussetzungen nach Absatz 1 vorliegen und sie eine Erwerbstätigkeit ausüben dürfen oder ihnen eine Erwerbstätigkeit erlaubt werden kann. Zudem müssen Ausländerinnen und Ausländer, die zum Zeitpunkt der Entscheidung über die Förderberechtigung eine Aufenthaltsgestattung nach dem Asylgesetz besitzen, <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>sich seit mindestens 15 Monaten erlaubt, gestattet oder geduldet im Bundesgebiet aufhalten und</LA></DD><DT>2.</DT><DD Font="normal"><LA>schulische Kenntnisse und Kenntnisse der deutschen Sprache besitzen, die einen erfolgreichen Übergang in eine Berufsausbildung erwarten lassen.</LA></DD></DL>Gestattete Ausländerinnen oder Ausländer, die vor dem 1. August 2019 in das Bundesgebiet eingereist sind, müssen sich abweichend von Satz 2 Nummer 1 seit mindestens drei Monaten erlaubt, gestattet oder geduldet dort aufhalten. Für Ausländerinnen und Ausländer, die zum Zeitpunkt der Entscheidung über die Förderberechtigung eine Duldung besitzen, gilt Satz 2 mit der Maßgabe, dass abweichend von Nummer 1 ihre Abschiebung seit mindestens neun Monaten ausgesetzt ist. Für geduldete Ausländerinnen oder Ausländer, die vor dem 1. August 2019 in das Bundesgebiet eingereist sind, muss abweichend von Satz 4 ihre Abschiebung seit mindestens drei Monaten ausgesetzt sein.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 52 Abs. 1** (Förderungsberechtigung junger Menschen, Nummern 1 bis 3). Out of scope: § 52 Abs. 2 (Ausländerinnen und Ausländer mit Aufenthaltsgestattung, Duldung und den Fristen in Satz 2 bis 6). The legal consequence („sind förderungsberechtigt“) is not an element; `holds` already means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `berufsvorbereitung_erforderlich` | „junge Menschen, bei denen die berufsvorbereitende Bildungsmaßnahme zur Vorbereitung auf eine Berufsausbildung oder, wenn die Aufnahme einer Berufsausbildung wegen in ihrer Person liegender Gründe nicht möglich ist, zur beruflichen Eingliederung erforderlich ist“ (Nr. 1) | BOOL | `trigger` and condition in `holds` |
| `vollzeitschulpflicht_erfuellt` | „die die Vollzeitschulpflicht nach den Gesetzen der Länder erfüllt haben“ (Nr. 2) | BOOL | condition in `holds` |
| `zielerreichung_erwartet` | „deren Fähigkeiten erwarten lassen, dass sie das Ziel der Maßnahme erreichen“ (Nr. 3) | BOOL | condition in `holds` |

Modelling notes: the Nr. 1 clause combines the two alternatives „Vorbereitung auf eine Berufsausbildung“ and „berufliche Eingliederung“ (the latter when a training start is not possible for reasons lying in the person) into one element, because the text states one requirement with two purposes. The slice states no number in Abs. 1, so no integer element is used. The element Nr. 1 is used as `trigger`, because the slice limits the group of persons to those for whom the measure is required; this is a modelling choice, and the other reading (the group „junge Menschen“ as the trigger) would require a presupposition element, which is not modelled.

## Verdict rule

- **`Silent`:** `berufsvorbereitung_erforderlich` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `vollzeitschulpflicht_erfuellt` and `zielerreichung_erwartet` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Negated, two Silent, and one isolated flip per element from the Holds vector (trigger flip → Silent, the two condition flips → Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `vollzeitschulpflicht_erfuellt` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/agentur_fuer_arbeit.json` (entscheidende Stelle) and `seats/junger_mensch.json` (antragstellende Person) map the same three core fields. The trigger question on each seat names both alternatives of Nr. 1 („Vorbereitung auf eine Berufsausbildung“ and „berufliche Eingliederung“). The schooling question names the Vollzeitschulpflicht under the laws of the Länder; the goal question names the Fähigkeiten and the Ziel der Maßnahme.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
