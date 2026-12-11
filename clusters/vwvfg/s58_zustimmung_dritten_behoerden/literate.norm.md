# VwVfG § 58 — Zustimmung von Dritten und Behörden

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 58, 144041, 144518, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Ein öffentlich-rechtlicher Vertrag, der in Rechte eines Dritten eingreift, wird erst wirksam, wenn der Dritte schriftlich zustimmt.</P><P>(2) Wird anstatt eines Verwaltungsaktes, bei dessen Erlass nach einer Rechtsvorschrift die Genehmigung, die Zustimmung oder das Einvernehmen einer anderen Behörde erforderlich ist, ein Vertrag geschlossen, so wird dieser erst wirksam, nachdem die andere Behörde in der vorgeschriebenen Form mitgewirkt hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 58 Abs. 2** (Vertrag anstelle eines Verwaltungsaktes, bei dem die Genehmigung, Zustimmung oder das Einvernehmen einer anderen Behörde erforderlich ist). Abs. 2 Satz 1 carries the conditions of the rule (`Wird anstatt eines Verwaltungsaktes, bei dessen Erlass nach einer Rechtsvorschrift die Genehmigung, die Zustimmung oder das Einvernehmen einer anderen Behörde erforderlich ist, ein Vertrag geschlossen`). The consequence clause (`so wird dieser erst wirksam, nachdem die andere Behörde in der vorgeschriebenen Form mitgewirkt hat`) supplies the participation condition.

Out of scope: Abs. 1 (contract affecting the rights of a third party, written consent of the third party). Abs. 1 has only two conditions, which yield at most four distinct input vectors, so it cannot supply the six distinct test vectors required by the protocol without inventing elements. Abs. 1 is left for a separate cluster.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `contract_instead_of_act` (trigger) | BOOL | `Wird anstatt eines Verwaltungsaktes` … `ein Vertrag geschlossen` | `contractInsteadOfAct` |
| `other_authority_approval_required` | BOOL | `bei dessen Erlass nach einer Rechtsvorschrift die Genehmigung, die Zustimmung oder das Einvernehmen einer anderen Behörde erforderlich ist` | `approvalRequired` |
| `other_authority_participated_prescribed_form` | BOOL | `nachdem die andere Behörde in der vorgeschriebenen Form mitgewirkt hat` | `authorityParticipated` |

No element is an integer: the slice states no amount, period or count. The three alternatives of the approval element (Genehmigung, Zustimmung, Einvernehmen) are one Boolean condition: the element is true when at least one of them is required. The effectiveness clause (`wird dieser erst wirksam`) is the legal consequence and is not an input element. `Holds` means that the cited conditions of Abs. 2 are met in the input facts; it does not by itself state that a particular contract is effective.

## Verdict rule

- **`Holds`:** `contract_instead_of_act`, `other_authority_approval_required` and `other_authority_participated_prescribed_form` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two further conditions fails. Example: `Negated` with the participation absent (`factsNotParticipated`).
- **`Silent`:** the trigger fails. No contract replaces an administrative act, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS58`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same contract with the approval requirement present and the other authority's participation present, `Holds`, versus the same contract with the participation absent, `Negated`. Only `other_authority_participated_prescribed_form` differs.
- `holds_requires_all_elements`: `Holds` forces all three elements.
- `silent_requires_no_contract`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/behoerde.json` (Behörde) and `seats/vertragspartner.json` (Vertragspartner). The approval question in both seats names all three alternatives (Genehmigung, Zustimmung, Einvernehmen). `tests/mirror_cases.json` holds seven cases with distinct input vectors: `Holds`; `Negated` (no approval requirement); `Silent` (all false); `Silent` (approval present, no contract); and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the approval flip and the participation flip give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, which authority is competent, the form of the contract, or the legal effects of effectiveness under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
