# AktG § 56 — Keine Zeichnung eigener Aktien. Aktienübernahme für Rechnung der Gesellschaft oder durch ein abhängiges oder in Mehrheitsbesitz stehendes Unternehmen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 56, 101186, 102568, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Gesellschaft darf keine eigenen Aktien zeichnen.</P><P>(2) Ein abhängiges Unternehmen darf keine Aktien der herrschenden Gesellschaft, ein in Mehrheitsbesitz stehendes Unternehmen keine Aktien der an ihm mit Mehrheit beteiligten Gesellschaft als Gründer oder Zeichner oder in Ausübung eines bei einer bedingten Kapitalerhöhung eingeräumten Umtausch- oder Bezugsrechts übernehmen. Ein Verstoß gegen diese Vorschrift macht die Übernahme nicht unwirksam.</P><P>(3) Wer als Gründer oder Zeichner oder in Ausübung eines bei einer bedingten Kapitalerhöhung eingeräumten Umtausch- oder Bezugsrechts eine Aktie für Rechnung der Gesellschaft oder eines abhängigen oder in Mehrheitsbesitz stehenden Unternehmens übernommen hat, kann sich nicht darauf berufen, daß er die Aktie nicht für eigene Rechnung übernommen hat. Er haftet ohne Rücksicht auf Vereinbarungen mit der Gesellschaft oder dem abhängigen oder in Mehrheitsbesitz stehenden Unternehmen auf die volle Einlage. Bevor er die Aktie für eigene Rechnung übernommen hat, stehen ihm keine Rechte aus der Aktie zu.</P><P>(4) Werden bei einer Kapitalerhöhung Aktien unter Verletzung der Absätze 1 oder 2 gezeichnet, so haftet auch jedes Vorstandsmitglied der Gesellschaft auf die volle Einlage. Dies gilt nicht, wenn das Vorstandsmitglied beweist, daß es kein Verschulden trifft.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 56 Abs. 4** (Haftung der Vorstandsmitglieder bei Zeichnung unter Verletzung von Abs. 1 oder 2 in einer Kapitalerhöhung). Sentence 1 states the liability for a capital increase in which shares are subscribed in violation of Abs. 1 or 2 (`Werden bei einer Kapitalerhöhung Aktien unter Verletzung der Absätze 1 oder 2 gezeichnet`). Sentence 2 carries the exception (`Dies gilt nicht, wenn das Vorstandsmitglied beweist, daß es kein Verschulden trifft.`).

Out of scope: Abs. 1 (`Die Gesellschaft darf keine eigenen Aktien zeichnen.`) and Abs. 2 (prohibition on dependent and majority-owned companies) are not modelled as rules of their own. Abs. 1 or 2 enters only as the single Boolean fact `subscribed_in_violation_abs1_or_abs2`, which covers both prohibitions as alternatives. Abs. 3 (liability of the subscriber for the account of the company) is out of scope. Its liability and the loss of rights are consequences, not inputs.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `capital_increase_shares_subscribed` (trigger) | BOOL | `Werden bei einer Kapitalerhöhung Aktien … gezeichnet` | `capitalIncreaseSharesSubscribed` |
| `subscribed_in_violation_abs1_or_abs2` | BOOL | `unter Verletzung der Absätze 1 oder 2` | `subscribedInViolationAbs1OrAbs2` |
| `board_member_proves_no_fault` | BOOL | `wenn das Vorstandsmitglied beweist, daß es kein Verschulden trifft` (exception, Satz 2) | `boardMemberProvesNoFault` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`haftet auch jedes Vorstandsmitglied … auf die volle Einlage`) is not an input element. `Holds` means that the liability of the board member under Abs. 4 Satz 1 applies. The subject `jedes Vorstandsmitglied` is a presupposition of the input vector and is not an element.

## Verdict rule

- **`Holds`:** the trigger holds, the subscription was made in violation of Abs. 1 or 2, and the board member does not prove the absence of fault (`holds` = `all` of the trigger and the violation, and `not` of the no-fault proof).
- **`Negated`:** the trigger holds but the violation is absent, or the board member proves the absence of fault.
- **`Silent`:** the trigger fails. No shares are subscribed in a capital increase, so Abs. 4 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS56`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same capital-increase subscription in violation of Abs. 1 or 2, `Holds` without the no-fault proof, versus `Negated` with the proof. Only `board_member_proves_no_fault` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the violation, and the absence of the no-fault proof.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/vorstandsmitglied.json` (Vorstandsmitglied, who may invoke the exception) and `seats/gesellschaft_anspruchstellerin.json` (the company as claimant). The violation element's seat question covers both alternatives of Abs. 1 and Abs. 2 in one question.

`tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (no violation), `Negated` (proof of absence of fault), `Negated` (multiple failures), `Silent` (no capital increase, with and without the other facts present), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; the violation flip gives `Negated` in AKTG56-C2; the no-fault flip gives `Negated` in AKTG56-C3).

## Scope and limits

The verdict only states whether the conditions of § 56 Abs. 4 are met in the input facts. It does not decide whether a shares subscription was in fact in violation of Abs. 1 or 2, which is a separate question. It does not model the amount of the contribution owed, the burden of proof procedure, or the liability of the subscriber under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
