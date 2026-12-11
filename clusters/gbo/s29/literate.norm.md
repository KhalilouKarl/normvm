# GBO § 29 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(gbo, § 29, 40652, 41733, 746ad30ec61a9438cd1ba098655a3329a37d0272d04db8f042c05383ec282ebc) -->
```xml-slice
<Content><P>(1) Eine Eintragung soll nur vorgenommen werden, wenn die Eintragungsbewilligung oder die sonstigen zu der Eintragung erforderlichen Erklärungen durch öffentliche oder öffentlich beglaubigte Urkunden nachgewiesen werden. Andere Voraussetzungen der Eintragung bedürfen, soweit sie nicht bei dem Grundbuchamt offenkundig sind, des Nachweises durch öffentliche Urkunden.</P><P>(2) (weggefallen)</P><P>(3) Erklärungen oder Ersuchen einer Behörde, auf Grund deren eine Eintragung vorgenommen werden soll, sind zu unterschreiben und mit Siegel oder Stempel zu versehen. Anstelle der Siegelung kann maschinell ein Abdruck des Dienstsiegels eingedruckt oder aufgedruckt werden.</P><P>(4) Der Form des Absatzes 1 genügt auch der beglaubigte Ausdruck oder die beglaubigte Abschrift eines elektronischen Dokuments, das den Voraussetzungen des § 137 Absatz 1 entspricht. Der Form des Absatzes 3 Satz 1 genügt auch der beglaubigte Ausdruck oder die beglaubigte Abschrift eines elektronischen Dokuments, das den Voraussetzungen des § 137 Absatz 2 entspricht.</P></Content>
```

## Tatbestand → elements

Modelled subsection: § 29 Absatz 1 (Satz 1 and Satz 2). Out of scope: Absatz 2 (weggefallen), Absatz 3 (Erklärungen oder Ersuchen einer Behörde, Siegel oder Stempel) and Absatz 4 (elektronische Dokumente nach § 137).

| Element id | Statutory words (verbatim from the slice) |
|---|---|
| `registration_sought` (trigger) | "Eine Eintragung soll nur vorgenommen werden" |
| `declarations_by_public_document` | "die Eintragungsbewilligung oder die sonstigen zu der Eintragung erforderlichen Erklärungen durch öffentliche oder öffentlich beglaubigte Urkunden nachgewiesen werden" |
| `other_requirements_evident_or_proved` | "Andere Voraussetzungen der Eintragung bedürfen, soweit sie nicht bei dem Grundbuchamt offenkundig sind, des Nachweises durch öffentliche Urkunden" |

Notes on the mapping:
- `registration_sought` is the trigger. When it is false, the norm is not engaged (Silent).
- `declarations_by_public_document` covers both alternatives in the first sentence: "öffentliche" and "öffentlich beglaubigte" Urkunden.
- `other_requirements_evident_or_proved` covers both alternatives in the second sentence: a requirement that is "offenkundig" at the Grundbuchamt, or one proved "durch öffentliche Urkunden". The element is true when every other requirement falls under one of the two alternatives.
- No integer element is modelled, because the slice states no number.

## Verdict rule

- Trigger false (`registration_sought` = false): **Silent**.
- Trigger true and both proof elements true: **Holds**.
- Trigger true and at least one proof element false: **Negated**.

## Witnesses (`core.lean`)

- `silent_witness`: no registration sought.
- `negated_witness`: declarations not proved by public document, other requirements met.
- `holds_witness`: all three elements true.
- `boundary_witness`: two of three versus three of three elements, differing only in `declarations_by_public_document`, with verdicts Negated and Holds.
- `holds_requires_all_elements` and `silent_requires_no_registration` as structural theorems.

## Scope limits

Only Absatz 1 is modelled. The consequence of the norm is not an input. The element list contains conditions only.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
