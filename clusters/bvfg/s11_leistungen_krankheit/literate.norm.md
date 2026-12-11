# BVFG § 11 — Leistungen bei Krankheit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bvfg, § 11, 26392, 29544, a85b27087d32cd86f2551399430405dc1247cb2441c0d5c0eac1187d9652f238) -->
```xml-slice
<Content><P>(1) Wer als Spätaussiedler aus den Aussiedlungsgebieten innerhalb von zwei Monaten nach dem Verlassen dieser Gebiete im Geltungsbereich dieses Gesetzes seinen ständigen Aufenthalt genommen hat, erhält einmalig Leistungen wie ein Versicherter der gesetzlichen Krankenversicherung, wenn der Leistungsgrund am Tag der Aufenthaltsnahme gegeben ist oder innerhalb von drei Monaten danach eintritt.</P><P>(2) Die Leistungen bei Krankheit nach den §§ 27 bis 43a des Fünften Buches Sozialgesetzbuch sowie Zuschüsse zur Versorgung mit Zahnersatz nach § 55 des Fünften Buches Sozialgesetzbuch und die im Zusammenhang mit diesen Leistungen notwendigen Fahrkosten (§ 60 des Fünften Buches Sozialgesetzbuch) werden längstens für die ersten 78 Wochen von dem Tag der Aufenthaltsnahme im Geltungsbereich dieses Gesetzes an gewährt, die anderen Leistungen bis zum Ablauf der Frist von drei Monaten nach Absatz 1 Satz 1. Auf Mutterschaftsgeld nach § 24i des Fünften Buches Sozialgesetzbuch und auf Krankengeld nach § 24b Absatz 2 Satz 2 und den §§ 44 bis 51 des Fünften Buches Sozialgesetzbuch besteht kein Anspruch.</P><P>(3) Auf eine Leistung nach Absatz 1 besteht kein Anspruch, wenn die Berechtigten hierauf einen Anspruch nach anderen gesetzlichen Vorschriften haben.</P><P>(4) (weggefallen)</P><P>(5) Die Leistungen gewährt die nach § 173 des Fünften Buches Sozialgesetzbuch für die Durchführung der gesetzlichen Krankenversicherung gewählte Krankenkasse. Soweit die Wahl einer Krankenkasse von einem Wohnort abhängig ist, gilt als Wohnort ein Ort in dem Bundesland, das nach § 8 für den Spätaussiedler als Aufnahmeland festgelegt ist oder festgelegt wird. Wird das Wahlrecht nach Satz 1 nicht ausgeübt, wählt das Bundesverwaltungsamt oder eine von ihm benannte Stelle eine Krankenkasse.</P><P>(5a) Berechtigte, die eine Leistung nach den Absätzen 1 bis 4 in Anspruch nehmen, haben dem Leistungserbringer vor Inanspruchnahme der Leistung einen Berechtigungsschein der nach Absatz 5 zuständigen Krankenkasse auszuhändigen. In dringenden Fällen kann der Berechtigungsschein nachgereicht werden. Ärzte, Zahnärzte, Krankenhäuser, Apotheken und sonstige Leistungserbringer haben für Leistungen nach Absatz 1 nur Anspruch auf die Vergütung, die sie erhalten würden, wenn der Spätaussiedler Versicherter der gesetzlichen Krankenversicherung wäre.</P><P>(6) (weggefallen)</P><P>(7) Bei Gewährung der Leistungen gelten die §§ 61 und 62 des Fünften Buches Sozialgesetzbuch über Zuzahlungen und Belastungsgrenze entsprechend. Ferner sind hierbei und bei der Erstattung des Aufwands der Krankenkassen untereinander für den Fall, dass eine Versicherung nicht bei der Krankenkasse zustande kommt, die die Leistungen nach § 11 erbracht hat, das Erste und Zehnte Buch Sozialgesetzbuch entsprechend anzuwenden; für die Erstattung der Krankenkassen untereinander gilt § 103 des Zehnten Buches Sozialgesetzbuch entsprechend.</P><P>(7a) (weggefallen)</P><P>(8) Für Rechtsstreitigkeiten auf Grund der Vorschriften der Absätze 1 bis 7 ist der Rechtsweg zu den Gerichten der Sozialgerichtsbarkeit gegeben.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 11 Abs. 1**. Sentence 1 of Abs. 1 carries the conditions: `Wer als Spätaussiedler aus den Aussiedlungsgebieten innerhalb von zwei Monaten nach dem Verlassen dieser Gebiete im Geltungsbereich dieses Gesetzes seinen ständigen Aufenthalt genommen hat`, and `wenn der Leistungsgrund am Tag der Aufenthaltsnahme gegeben ist oder innerhalb von drei Monaten danach eintritt`. The consequence (`erhält einmalig Leistungen wie ein Versicherter der gesetzlichen Krankenversicherung`) is not an input element.

Out of scope: Abs. 2 (Dauer der Leistungen, Ausschluss von Mutterschaftsgeld und Krankengeld), Abs. 3 (Subsidiarität gegenüber anderen gesetzlichen Ansprüchen), Abs. 5 and 5a (Krankenkasse, Berechtigungsschein, Vergütung), Abs. 7 (Zuzahlungen), Abs. 8 (Rechtsweg). Abs. 4 and 6 are repealed (`weggefallen`).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `spaetaussiedler_aufenthalt` (trigger) | BOOL | `Wer als Spätaussiedler aus den Aussiedlungsgebieten` and `im Geltungsbereich dieses Gesetzes seinen ständigen Aufenthalt genommen hat` | `spaetaussiedlerAufenthalt` |
| `aufenthalt_innerhalb_zwei_monate` | BOOL | `innerhalb von zwei Monaten nach dem Verlassen dieser Gebiete` | `aufenthaltInnerhalbZweiMonate` |
| `leistungsgrund_rechtzeitig` | BOOL | `wenn der Leistungsgrund am Tag der Aufenthaltsnahme gegeben ist oder innerhalb von drei Monaten danach eintritt` | `leistungsgrundRechtzeitig` |

Periods stated in months (`zwei Monaten`, `drei Monaten`) are modelled as BOOL elements (`innerhalb der Frist`), not as integers. No element is an integer: the slice states no euro amount, rate or count for this subsection. The alternative in the last element (`am Tag der Aufenthaltsnahme gegeben` or `innerhalb von drei Monaten danach eingetreten`) is one BOOL, and the seat questions cover both alternatives. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `aufenthalt_innerhalb_zwei_monate` holds and `leistungsgrund_rechtzeitig` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the two-month condition or the benefit-ground condition fails.
- **`Silent`:** the trigger fails. No late repatriate with permanent residence in the Geltungsbereich, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.BvfgS11`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same person with all conditions met, `Holds`, versus the same person whose residence was not taken within two months, `Negated`. Only `aufenthalt_innerhalb_zwei_monate` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/spaetaussiedler.json` (Leistungsberechtigter) and `seats/leistungstraeger.json` (Gegenseite). `tests/mirror_cases.json` holds eight distinct input vectors: `Holds` (all true), `Negated` (both timing conditions failing), three `Silent` vectors where the trigger is false, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the two other flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not establish the facts (dates of leaving the resettlement areas, dates of taking residence, onset of the benefit ground), does not determine which Krankenkasse is responsible, does not model the cross-reference to Abs. 3 or to the other provisions of the Fünftes Buch Sozialgesetzbuch, and does not model the duration limits of Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
