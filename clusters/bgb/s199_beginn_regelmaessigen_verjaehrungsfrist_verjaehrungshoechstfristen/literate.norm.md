# BGB § 199 — Beginn der regelmäßigen Verjährungsfrist und Verjährungshöchstfristen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 199, 216045, 218025, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Die regelmäßige Verjährungsfrist beginnt, soweit nicht ein anderer Verjährungsbeginn bestimmt ist, mit dem Schluss des Jahres, in dem <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Anspruch entstanden ist und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Gläubiger von den den Anspruch begründenden Umständen und der Person des Schuldners Kenntnis erlangt oder ohne grobe Fahrlässigkeit erlangen müsste.</LA></DD></DL></P><P>(2) Schadensersatzansprüche, die auf der Verletzung des Lebens, des Körpers, der Gesundheit oder der Freiheit beruhen, verjähren ohne Rücksicht auf ihre Entstehung und die Kenntnis oder grob fahrlässige Unkenntnis in 30 Jahren von der Begehung der Handlung, der Pflichtverletzung oder dem sonstigen, den Schaden auslösenden Ereignis an.</P><P>(3) Sonstige Schadensersatzansprüche verjähren <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">ohne Rücksicht auf die Kenntnis oder grob fahrlässige Unkenntnis in zehn Jahren von ihrer Entstehung an und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">ohne Rücksicht auf ihre Entstehung und die Kenntnis oder grob fahrlässige Unkenntnis in 30 Jahren von der Begehung der Handlung, der Pflichtverletzung oder dem sonstigen, den Schaden auslösenden Ereignis an.</LA></DD></DL>Maßgeblich ist die früher endende Frist.</P><P>(3a) Ansprüche, die auf einem Erbfall beruhen oder deren Geltendmachung die Kenntnis einer Verfügung von Todes wegen voraussetzt, verjähren ohne Rücksicht auf die Kenntnis oder grob fahrlässige Unkenntnis in 30 Jahren von der Entstehung des Anspruchs an.</P><P>(4) Andere Ansprüche als die nach den Absätzen 2 bis 3a verjähren ohne Rücksicht auf die Kenntnis oder grob fahrlässige Unkenntnis in zehn Jahren von ihrer Entstehung an.</P><P>(5) Geht der Anspruch auf ein Unterlassen, so tritt an die Stelle der Entstehung die Zuwiderhandlung.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 199 Abs. 1** (Beginn der regelmäßigen Verjährungsfrist). The other subsections of the pinned slice (Abs. 2, Abs. 3, Abs. 3a, Abs. 4 and Abs. 5) are out of scope for this cluster and are not evaluated.

| Element id | Words of the slice (verbatim) | Kind | Role |
|---|---|---|---|
| `claim_arisen` | „der Anspruch entstanden ist“ (Nr. 1) | BOOL | trigger and holds |
| `creditor_knowledge` | „der Gläubiger von den den Anspruch begründenden Umständen und der Person des Schuldners Kenntnis erlangt oder ohne grobe Fahrlässigkeit erlangen müsste“ (Nr. 2) | BOOL | holds |
| `other_start_determined` | „soweit nicht ein anderer Verjährungsbeginn bestimmt ist“ | BOOL | holds (negated) |

The consequence words „mit dem Schluss des Jahres“ are the legal effect the verdict reports as `Holds`. They are not an input element.

No integer element is used: Abs. 1 states no amount, day count or rate.

## Verdict rule

- **`Silent`:** `claim_arisen` is false. The norm is not engaged (`trigger`).
- **`Holds`:** `claim_arisen` and `creditor_knowledge` hold and `other_start_determined` does not hold. The Abs. 1 start rule applies.
- **`Negated`:** `claim_arisen` holds, and either `creditor_knowledge` or `other_start_determined` fails the condition above.

Lean encoding in `export.lean` and `core.lean`:
`if claimArisen then (if creditorKnowledge && !otherStartDetermined then holds else negated) else silent`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: two inputs that differ only in `creditor_knowledge` (false → `Negated`, true → `Holds`).
- `holds_requires_all_elements` and `silent_requires_no_claim` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds eight cases, one per combination of the three elements, so every Holds, Negated, Silent and single-element boundary is covered.

## Opposing seats

- `seats/glaeubiger.json` (creditor, Anspruchsinhaber)
- `seats/schuldner.json` (debtor, Anspruchsgegner)

Both map the same three core fields (`claim_arisen`, `creditor_knowledge`, `other_start_determined`).

## Scope and limits

- Only § 199 Abs. 1 is modelled. Abs. 2 to Abs. 5 (including the 30-year and 10-year periods) are not evaluated.
- No date or year arithmetic is performed. The Boolean inputs stand for the facts the text refers to; the kernel does not compute the calendar year.
- The Vorbehalt „soweit nicht ein anderer Verjährungsbeginn bestimmt ist“ is a Boolean input. Which other start applies is not modelled.
- The notion of „grobe Fahrlässigkeit“ is taken as a Boolean input and is not decided here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
