# InsO § 133 — Vorsätzliche Benachteiligung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(inso, § 133, 186963, 188603, 0d9d8900a42f7a597979a82f32652bf8ffb6f2c5c52ad03c0f3c75ac8582e9e7) -->
```xml-slice
<Content><P>(1) Anfechtbar ist eine Rechtshandlung, die der Schuldner in den letzten zehn Jahren vor dem Antrag auf Eröffnung des Insolvenzverfahrens oder nach diesem Antrag mit dem Vorsatz, seine Gläubiger zu benachteiligen, vorgenommen hat, wenn der andere Teil zur Zeit der Handlung den Vorsatz des Schuldners kannte. Diese Kenntnis wird vermutet, wenn der andere Teil wußte, daß die Zahlungsunfähigkeit des Schuldners drohte und daß die Handlung die Gläubiger benachteiligte.</P><P>(2) Hat die Rechtshandlung dem anderen Teil eine Sicherung oder Befriedigung gewährt oder ermöglicht, beträgt der Zeitraum nach Absatz 1 Satz 1 vier Jahre.</P><P>(3) Hat die Rechtshandlung dem anderen Teil eine Sicherung oder Befriedigung gewährt oder ermöglicht, welche dieser in der Art und zu der Zeit beanspruchen konnte, tritt an die Stelle der drohenden Zahlungsunfähigkeit des Schuldners nach Absatz 1 Satz 2 die eingetretene. Hatte der andere Teil mit dem Schuldner eine Zahlungsvereinbarung getroffen oder diesem in sonstiger Weise eine Zahlungserleichterung gewährt, wird vermutet, dass er zur Zeit der Handlung die Zahlungsunfähigkeit des Schuldners nicht kannte.</P><P>(4) Anfechtbar ist ein vom Schuldner mit einer nahestehenden Person (§ 138) geschlossener entgeltlicher Vertrag, durch den die Insolvenzgläubiger unmittelbar benachteiligt werden. Die Anfechtung ist ausgeschlossen, wenn der Vertrag früher als zwei Jahre vor dem Eröffnungsantrag geschlossen worden ist oder wenn dem anderen Teil zur Zeit des Vertragsschlusses ein Vorsatz des Schuldners, die Gläubiger zu benachteiligen, nicht bekannt war.</P></Content>
```

## Modelled subsection

This cluster models **Abs. 1 Satz 1** only: the rule that an act of the debtor is contestable when it was performed with intent to disadvantage creditors and the other party knew of that intent. Abs. 1 Satz 2 (presumption of knowledge), Abs. 2 (four-year period for securing or satisfying acts), Abs. 3 and Abs. 4 (related-party contracts) are out of scope and are not modelled here.

## Tatbestand → elements

| Element id | Statutory words (Abs. 1 Satz 1) | Kind | Role |
|---|---|---|---|
| `schuldner_rechtshandlung` | "eine Rechtshandlung, die der Schuldner … vorgenommen hat" | BOOL | trigger (E1) |
| `innerhalb_zehnjahresfrist` | "in den letzten zehn Jahren vor dem Antrag auf Eröffnung des Insolvenzverfahrens oder nach diesem Antrag" | BOOL | condition (E2) |
| `schuldner_benachteiligungsvorsatz` | "mit dem Vorsatz, seine Gläubiger zu benachteiligen" | BOOL | condition (E3) |
| `anderer_teil_kenntnis` | "wenn der andere Teil zur Zeit der Handlung den Vorsatz des Schuldners kannte" | BOOL | condition (E4) |

- The statute states a period in years ("zehn Jahren"). Under this protocol a period in years is modelled as a BOOL element, not an integer, so the window is one element (E2) that covers both alternatives, "vor dem Antrag" and "nach diesem Antrag".
- No amount, day count or rate appears in the modelled subsection, so no integer element is declared.
- Elements are conditions only. The consequence "anfechtbar" is not an element. `Holds` means the consequence of Abs. 1 Satz 1 applies.

## Verdict rule

- **`Holds`:** E1 to E4 all hold. The conditions of Abs. 1 Satz 1 are met.
- **`Negated`:** E1 holds but at least one of E2 to E4 fails.
- **`Silent`:** E1 fails. No debtor act is present, so Abs. 1 Satz 1 is not engaged.

`trigger` is `schuldner_rechtshandlung`. `holds` is `all` four elements.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no debtor act (`factsSilent`), `Silent`.
- `negated_witness`: debtor act within the window with intent, but the other party unaware (`factsUnaware`, 3 of 4), `Negated`.
- `holds_witness`: all four conditions (`factsAnfechtbar`, 4 of 4), `Holds`.
- `boundary_witness`: the single element `anderer_teil_kenntnis` moves the verdict from `Negated` (3 of 4) to `Holds` (4 of 4).
- `holds_requires_all_elements`: structural theorem, `Holds` implies each of the four conditions.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures: one `Holds`, four `Negated` (one isolated flip per condition, plus a multi-failure case), and two `Silent` (trigger flip, and all-false).

## Opposing seats

- `seats/insolvenzverwalter.json`: the insolvency administrator who contests the act.
- `seats/anfechtungsgegner.json`: the other party to the contested act.

Both seats map the same four core fields. The question for E2 covers both alternatives of the window, "vor dem Antrag" and "nach diesem Antrag".

## Scope limits

- Only Abs. 1 Satz 1 is modelled. Abs. 1 Satz 2 (presumption of knowledge), Abs. 2, Abs. 3 and Abs. 4 are out of scope.
- The terms "Vorsatz" and "Kenntnis" are taken as Boolean inputs. This cluster does not decide how they are proven.
- Whether a given act is a "Rechtshandlung" in the sense of the Insolvenzordnung is an input (E1), not a decided question.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
