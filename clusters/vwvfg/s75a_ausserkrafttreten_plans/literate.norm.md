# VwVfG § 75a — Außerkrafttreten des Plans

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 75a, 192535, 193529, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Wird mit der Durchführung des Plans nicht innerhalb von zehn Jahren nach Eintritt der Unanfechtbarkeit begonnen, so tritt er außer Kraft. Dies gilt nicht, wenn der Plan zuvor auf Antrag des Trägers des Vorhabens von der Planfeststellungsbehörde um insgesamt höchstens fünf Jahre verlängert wird.</P><P>(2) Als Beginn der Durchführung des Plans gilt jede erstmals nach außen erkennbare Tätigkeit von mehr als nur geringfügiger Bedeutung zur plangemäßen Verwirklichung des Vorhabens. Eine spätere Unterbrechung der Verwirklichung des Vorhabens berührt den Beginn der Durchführung nicht.</P><P>(3) Vor der Entscheidung nach Absatz 1 ist eine auf den Antrag begrenzte Anhörung nach dem für die Planfeststellung oder für die Plangenehmigung vorgeschriebenen Verfahren durchzuführen. Auf die Entscheidung über die Verlängerung sowie die Anfechtung der Entscheidung sind die Bestimmungen über den Planfeststellungsbeschluss entsprechend anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 75a Abs. 1** (Außerkrafttreten des Plans, wenn mit der Durchführung nicht innerhalb von zehn Jahren nach Eintritt der Unanfechtbarkeit begonnen wird). Satz 1 carries the rule (`Wird mit der Durchführung des Plans nicht innerhalb von zehn Jahren nach Eintritt der Unanfechtbarkeit begonnen, so tritt er außer Kraft.`). Satz 2 (`Dies gilt nicht, wenn der Plan zuvor auf Antrag des Trägers des Vorhabens von der Planfeststellungsbehörde um insgesamt höchstens fünf Jahre verlängert wird.`) is the exception and is modelled as one Boolean element.

Out of scope: Abs. 2 (defines when the Durchführung counts as begun; the input `implementation_not_begun_within_ten_years` takes this fact as given) and Abs. 3 (hearing before the decision on extension, and the application of the Planfeststellungsbeschluss rules to that decision and its challenge).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `plan_unappealable` (trigger) | BOOL | `nach Eintritt der Unanfechtbarkeit` (start of the period) | `planUnappealable` |
| `implementation_not_begun_within_ten_years` | BOOL | `Wird mit der Durchführung des Plans nicht innerhalb von zehn Jahren ... begonnen` | `implementationNotBegunWithinTenYears` |
| `extended_on_application` | BOOL | `Dies gilt nicht, wenn der Plan zuvor auf Antrag des Trägers des Vorhabens von der Planfeststellungsbehörde um insgesamt höchstens fünf Jahre verlängert wird` (exception) | `extendedOnApplication` |

No element is an integer: the periods of ten and five years are stated in years, so each is carried by a Boolean element (`innerhalb der Frist`, `um insgesamt höchstens fünf Jahre verlängert`). The consequence (`tritt er außer Kraft`) is not an input element. `Holds` means that the expiry condition of Abs. 1 is met.

## Verdict rule

- **`Holds`:** the trigger holds, `implementation_not_begun_within_ten_years` holds, and `extended_on_application` does not hold (`holds` = `all` of the two positive elements and `not` of the exception).
- **`Negated`:** the trigger holds but implementation has begun within the period, or the extension exception applies.
- **`Silent`:** the trigger fails. The plan is not yet unappealable, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS75a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same plan with all conditions met, `Holds`, versus the same plan with the extension exception present, `Negated`. Only `extended_on_application` differs.
- `holds_requires_all_elements`: `Holds` forces both positive conditions and the absence of the exception.
- `silent_requires_unappealable`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/vorhabentraeger.json` (Träger des Vorhabens) and `seats/planfeststellungsbehoerde.json` (Planfeststellungsbehörde). Each seat question for the extension element carries the full statutory alternative (Antrag des Trägers, Verlängung, höchstens fünf Jahre). `tests/mirror_cases.json` holds seven cases with distinct input vectors: `Holds`, `Negated` (multiple failures), `Silent` (all false), `Silent` with the trigger flipped, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`), plus `Silent` with the extension present.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model when implementation counts as begun (Abs. 2), the procedure for the decision on extension (Abs. 3), or the legal consequences of expiry.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
