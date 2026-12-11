# BeamtStG § 26 — Dienstunfähigkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(beamtstg, § 26, 51154, 53016, 56ceea477290b7661e34024ab4e9dc7a721782030864a4a365e74df2dfc07e8c) -->
```xml-slice
<Content><P>(1) Beamtinnen auf Lebenszeit und Beamte auf Lebenszeit sind in den Ruhestand zu versetzen, wenn sie wegen ihres körperlichen Zustands oder aus gesundheitlichen Gründen zur Erfüllung ihrer Dienstpflichten dauernd unfähig (dienstunfähig) sind. Als dienstunfähig kann auch angesehen werden, wer infolge Erkrankung innerhalb eines Zeitraums von sechs Monaten mehr als drei Monate keinen Dienst getan hat und keine Aussicht besteht, dass innerhalb einer Frist, deren Bestimmung dem Landesrecht vorbehalten bleibt, die Dienstfähigkeit wieder voll hergestellt ist. In den Ruhestand wird nicht versetzt, wer anderweitig verwendbar ist. Für Gruppen von Beamtinnen und Beamten können besondere Voraussetzungen für die Dienstunfähigkeit durch Landesrecht geregelt werden.</P><P>(2) Eine anderweitige Verwendung ist möglich, wenn der Beamtin oder dem Beamten ein anderes Amt derselben oder einer anderen Laufbahn übertragen werden kann. In den Fällen des Satzes 1 ist die Übertragung eines anderen Amtes ohne Zustimmung zulässig, wenn das neue Amt zum Bereich desselben Dienstherrn gehört, es mit mindestens demselben Grundgehalt verbunden ist wie das bisherige Amt und wenn zu erwarten ist, dass die gesundheitlichen Anforderungen des neuen Amtes erfüllt werden. Beamtinnen und Beamte, die nicht die Befähigung für die andere Laufbahn besitzen, haben an Qualifizierungsmaßnahmen für den Erwerb der neuen Befähigung teilzunehmen.</P><P>(3) Zur Vermeidung der Versetzung in den Ruhestand kann der Beamtin oder dem Beamten unter Beibehaltung des übertragenen Amtes ohne Zustimmung auch eine geringerwertige Tätigkeit im Bereich desselben Dienstherrn übertragen werden, wenn eine anderweitige Verwendung nicht möglich ist und die Wahrnehmung der neuen Aufgabe unter Berücksichtigung der bisherigen Tätigkeit zumutbar ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 26 Abs. 1** — the Grundtatbestand of retirement for permanent incapacity (dauernde Dienstunfähigkeit) and its exclusion for anderweitig verwendbare Beamte. Out of scope: the Abs. 1 sentence that treats incapacity from illness over a six-month period (more than three months without service) with its Landesfrist, the Abs. 1 sentence reserving special conditions to Landesrecht, § 26 Abs. 2 (anderweitige Verwendung durch Amtsübertragung) and § 26 Abs. 3 (geringerwertige Tätigkeit). The period sentence is not modelled because its figures are months, which this protocol does not count as integers.

| Element id | Statutory words (Abs. 1) | Role |
|---|---|---|
| `auf_lebenszeit` | „Beamtinnen auf Lebenszeit und Beamte auf Lebenszeit“ | trigger (false → Silent) |
| `gesundheitlich_bedingt` | „wegen ihres körperlichen Zustands oder aus gesundheitlichen Gründen“ | condition (BOOL) |
| `dauernd_dienstunfaehig` | „zur Erfüllung ihrer Dienstpflichten dauernd unfähig (dienstunfähig) sind“ | condition (BOOL) |
| `anderweitig_verwendbar` | „In den Ruhestand wird nicht versetzt, wer anderweitig verwendbar ist.“ | negated condition (`not`) |

No integer elements: Abs. 1 states no number. The period figures in Satz 2 are out of scope.

## Verdict rule

- **Silent:** `auf_lebenszeit` is false. The norm is not engaged.
- **Holds:** `auf_lebenszeit` ∧ `gesundheitlich_bedingt` ∧ `dauernd_dienstunfaehig` ∧ ¬`anderweitig_verwendbar`.
- **Negated:** otherwise.

`export.lean` implements this rule with the same argument order as `manifest.json`.

## Witnesses

`core.lean`:
- `silent_witness`: not a lifetime civil servant.
- `negated_witness`: lifetime civil servant, health-related permanent incapacity, but deployable elsewhere.
- `holds_witness`: lifetime civil servant, health-related permanent incapacity, not deployable elsewhere.
- `boundary_witness`: the two Holds and Negated vectors differ only in `anderweitig_verwendbar`.
- `holds_requires_all_elements` and `silent_requires_no_lifetime_tenure` as structural lemmas.

`tests/mirror_cases.json` holds seven vectors: Holds, Negated and Silent, plus an isolated flip of each element from the Holds vector.

## Opposing seats

`seats/dienstherr.json` (the employer) and `seats/beamtin_beamter.json` (the civil servant) map the same four core fields. Each seat question covers every alternative of its element: both „körperlichen Zustands“ and „gesundheitlichen Gründen“ for `gesundheitlich_bedingt`.

## Scope limits

- Only § 26 Abs. 1 is modelled. The Ruhestand consequence itself is the `Holds` verdict, not an input.
- The word „dienstunfähig“ is treated as the same condition as „dauernd unfähig“; the statute gives it as a parenthetical.
- Landesrecht (the Landesfrist and the reservation for Beamtengruppen) is not modelled.

## Classification note

- `domain_id` is set to `social_labor` for civil service retirement law. This is a classification choice and may be revisited.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
