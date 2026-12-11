# UmwRG § 6 — Fristen, Fristversäumnis

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(umwrg, § 6, 29682, 31449, e531163d8a202e0bfe402a85295595999d1c51c82d98dce82bf75eec61aae0a9) -->
```xml-slice
<Content><P>(1) Eine Person oder eine Vereinigung im Sinne des § 1 Absatz 3 hat innerhalb einer Frist von zehn Wochen ab Klageerhebung die zur Begründung ihrer Klage gegen eine Entscheidung im Sinne von § 1 Absatz 1 Satz 1 oder Absatz 1a Satz 1 oder gegen das jeweilige Unterlassen dieser Entscheidungen dienenden Tatsachen und Beweismittel anzugeben. Erklärungen und Beweismittel, die erst nach Ablauf dieser Frist vorgebracht werden, sind nur zuzulassen, wenn der Kläger die Verspätung genügend entschuldigt. Der Entschuldigungsgrund ist auf Verlangen des Gerichts glaubhaft zu machen. Satz 2 gilt nicht, wenn es mit geringem Aufwand möglich ist, den Sachverhalt auch ohne Mitwirkung des Klägers zu ermitteln. Die Frist nach Satz 1 kann durch den Vorsitzenden oder den Berichterstatter auf Antrag verlängert werden, wenn die Person oder die Vereinigung in dem Verfahren, in dem die angefochtene Entscheidung ergangen ist, keine Möglichkeit der Beteiligung hatte.</P><P>(2) Das Gericht soll im Interesse der Verfahrensbeschleunigung den übrigen Beteiligten mit der Zustellung der Klagebegründung eine angemessene Frist zur Äußerung setzen. Die Frist nach Satz 1 kann durch den Vorsitzenden oder den Berichterstatter auf Antrag verlängert werden.</P><P>(3) Die Absätze 1 und 2 gelten entsprechend für <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Fälle, in denen das gerichtliche Verfahren zur Durchführung eines ergänzenden Verfahrens ausgesetzt wurde und später fortgesetzt wird; die Frist nach Absatz 1 läuft ab Fortsetzung des gerichtlichen Verfahrens; und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Normenkontrollanträge nach § 47 der Verwaltungsgerichtsordnung.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 6 Abs. 1 Satz 2**, the rule that declarations and evidence submitted after the period are admitted only when the delay is sufficiently excused, with the exception in **Satz 4** (Satz 2 does not apply where the facts can be established with little effort without the plaintiff's participation).

Out of scope: Abs. 1 Satz 1 as a duty of content, Abs. 1 Satz 3 (Glaubhaftmachung on request), Abs. 1 Satz 5 (extension of the period on application), Abs. 2 and Abs. 3.

| Element id | Words of the slice | Kind |
|---|---|---|
| `submitted_after_deadline` (trigger) | "innerhalb einer Frist von zehn Wochen ab Klageerhebung" (Satz 1); "Erklärungen und Beweismittel, die erst nach Ablauf dieser Frist vorgebracht werden" (Satz 2) | BOOL |
| `delay_sufficiently_excused` | "sind nur zuzulassen, wenn der Kläger die Verspätung genügend entschuldigt" (Satz 2) | BOOL |
| `fact_finding_low_effort` | "Satz 2 gilt nicht, wenn es mit geringem Aufwand möglich ist, den Sachverhalt auch ohne Mitwirkung des Klägers zu ermitteln" (Satz 4) | BOOL |

Kind note: the period is stated in weeks ("zehn Wochen"). The `DAYS` kind covers only periods stated in days, and no weeks kind exists, so the period is modelled as the BOOL `submitted_after_deadline` (submission after expiry of the period), not as an integer. No number is derived or converted.

## Verdict rule

- **Silent:** `submitted_after_deadline` is false. The rule is not engaged.
- **Holds:** `submitted_after_deadline` is true, `delay_sufficiently_excused` is false and `fact_finding_low_effort` is false. The restriction of Satz 2 applies.
- **Negated:** `submitted_after_deadline` is true and at least one of `delay_sufficiently_excused` or `fact_finding_low_effort` is true. The restriction does not apply.

Manifest form: `trigger` = `submitted_after_deadline`; `holds` = `all[submitted_after_deadline, not delay_sufficiently_excused, not fact_finding_low_effort]`.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no submission after the period.
- `negated_witness`: late submission with a sufficient excuse.
- `holds_witness`: late submission without excuse and without the low-effort exception.
- `boundary_witness`: the excuse element flipped alone, Holds versus Negated.
- `holds_requires_each` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and mirror cases

`seats/klaeger.json` (plaintiff) and `seats/beklagte.json` (defendant / deciding authority) map the same three core fields. The Satz 2 alternatives "Erklärungen" and "Beweismittel" are both named in the trigger questions. `tests/mirror_cases.json` holds six fixtures: Holds, Silent, Negated (excuse), Negated (low-effort exception), Negated (both exceptions), and a Silent case with both exceptions set. Each element is flipped once from the Holds vector (C2, C3, C4).

## Scope limits

- Not decided: whether a given excuse is sufficient. The court's assessment enters as the Boolean `delay_sufficiently_excused`.
- Not decided: whether the facts can be established with little effort. This enters as the Boolean `fact_finding_low_effort`.
- Not modelled: the duty to make a declaration with content (Satz 1), the Glaubhaftmachung of the excuse (Satz 3), the extension of the period (Satz 5), and § 6 Abs. 2 and 3.
- No *Streitstand* is recorded in this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
