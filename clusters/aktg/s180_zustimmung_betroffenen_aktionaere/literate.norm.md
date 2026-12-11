# AktG § 180 — Zustimmung der betroffenen Aktionäre

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 180, 401936, 402264, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Ein Beschluß, der Aktionären Nebenverpflichtungen auferlegt, bedarf zu seiner Wirksamkeit der Zustimmung aller betroffenen Aktionäre.</P><P>(2) Gleiches gilt für einen Beschluß, durch den die Übertragung von Namensaktien oder Zwischenscheinen an die Zustimmung der Gesellschaft gebunden wird.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 180 Abs. 1** (Beschluß, der Aktionären Nebenverpflichtungen auferlegt) together with **§ 180 Abs. 2**, which applies the same requirement by its words `Gleiches gilt` to a resolution that binds the transfer of Namensaktien oder Zwischenscheinen to the consent of the Gesellschaft. Both paragraphs share one consent requirement (`Zustimmung aller betroffenen Aktionäre`), so they are modelled as two alternative triggers of one rule. The paragraphs have no further operative condition, so the consent requirement is the only element that is not a trigger.

Out of scope: the legal consequence in `bedarf zu seiner Wirksamkeit` (effectiveness of the resolution is not an input element), the identification of the `betroffenen Aktionäre`, and the content of the resolution beyond the two trigger categories.

| Element id | Kind | Words of the slice | Lean parameter |
|---|---|---|---|
| `imposes_side_obligations` (trigger, Abs. 1) | BOOL | `Ein Beschluß, der Aktionären Nebenverpflichtungen auferlegt` | `imposesSideObligations` |
| `binds_share_transfer_to_company_consent` (trigger, Abs. 2) | BOOL | `Gleiches gilt für einen Beschluß, durch den die Übertragung von Namensaktien oder Zwischenscheinen an die Zustimmung der Gesellschaft gebunden wird` | `bindsShareTransferToCompanyConsent` |
| `all_affected_shareholders_consented` | BOOL | `bedarf zu seiner Wirksamkeit der Zustimmung aller betroffenen Aktionäre` (Abs. 1; `Gleiches gilt` in Abs. 2) | `allAffectedShareholdersConsented` |

No element is an integer: the slice states no amount, period or count. The consequence (`bedarf zu seiner Wirksamkeit`) is not an input element.

## Verdict rule

- **`trigger`:** `any` of `imposes_side_obligations` and `binds_share_transfer_to_company_consent`. When neither holds, the verdict is **`Silent`** (§ 180 is not engaged).
- **`holds`:** the trigger holds and `all_affected_shareholders_consented` holds. The verdict is **`Holds`**: the consent requirement of § 180 is met for the engaged resolution.
- **`Negated`:** the trigger holds and `all_affected_shareholders_consented` does not hold. The consent requirement is not met for the engaged resolution.

Reading note: `Holds` in this cluster means that the consent requirement of § 180 Abs. 1 and Abs. 2 is satisfied by the input facts. The verdict is computed from the three Boolean facts only.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS180`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Abs. 1 trigger with consent, `Holds`, versus the same trigger without consent, `Negated`. Only `all_affected_shareholders_consented` differs.
- `holds_requires_all_elements`: `Holds` forces the consent element and at least one trigger.
- `silent_requires_no_trigger`: `Silent` is reached only when neither trigger holds.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/aktionaer.json` (betroffener Aktionär) and `seats/gesellschaft.json` (Gesellschaft). Each trigger alternative has its own seat question, and the consent element is asked from both sides. `tests/mirror_cases.json` holds eight cases, one per Boolean vector of the three elements. The boundary cases are: the Abs. 1 trigger flipped to `Silent` by its removal (`AKTG180-C6`, consent present, no trigger), the Abs. 2 trigger flipped from `Silent` to `Holds` (`AKTG180-C2` against `AKTG180-C6`), and the consent element flipped to `Negated` (`AKTG180-C3` against `AKTG180-C1`).

## Scope and limits

The verdict only states whether the consent requirement of § 180 Abs. 1 and Abs. 2 is met for the input facts. It does not model how the facts are established, which shareholders are affected, or the legal effects of a resolution that lacks the required consent.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
