# BGB § 286 — Verzug des Schuldners

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 286, 293644, 295614, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P><FnR ID="BJNR001950896BJNE027902377_BJNR001950896BJNE027903360"/></P><P>(1) Leistet der Schuldner auf eine Mahnung des Gläubigers nicht, die nach dem Eintritt der Fälligkeit erfolgt, so kommt er durch die Mahnung in Verzug. Der Mahnung stehen die Erhebung der Klage auf die Leistung sowie die Zustellung eines Mahnbescheids im Mahnverfahren gleich.</P><P>(2) Der Mahnung bedarf es nicht, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">für die Leistung eine Zeit nach dem Kalender bestimmt ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Leistung ein Ereignis vorauszugehen hat und eine angemessene Zeit für die Leistung in der Weise bestimmt ist, dass sie sich von dem Ereignis an nach dem Kalender berechnen lässt,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">der Schuldner die Leistung ernsthaft und endgültig verweigert,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">aus besonderen Gründen unter Abwägung der beiderseitigen Interessen der sofortige Eintritt des Verzugs gerechtfertigt ist.</LA></DD></DL></P><P>(3) Der Schuldner einer Entgeltforderung kommt spätestens in Verzug, wenn er nicht innerhalb von 30 Tagen nach Fälligkeit und Zugang einer Rechnung oder gleichwertigen Zahlungsaufstellung leistet; dies gilt gegenüber einem Schuldner, der Verbraucher ist, nur, wenn auf diese Folgen in der Rechnung oder Zahlungsaufstellung besonders hingewiesen worden ist. Wenn der Zeitpunkt des Zugangs der Rechnung oder Zahlungsaufstellung unsicher ist, kommt der Schuldner, der nicht Verbraucher ist, spätestens 30 Tage nach Fälligkeit und Empfang der Gegenleistung in Verzug.</P><P>(4) Der Schuldner kommt nicht in Verzug, solange die Leistung infolge eines Umstands unterbleibt, den er nicht zu vertreten hat.</P><P>(5) Für eine von den Absätzen 1 bis 3 abweichende Vereinbarung über den Eintritt des Verzugs gilt § 271a Absatz 1 bis 5 entsprechend.</P></Content>
```

## Modelled subsection

This cluster models **§ 286 Abs. 1** only: the Verzug (default) of the debtor that arises from a reminder (Mahnung) after the due date, when the debtor does not perform. Abs. 1 Satz 2 (equivalence of an action for performance and service of a payment order with a Mahnung) is included inside element E1. Abs. 2 (exceptions to the need for a reminder), Abs. 3 (30-day rule for Entgeltforderungen), Abs. 4 (no default without fault) and Abs. 5 (deviating agreements) are out of scope and are not modelled here.

## Tatbestand → elements

The statutory text of Abs. 1 contains no number, so every element is a BOOL. No integer element is used.

| Element id | Kind | Statutory words (Abs. 1) | Role |
|---|---|---|---|
| `mahnung_erfolgt` (E1) | BOOL | "Mahnung des Gläubigers" (Satz 1); "Der Mahnung stehen die Erhebung der Klage auf die Leistung sowie die Zustellung eines Mahnbescheids im Mahnverfahren gleich" (Satz 2) | **trigger** |
| `mahnung_nach_faelligkeit` (E2) | BOOL | "die nach dem Eintritt der Fälligkeit erfolgt" | holds |
| `leistung_unterbleibt` (E3) | BOOL | "Leistet der Schuldner auf eine Mahnung ... nicht" | holds |

The consequence "kommt er durch die Mahnung in Verzug" is not an element. It is what `Holds` means.

## Verdict rule

- **`Silent`:** E1 is false. No reminder (Mahnung or Satz-2 equivalent) is present, so Abs. 1 is not engaged. This is the `trigger`.
- **`Holds`:** E1, E2 and E3 all hold.
- **`Negated`:** E1 holds, and at least one of E2 or E3 fails.

## Verified witnesses

`core.lean`:
- `silent_witness`: no reminder.
- `negated_witness`: reminder sent before the due date (E2 fails), debtor does not pay.
- `holds_witness`: reminder after the due date (E2 holds), debtor does not pay.
- `boundary_witness`: two cases that differ only in E2 (timing of the reminder). With E2 false the verdict is `Negated`; with E2 true it is `Holds`.
- `holds_requires_all_elements` and `silent_requires_no_reminder` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness` and `export_silent_witness` restate the verdict.

`tests/mirror_cases.json` holds six cases: Holds (C1), Negated (C2 before due date, C3 payment made, C6 before due date and paid), Silent (C4 and C5 without reminder).

## Opposing seats

- `seats/glaeubiger.json` (creditor): asks whether a reminder or equivalent event was made, whether it came after the due date, and whether the debtor did not perform.
- `seats/schuldner.json` (debtor): asks the same three conditions from the debtor's side.

Both seats map exactly the three element ids.

## Scope limits

- Only Abs. 1 is modelled. Abs. 2 to 5 are out of scope.
- The due date itself (Fälligkeit) and the time of a reminder are taken as given facts. This cluster does not model when a claim falls due.
- Abs. 1 is evaluated in isolation. Exceptions in Abs. 2 and Abs. 4 are not part of the verdict.
- No `registers/forks.json` entry is made. That file lies outside this target folder.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
