# AktG § 69 — Rechtsgemeinschaft an einer Aktie

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 69, 135407, 136052, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Steht eine Aktie mehreren Berechtigten zu, so können sie die Rechte aus der Aktie nur durch einen gemeinschaftlichen Vertreter ausüben.</P><P>(2) Für die Leistungen auf die Aktie haften sie als Gesamtschuldner.</P><P>(3) Hat die Gesellschaft eine Willenserklärung dem Aktionär gegenüber abzugeben, so genügt, wenn die Berechtigten der Gesellschaft keinen gemeinschaftlichen Vertreter benannt haben, die Abgabe der Erklärung gegenüber einem Berechtigten. Bei mehreren Erben eines Aktionärs gilt dies nur für Willenserklärungen, die nach Ablauf eines Monats seit dem Anfall der Erbschaft abgegeben werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 69 Abs. 3 Satz 1** (Abgabe einer Willenserklärung der Gesellschaft gegenüber einem Aktionär, wenn die Berechtigten keinen gemeinschaftlichen Vertreter benannt haben). Sentence 1 of the slice carries the conditions (`Hat die Gesellschaft eine Willenserklärung dem Aktionär gegenüber abzugeben, so genügt, wenn die Berechtigten der Gesellschaft keinen gemeinschaftlichen Vertreter benannt haben, die Abgabe der Erklärung gegenüber einem Berechtigten.`). The condition `Steht eine Aktie mehreren Berechtigten zu` from Abs. 1 is the premise that Abs. 3 refers to with `die Berechtigten`.

Out of scope: Abs. 1 (exercise of rights only through a common representative), Abs. 2 (joint and several liability for payments on the share). Also out of scope: Abs. 3 Satz 2 (`Bei mehreren Erben eines Aktionärs gilt dies nur für Willenserklärungen, die nach Ablauf eines Monats seit dem Anfall der Erbschaft abgegeben werden.`). Satz 2 restricts the rule for several heirs with a period in months. Its disjunctive form (no several heirs, or declaration after one month) is not modelled here. The verdict `Holds` therefore does not cover declarations to several heirs, and the inputs carry no heirs element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `company_declaration_to_shareholder` (trigger) | BOOL | `Hat die Gesellschaft eine Willenserklärung dem Aktionär gegenüber abzugeben` | `companyDeclarationToShareholder` |
| `shared_entitlement` | BOOL | `Steht eine Aktie mehreren Berechtigten zu` (Abs. 1, premise of `die Berechtigten` in Abs. 3) | `sharedEntitlement` |
| `no_common_representative_named` | BOOL | `wenn die Berechtigten der Gesellschaft keinen gemeinschaftlichen Vertreter benannt haben` | `noCommonRepresentativeNamed` |

No element is an integer: sentence 1 of Abs. 3 states no amount, period or count. The consequence (`genügt ... die Abgabe der Erklärung gegenüber einem Berechtigten`) is not an input element. `Holds` means that the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds, `shared_entitlement` holds and `no_common_representative_named` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the share does not belong to several entitled persons, or a common representative has been named.
- **`Silent`:** the trigger fails. No declaration to the shareholder is to be made, so Abs. 3 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS69`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same declaration with all conditions met, `Holds`, versus the same declaration with a single owner, `Negated`. Only `shared_entitlement` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_declaration`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/gesellschaft.json` (Gesellschaft) and `seats/berechtigter.json` (Berechtigter). `tests/mirror_cases.json` holds six cases: `Holds`, `Silent` (trigger absent, the isolated trigger flip), `Negated` (single owner, the isolated flip of `shared_entitlement`), `Negated` (representative named, the isolated flip of `no_common_representative_named`), `Silent` (all false) and `Negated` (both conditions fail).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 Satz 1 are met in the input facts. It does not model Abs. 1, Abs. 2 or Abs. 3 Satz 2, the heirs rule, the way the facts are established, or the procedural consequences of a declaration.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
