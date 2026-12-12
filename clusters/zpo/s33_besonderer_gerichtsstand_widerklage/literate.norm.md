# ZPO § 33 — Besonderer Gerichtsstand der Widerklage

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 33, 159596, 159997, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Bei dem Gericht der Klage kann eine Widerklage erhoben werden, wenn der Gegenanspruch mit dem in der Klage geltend gemachten Anspruch oder mit den gegen ihn vorgebrachten Verteidigungsmitteln in Zusammenhang steht.</P><P>(2) Dies gilt nicht, wenn für eine Klage wegen des Gegenanspruchs die Vereinbarung der Zuständigkeit des Gerichts nach § 40 Abs. 2 unzulässig ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 33 Abs. 1** (Widerklage beim Gericht der Klage), with **Abs. 2** as the exception (`Dies gilt nicht, wenn …`). The other sentences of the slice are the same two paragraphs, so nothing else is modelled. The content of § 40 Abs. 2 is only cross-referenced and is not modelled; it enters only as the Boolean exception `para40_abs2_agreement_inadmissible`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `counterclaim_in_action` (trigger) | BOOL | `Bei dem Gericht der Klage kann eine Widerklage erhoben werden` (Abs. 1) | `counterclaimInAction` |
| `counterclaim_connected` | BOOL | `wenn der Gegenanspruch mit dem in der Klage geltend gemachten Anspruch oder mit den gegen ihn vorgebrachten Verteidigungsmitteln in Zusammenhang steht` (Abs. 1) | `counterclaimConnected` |
| `para40_abs2_agreement_inadmissible` | BOOL | `Dies gilt nicht, wenn für eine Klage wegen des Gegenanspruchs die Vereinbarung der Zuständigkeit des Gerichts nach § 40 Abs. 2 unzulässig ist` (Abs. 2) | `para40Abs2AgreementInadmissible` |

No element is an integer: the slice states no amount, period or count. The consequence (`kann eine Widerklage erhoben werden`) is not an input element. `Holds` means that the conditions of Abs. 1 are met and the Abs. 2 exception does not apply, that is, the Widerklage may be erhoben at the court of the Klage.

The alternative in `counterclaim_connected` (`mit dem … Anspruch oder mit den … Verteidigungsmitteln`) is one condition with two alternatives. The seat questions cover both alternatives in one question and do not split it into two elements.

## Verdict rule

- **`Holds`:** the trigger holds, `counterclaim_connected` holds, and `para40_abs2_agreement_inadmissible` does not hold (`holds` = `all` of the trigger and the connection, and `not` of the exception).
- **`Negated`:** the trigger holds but the counterclaim is not connected, or the Abs. 2 exception applies.
- **`Silent`:** the trigger fails. No Widerklage is raised in the proceedings on the claim, so § 33 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS33`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same counterclaim, connected, with no Abs. 2 exception (`Holds`), versus the same counterclaim with the exception present (`Negated`). Only `para40_abs2_agreement_inadmissible` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the connection, and the absence of the Abs. 2 exception.
- `silent_requires_no_counterclaim`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds six cases: the `Holds` vector (C1), one isolated flip per element from the `Holds` vector (C2 trigger flip gives `Silent`; C3 connection flip and C4 exception flip give `Negated`), a `Silent` case with no counterclaim (C5), and a `Negated` case with several failures (C6).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 and the Abs. 2 exception are met in the input facts. It does not model the Gerichtsstand rules of §§ 12 ff., the content of § 40 Abs. 2, the Zulässigkeit of the Klage or the Widerklage in other respects, or any procedural consequence of a Widerklage.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
