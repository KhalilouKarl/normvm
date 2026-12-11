# AktG § 52 — Nachgründung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 52, 93442, 97132, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Verträge der Gesellschaft mit Gründern oder mit mehr als 10 vom Hundert des Grundkapitals an der Gesellschaft beteiligten Aktionären, nach denen sie vorhandene oder herzustellende Anlagen oder andere Vermögensgegenstände für eine den zehnten Teil des Grundkapitals übersteigende Vergütung erwerben soll, und die in den ersten zwei Jahren seit der Eintragung der Gesellschaft in das Handelsregister geschlossen werden, werden nur mit Zustimmung der Hauptversammlung und durch Eintragung in das Handelsregister wirksam. Ohne die Zustimmung der Hauptversammlung oder die Eintragung im Handelsregister sind auch die Rechtshandlungen zu ihrer Ausführung unwirksam.</P><P>(2) Ein Vertrag nach Absatz 1 bedarf der schriftlichen Form, soweit nicht eine andere Form vorgeschrieben ist. Er ist von der Einberufung der Hauptversammlung an, die über die Zustimmung beschließen soll, in dem Geschäftsraum der Gesellschaft zur Einsicht der Aktionäre auszulegen. Auf Verlangen ist jedem Aktionär unverzüglich eine Abschrift zu erteilen. Die Verpflichtungen nach den Sätzen 2 und 3 entfallen, wenn der Vertrag für denselben Zeitraum über die Internetseite der Gesellschaft zugänglich ist. In der Hauptversammlung ist der Vertrag zugänglich zu machen. Der Vorstand hat ihn zu Beginn der Verhandlung zu erläutern. Der Niederschrift ist er als Anlage beizufügen.</P><P>(3) Vor der Beschlußfassung der Hauptversammlung hat der Aufsichtsrat den Vertrag zu prüfen und einen schriftlichen Bericht zu erstatten (Nachgründungsbericht). Für den Nachgründungsbericht gilt sinngemäß § 32 Abs. 2 und 3 über den Gründungsbericht.</P><P>(4) Außerdem hat vor der Beschlußfassung eine Prüfung durch einen oder mehrere Gründungsprüfer stattzufinden. § 33 Abs. 3 bis 5, §§ 34, 35 über die Gründungsprüfung gelten sinngemäß. Unter den Voraussetzungen des § 33a kann von einer Prüfung durch Gründungsprüfer abgesehen werden.</P><P>(5) Der Beschluß der Hauptversammlung bedarf einer Mehrheit, die mindestens drei Viertel des bei der Beschlußfassung vertretenen Grundkapitals umfaßt. Wird der Vertrag im ersten Jahr nach der Eintragung der Gesellschaft in das Handelsregister geschlossen, so müssen außerdem die Anteile der zustimmenden Mehrheit mindestens ein Viertel des gesamten Grundkapitals erreichen. Die Satzung kann an Stelle dieser Mehrheiten größere Kapitalmehrheiten und weitere Erfordernisse bestimmen.</P><P>(6) Nach Zustimmung der Hauptversammlung hat der Vorstand den Vertrag zur Eintragung in das Handelsregister anzumelden. Der Anmeldung ist der Vertrag mit dem Nachgründungsbericht und dem Bericht der Gründungsprüfer mit den urkundlichen Unterlagen beizufügen. Wird nach Absatz 4 Satz 3 von einer externen Gründungsprüfung abgesehen, gilt § 37a entsprechend.</P><P>(7) Bestehen gegen die Eintragung Bedenken, weil die Gründungsprüfer erklären oder weil es offensichtlich ist, daß der Nachgründungsbericht unrichtig oder unvollständig ist oder den gesetzlichen Vorschriften nicht entspricht oder daß die für die zu erwerbenden Vermögensgegenstände gewährte Vergütung unangemessen hoch ist, so kann das Gericht die Eintragung ablehnen. Enthält die Anmeldung die Erklärung nach § 37a Abs. 1 Satz 1, gilt § 38 Abs. 3 entsprechend.</P><P>(8) Einzutragen sind der Tag des Vertragsschlusses und der Zustimmung der Hauptversammlung sowie der oder die Vertragspartner der Gesellschaft.</P><P>(9) Vorstehende Vorschriften gelten nicht, wenn der Erwerb der Vermögensgegenstände im Rahmen der laufenden Geschäfte der Gesellschaft, in der Zwangsvollstreckung oder an der Börse erfolgt.</P><P>(10) (weggefallen)</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 52 Abs. 1 Satz 1** (Verträge der Gesellschaft mit Gründern oder mit mehr als 10 vom Hundert beteiligten Aktionären, die Anlagen oder andere Vermögensgegenstände für eine den zehnten Teil des Grundkapitals übersteigende Vergütung betreffen und in den ersten zwei Jahren seit der Eintragung geschlossen werden). The Abs. 9 exception (`Vorstehende Vorschriften gelten nicht, wenn ...`) is modelled as the Boolean exception `excluded_abs9_case`. Satz 2 (Unwirksamkeit der Rechtshandlungen) is a consequence and is not modelled.

