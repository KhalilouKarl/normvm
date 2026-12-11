# FamFG § 22 — Antragsrücknahme; Beendigungserklärung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 22, 144492, 145241, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Ein Antrag kann bis zur Rechtskraft der Endentscheidung zurückgenommen werden. Die Rücknahme bedarf nach Erlass der Endentscheidung der Zustimmung der übrigen Beteiligten.</P><P>(2) Eine bereits ergangene, noch nicht rechtskräftige Endentscheidung wird durch die Antragsrücknahme wirkungslos, ohne dass es einer ausdrücklichen Aufhebung bedarf. Das Gericht stellt auf Antrag die nach Satz 1 eintretende Wirkung durch Beschluss fest. Der Beschluss ist nicht anfechtbar.</P><P>(3) Eine Entscheidung über einen Antrag ergeht nicht, soweit sämtliche Beteiligte erklären, dass sie das Verfahren beenden wollen.</P><P>(4) Die Absätze 2 und 3 gelten nicht in Verfahren, die von Amts wegen eingeleitet werden können.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 22 Abs. 1** (Rücknahme des Antrags bis zur Rechtskraft; Zustimmung der übrigen Beteiligten nach Erlass der Endentscheidung). Satz 1 (`Ein Antrag kann bis zur Rechtskraft der Endentscheidung zurückgenommen werden.`) and Satz 2 (`Die Rücknahme bedarf nach Erlass der Endentscheidung der Zustimmung der übrigen Beteiligten.`) are modelled together, because Satz 1 alone gives fewer than three conditions.

Out of scope: Abs. 2 (Wirkungslosigkeit einer noch nicht rechtskräftigen Endentscheidung and the Feststellung by Beschluss), Abs. 3 (Nichtergehen einer Entscheidung bei Erklärung aller Beteiligten, Beendigung des Verfahrens) and Abs. 4 (Ausnahme für Verfahren, die von Amts wegen eingeleitet werden können). The Abs. 4 exception is not modelled, since it applies to Abs. 2 and 3 only.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `application_withdrawn` (trigger) | BOOL | `Ein Antrag … zurückgenommen werden` (the withdrawal itself) | `applicationWithdrawn` |
| `withdrawn_before_rechtskraft` | BOOL | `bis zur Rechtskraft der Endentscheidung` (Satz 1) | `withdrawnBeforeRechtskraft` |
| `decision_issued` | BOOL | `nach Erlass der Endentscheidung` (Satz 2) | `decisionIssued` |
| `other_parties_consented` | BOOL | `der Zustimmung der übrigen Beteiligten` (Satz 2) | `otherPartiesConsented` |

No element is an integer: the slice states no period, amount or count. The consequence of a withdrawal is not an input element.

## Verdict rule

- **`Holds`:** the trigger holds, the withdrawal occurs before Rechtskraft, and either no decision has been issued yet or the other parties consent (`holds` = `all` of the trigger, `withdrawn_before_rechtskraft`, and `any` of `not decision_issued` and `other_parties_consented`).
- **`Negated`:** the trigger holds but the withdrawal is not before Rechtskraft, or a decision has been issued and the other parties do not consent.
- **`Silent`:** the trigger fails. No application is withdrawn, so Abs. 1 is not engaged.

The model treats `Erlass` and `Rechtskraft` as separate facts, as the statute does: Satz 2 applies from the issuing of the decision, while Satz 1 runs until it becomes legally binding.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS22`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same withdrawal after a decision has been issued, with the other parties consenting (`Holds`), versus without that consent (`Negated`). Only `other_parties_consented` differs.
- `holds_requires_all_elements`: `Holds` forces the withdrawal, its timing before Rechtskraft, and, if a decision was issued, the consent.
- `silent_requires_no_withdrawal`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller.json` (Antragsteller) and `seats/anderer_beteiligter.json` (anderer Beteiligter). `tests/mirror_cases.json` holds nine cases: `Holds`, `Negated` (several variants), `Silent` (trigger absent and no withdrawal at all), and one isolated flip per element from the `Holds` vector.

The isolated flip of `decision_issued` from the `Holds` vector gives `Holds`, not `Negated`: without an issued decision, Satz 2 does not require consent, so the consent condition is then irrelevant. This is recorded as case `FAMFG22-C9`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the withdrawal is declared, the effect of a withdrawal on the decision (Abs. 2), the declaration of all parties ending the proceeding (Abs. 3), or the Amts-wegen exception (Abs. 4).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
