# ZPO § 58 — Prozesspfleger bei herrenlosem Grundstück oder Schiff

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 58, 182105, 182991, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Soll ein Recht an einem Grundstück, das von dem bisherigen Eigentümer nach § 928 des Bürgerlichen Gesetzbuchs aufgegeben und von dem Aneignungsberechtigten noch nicht erworben worden ist, im Wege der Klage geltend gemacht werden, so hat der Vorsitzende des Prozessgerichts auf Antrag einen Vertreter zu bestellen, dem bis zur Eintragung eines neuen Eigentümers die Wahrnehmung der sich aus dem Eigentum ergebenden Rechte und Verpflichtungen im Rechtsstreit obliegt.</P><P>(2) Absatz 1 gilt entsprechend, wenn im Wege der Klage ein Recht an einem eingetragenen Schiff oder Schiffsbauwerk geltend gemacht werden soll, das von dem bisherigen Eigentümer nach § 7 des Gesetzes über Rechte an eingetragenen Schiffen und Schiffsbauwerken vom 15. November 1940 (RGBl. I S. 1499) aufgegeben und von dem Aneignungsberechtigten noch nicht erworben worden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 58 Abs. 1 Satz 1** (Vertreter für ein Recht an einem Grundstück, das aufgegeben und noch nicht erworben worden ist). The rule is stated in the first sentence of Abs. 1: `Soll ein Recht an einem Grundstück, das von dem bisherigen Eigentümer nach § 928 des Bürgerlichen Gesetzbuchs aufgegeben und von dem Aneignungsberechtigten noch nicht erworben worden ist, im Wege der Klage geltend gemacht werden, so hat der Vorsitzende des Prozessgerichts auf Antrag einen Vertreter zu bestellen`.

Out of scope: Abs. 1 Halbsatz about the duties of the representative (`dem bis zur Eintragung eines neuen Eigentümers die Wahrnehmung der sich aus dem Eigentum ergebenden Rechte und Verpflichtungen im Rechtsstreit obliegt`), and Abs. 2 (the same rule for a registered ship or shipbuilding work, which enters only through the cross-reference `Absatz 1 gilt entsprechend`). The content of § 928 BGB and § 7 des Gesetzes über Rechte an eingetragenen Schiffen und Schiffsbauwerken is not modelled; both appear only as references.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `claim_land_right_in_suit` (trigger) | BOOL | `Soll ein Recht an einem Grundstück … im Wege der Klage geltend gemacht werden` | `claimLandRightInSuit` |
| `land_abandoned_by_owner` | BOOL | `das von dem bisherigen Eigentümer nach § 928 des Bürgerlichen Gesetzbuchs aufgegeben` | `landAbandonedByOwner` |
| `not_yet_acquired_by_appropriator` | BOOL | `von dem Aneignungsberechtigten noch nicht erworben worden ist` | `notYetAcquiredByAppropriator` |
| `on_application` | BOOL | `auf Antrag` | `onApplication` |

No element is an integer: the slice states no amount, period or count for this subsection. The duty to appoint (`hat der Vorsitzende … einen Vertreter zu bestellen`) is the consequence and is not an input element. `Holds` means that the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds, and `land_abandoned_by_owner`, `not_yet_acquired_by_appropriator` and `on_application` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three conditions fails. Example: `Negated` with all three absent (`factsMultiFail`).
- **`Silent`:** the trigger fails. No right in land is to be asserted by action, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS58`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same action with all conditions met, `Holds`, versus the same action where the land was not abandoned by the former owner, `Negated`. Only `land_abandoned_by_owner` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and all three conditions.
- `silent_requires_no_claim`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds seven cases: `Holds` (all true), `Negated` (multiple failures), `Silent` (no claim, all false), `Silent` (trigger flip from the `Holds` vector), and one isolated flip per condition from the `Holds` vector (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how abandonment under § 928 BGB or non-acquisition is established, the appointment procedure, or the powers of the representative once appointed.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