Out of scope: Abs. 2 (Form, Auslegung, Internetseite), Abs. 3 and 4 (Nachgründungsbericht, Gründungsprüfung), Abs. 5 (Mehrheitserfordernisse), Abs. 6 (Anmeldung), Abs. 7 (Ablehnung der Eintragung), Abs. 8 (Eintragungsinhalt), Abs. 10 (weggefallen).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `acquisition_contract` (trigger) | BOOL | `Verträge der Gesellschaft ... nach denen sie ... Anlagen oder andere Vermögensgegenstände ... erwerben soll` | `acquisitionContract` |
| `counterparty_founder_or_major_shareholder` | BOOL | `mit Gründern oder mit mehr als 10 vom Hundert des Grundkapitals an der Gesellschaft beteiligten Aktionären` (both alternatives in one element) | `counterpartyFounderOrMajorShareholder` |
| `compensation_exceeds_tenth_of_capital` | BOOL | `für eine den zehnten Teil des Grundkapitals übersteigende Vergütung` | `compensationExceedsTenthOfCapital` |
| `concluded_within_first_two_years` | BOOL | `die in den ersten zwei Jahren seit der Eintragung der Gesellschaft in das Handelsregister geschlossen werden` | `concludedWithinFirstTwoYears` |
| `excluded_abs9_case` | BOOL | `im Rahmen der laufenden Geschäfte der Gesellschaft, in der Zwangsvollstreckung oder an der Börse erfolgt` (Abs. 9 exception) | `excludedAbs9Case` |

No element is an integer: the slice states the share capital only as a fraction (one tenth) and the period only in years. Per the element rules, the fraction and the two-year period are modelled as BOOL conditions. The consequence (`nur mit Zustimmung der Hauptversammlung ... wirksam`) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met and the Abs. 9 exception does not apply.

## Verdict rule

- **`Holds`:** the trigger holds, the counterparty, compensation and two-year conditions hold, and `excluded_abs9_case` does not hold.
- **`Negated`:** the trigger holds but at least one condition fails, or the Abs. 9 exception applies.
- **`Silent`:** the trigger fails. The contract is not an acquisition contract, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS52`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same acquisition contract with all conditions met, `Holds`, versus the same contract with the Abs. 9 exception present, `Negated`. Only `excluded_abs9_case` differs.
- `holds_requires_all_elements`: `Holds` forces every condition and the absence of the exception.
- `silent_requires_no_acquisition`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/gesellschaft.json` (Gesellschaft) and `seats/vertragspartner.json` (Vertragspartner, Gründer oder Aktionär). `tests/mirror_cases.json` holds nine cases: `Holds`, `Negated` (multiple failures), `Silent` (no acquisition contract, all false), `Silent` with the trigger absent and other elements true, `Negated` by the Abs. 9 exception, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the others give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts, with the Abs. 9 exception applied. It does not model the form requirement, the disclosure duties, the audit and report steps, the majority requirements, or the registration procedure. Whether a contract was concluded on a given date, or whether a counterparty holds more than 10 vom Hundert, is taken as an input fact and not established here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
