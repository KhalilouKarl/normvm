# VwGO § 151 — Antrag auf Entscheidung des Gerichts

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 151, 202809, 203168, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>Gegen die Entscheidungen des beauftragten oder ersuchten Richters oder des Urkundsbeamten kann innerhalb von zwei Wochen nach Bekanntgabe die Entscheidung des Gerichts beantragt werden. Der Antrag ist schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle des Gerichts zu stellen. §§ 147 bis 149 gelten entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled rule: the single operative sentence of § 151 (Satz 1 and the form requirement in Satz 2). The norm has no subsections, so the whole slice is modelled apart from the cross-reference in its last sentence.

Out of scope: the cross-reference `§§ 147 bis 149 gelten entsprechend` (the content of §§ 147 to 149 is not in this slice and is not modelled).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `decision_by_delegate` (trigger) | BOOL | `Gegen die Entscheidungen des beauftragten oder ersuchten Richters oder des Urkundsbeamten` | `decisionByDelegate` |
| `within_deadline` | BOOL | `kann innerhalb von zwei Wochen nach Bekanntgabe` | `withinDeadline` |
| `filed_in_form` | BOOL | `Der Antrag ist schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle des Gerichts zu stellen.` | `filedInForm` |

No element is an integer. The slice states the period as `zwei Wochen`, not as a count of days, so the deadline is modelled as the Boolean `within_deadline` ("innerhalb der Frist") and no day count is introduced. The consequence (`die Entscheidung des Gerichts beantragt werden`, that is, the right to apply for a court decision) is not an input element. `Holds` means that the conditions of § 151 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `within_deadline` holds and `filed_in_form` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the deadline or the form condition fails.
- **`Silent`:** the trigger fails. The decision is not one of the commissioned or requested judge or of the clerk, so § 151 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS151`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same decision with the application within the deadline and in form, `Holds`, versus the same decision with the application outside the deadline, `Negated`. Only `within_deadline` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the deadline and the form condition.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (the party applying for the court decision) and `seats/gegenseite.json` (the other party). `tests/mirror_cases.json` holds seven cases: `Holds`, two `Negated` multi-failure and single-flip cases, `Silent` with all conditions absent, `Silent` from a trigger flip of the `Holds` vector, and a `Silent` case where the conditions are present but the trigger is absent.

## Scope and limits

The verdict only states whether the conditions of § 151 are met in the input facts. It does not model how the facts are established, when notification (`Bekanntgabe`) took place, how the deadline is computed, the procedure under §§ 147 to 149 that the cross-reference brings in, or the decision of the court on the application.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
