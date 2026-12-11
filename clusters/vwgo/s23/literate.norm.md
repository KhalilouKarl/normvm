# VwGO § 23 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 23, 27152, 28135, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Die Berufung zum Amt des ehrenamtlichen Richters dürfen ablehnen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Geistliche und Religionsdiener,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Schöffen und andere ehrenamtliche Richter,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Personen, die zwei Amtsperioden lang als ehrenamtliche Richter bei Gerichten der allgemeinen Verwaltungsgerichtsbarkeit tätig gewesen sind,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Ärzte, Krankenpfleger, Hebammen,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Apothekenleiter, die keinen weiteren Apotheker beschäftigen,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">Personen, die die Regelaltersgrenze nach dem Sechsten Buch Sozialgesetzbuch erreicht haben.</LA></DD></DL></P><P>(2) In besonderen Härtefällen kann außerdem auf Antrag von der Übernahme des Amtes befreit werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 23 Abs. 1** (Ablehnungsrecht bei der Berufung zum Amt des ehrenamtlichen Richters). Sentence `Die Berufung zum Amt des ehrenamtlichen Richters dürfen ablehnen` plus the six numbered alternatives form the rule. Abs. 2 (Befreiung in besonderen Härtefällen auf Antrag) is out of scope and is not modelled.

Alternatives Nr. 1 and Nr. 2 are one element because they share the same sentence form (`Geistliche und Religionsdiener,` / `Schöffen und andere ehrenamtliche Richter,`) and the same consequence; each is named in the element label and in the seat question. Nr. 5 keeps its qualifier (`die keinen weiteren Apotheker beschäftigen`) inside its own element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `berufung_zum_amt` (trigger) | BOOL | `Die Berufung zum Amt des ehrenamtlichen Richters` (presupposed by `dürfen ablehnen`) | `berufungZumAmt` |
| `clergy_or_honorary_judge` | BOOL | `Geistliche und Religionsdiener,` (Nr. 1) or `Schöffen und andere ehrenamtliche Richter,` (Nr. 2) | `clergyOrHonoraryJudge` |
| `two_terms_served` | BOOL | `Personen, die zwei Amtsperioden lang als ehrenamtliche Richter bei Gerichten der allgemeinen Verwaltungsgerichtsbarkeit tätig gewesen sind,` (Nr. 3) | `twoTermsServed` |
| `medical_profession` | BOOL | `Ärzte, Krankenpfleger, Hebammen,` (Nr. 4) | `medicalProfession` |
| `pharmacy_head_alone` | BOOL | `Apothekenleiter, die keinen weiteren Apotheker beschäftigen,` (Nr. 5) | `pharmacyHeadAlone` |
| `retirement_age_reached` | BOOL | `Personen, die die Regelaltersgrenze nach dem Sechsten Buch Sozialgesetzbuch erreicht haben.` (Nr. 6) | `retirementAgeReached` |

No element is an integer: the slice states no amount, period in days or count. The period `zwei Amtsperioden` is a BOOL element (`two_terms_served`), as the period is not stated in days. The consequence (`ablehnen`, the right to refuse) is not an input element. `Holds` means that the right to refuse applies.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of the alternatives Nr. 1 to Nr. 6 holds (`holds` = `all` of the trigger and `any` of the five alternatives).
- **`Negated`:** the trigger holds but none of the alternatives holds. Example: `factsNegated` in core.lean.
- **`Silent`:** the trigger fails. No Berufung zum Amt is at issue, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS23`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsHolds` (Nr. 3 present) gives `Holds`; `factsHoldsNoTwoTerms` differs only in `twoTermsServed` and gives `Negated`.
- `silent_with_alternatives_witness`: all alternatives present but no trigger gives `Silent`.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same six core fields: `seats/berufene_person.json` (Berufene Person) and `seats/gericht.json` (Gericht). Each seat question for `clergy_or_honorary_judge` names both alternatives (Nr. 1 and Nr. 2), and the question for `pharmacy_head_alone` names its qualifier.

`tests/mirror_cases.json` holds ten cases: `Holds` (Nr. 3 only), `Holds` (all alternatives), `Silent` (no trigger, no alternative), `Silent` (no trigger, all alternatives), and one isolated flip per element from the `Holds` vector. The trigger flip gives `Silent`, and the flip of Nr. 3 (the only present alternative) gives `Negated`. Flipping an absent alternative (Nr. 1 and 2, Nr. 4, Nr. 5, Nr. 6) on keeps `Holds`, because the alternatives are disjunctive and each further alternative is an additional ground.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model Abs. 2 (Befreiung in besonderen Härtefällen), the procedure for an application or the exercise of the right to refuse, the content of the cited Sozialgesetzbuch provisions, or the legal consequences of a refusal.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
