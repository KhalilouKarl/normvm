# AktG § 46 — Verantwortlichkeit der Gründer

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 46, 86826, 88704, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Gründer sind der Gesellschaft als Gesamtschuldner verantwortlich für die Richtigkeit und Vollständigkeit der Angaben, die zum Zwecke der Gründung der Gesellschaft über Übernahme der Aktien, Einzahlung auf die Aktien, Verwendung eingezahlter Beträge, Sondervorteile, Gründungsaufwand, Sacheinlagen und Sachübernahmen gemacht worden sind. Sie sind ferner dafür verantwortlich, daß eine zur Annahme von Einzahlungen auf das Grundkapital bestimmte Stelle (§ 54 Abs. 3) hierzu geeignet ist und daß die eingezahlten Beträge zur freien Verfügung des Vorstands stehen. Sie haben, unbeschadet der Verpflichtung zum Ersatz des sonst entstehenden Schadens, fehlende Einzahlungen zu leisten und eine Vergütung, die nicht unter den Gründungsaufwand aufgenommen ist, zu ersetzen.</P><P>(2) Wird die Gesellschaft von Gründern durch Einlagen, Sachübernahmen oder Gründungsaufwand vorsätzlich oder aus grober Fahrlässigkeit geschädigt, so sind ihr alle Gründer als Gesamtschuldner zum Ersatz verpflichtet.</P><P>(3) Von diesen Verpflichtungen ist ein Gründer befreit, wenn er die die Ersatzpflicht begründenden Tatsachen weder kannte noch bei Anwendung der Sorgfalt eines ordentlichen Geschäftsmanns kennen mußte.</P><P>(4) Entsteht der Gesellschaft ein Ausfall, weil ein Aktionär zahlungsunfähig oder unfähig ist, eine Sacheinlage zu leisten, so sind ihr zum Ersatz als Gesamtschuldner die Gründer verpflichtet, welche die Beteiligung des Aktionärs in Kenntnis seiner Zahlungsunfähigkeit oder Leistungsunfähigkeit angenommen haben.</P><P>(5) Neben den Gründern sind in gleicher Weise Personen verantwortlich, für deren Rechnung die Gründer Aktien übernommen haben. Sie können sich auf ihre eigene Unkenntnis nicht wegen solcher Umstände berufen, die ein für ihre Rechnung handelnder Gründer kannte oder kennen mußte.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 46 Abs. 4** (Haftung der Gründer, wenn ein Aktionär wegen Zahlungs- oder Leistungsunfähigkeit eine Sacheinlage nicht leisten kann). Abs. 4 is the only subsection modelled here. Abs. 1 (Verantwortlichkeit für Angaben und Einzahlungen), Abs. 2 (Schadensersatz bei Einlagen, Sachübernahmen oder Gründungsaufwand), Abs. 3 (Befreiung eines Gründers) and Abs. 5 (Verantwortlichkeit für Rechnung Dritter) are out of scope.

The operative clause of Abs. 4 is `Entsteht der Gesellschaft ein Ausfall, weil ein Aktionär zahlungsunfähig oder unfähig ist, eine Sacheinlage zu leisten, so sind ihr zum Ersatz als Gesamtschuldner die Gründer verpflichtet, welche die Beteiligung des Aktionärs in Kenntnis seiner Zahlungsunfähigkeit oder Leistungsunfähigkeit angenommen haben.`

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `shortfall_arises` (trigger) | BOOL | `Entsteht der Gesellschaft ein Ausfall` | `shortfallArises` |
| `shortfall_by_shareholder_incapacity` | BOOL | `weil ein Aktionär zahlungsunfähig oder unfähig ist, eine Sacheinlage zu leisten` | `shortfallByShareholderIncapacity` |
| `founder_accepted_with_knowledge` | BOOL | `welche die Beteiligung des Aktionärs in Kenntnis seiner Zahlungsunfähigkeit oder Leistungsunfähigkeit angenommen haben` | `founderAcceptedWithKnowledge` |

The causal word `weil` is modelled as the joint presence of the trigger and the incapacity element. The model does not test the causation separately. No element is an integer: the slice states no amount, period or count. The consequence (`so sind ihr ... verpflichtet`, `zum Ersatz als Gesamtschuldner`) is not an input element. `Holds` means that the conditions of Abs. 4 are met.

## Verdict rule

- **`Holds`:** `shortfall_arises`, `shortfall_by_shareholder_incapacity` and `founder_accepted_with_knowledge` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the shortfall arises but the incapacity or the founder's knowledge does not hold. Example: `Negated` with the founder's knowledge absent (`factsNoKnowledge`).
- **`Silent`:** the trigger fails. No shortfall arises, so Abs. 4 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS46`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same shortfall with incapacity present and founder knowledge present, `Holds`, versus the same shortfall with the founder's knowledge absent, `Negated`. Only `founder_accepted_with_knowledge` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_shortfall`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/gesellschaft.json` (Gesellschaft) and `seats/gruender.json` (Gründer). The question on the incapacity element covers both statutory alternatives, `zahlungsunfähig` and `unfähig, eine Sacheinlage zu leisten`, in one question. `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (multiple failures), `Silent` (no shortfall, all false), the trigger flip from `Holds` (`Silent`), and one isolated flip for each of the other two elements from `Holds` (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 4 are met in the input facts. It does not model how the facts are established, the amount of the shortfall, the Gesamtschuldner allocation among founders, or the defence in Abs. 3 or the rules in Abs. 1 and 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
