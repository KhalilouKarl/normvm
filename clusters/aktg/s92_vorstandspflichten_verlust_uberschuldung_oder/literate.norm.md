# AktG § 92 — Vorstandspflichten bei Verlust, Überschuldung oder Zahlungsunfähigkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 92, 186558, 186891, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Ergibt sich bei Aufstellung der Jahresbilanz oder einer Zwischenbilanz oder ist bei pflichtmäßigem Ermessen anzunehmen, daß ein Verlust in Höhe der Hälfte des Grundkapitals besteht, so hat der Vorstand unverzüglich die Hauptversammlung einzuberufen und ihr dies anzuzeigen.</P><P>(2) (weggefallen)</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 92 Abs. 1** (Einberufungspflicht des Vorstands bei Verlust). Abs. 2 (`(weggefallen)`) carries no rule and is not modelled.

Within Abs. 1 the rule is: `Ergibt sich bei Aufstellung der Jahresbilanz oder einer Zwischenbilanz oder ist bei pflichtmäßigem Ermessen anzunehmen, daß ein Verlust in Höhe der Hälfte des Grundkapitals besteht`. The consequence (`so hat der Vorstand unverzüglich die Hauptversammlung einzuberufen und ihr dies anzuzeigen`) is not an input element. `Holds` means that the consequence applies.

| Element id | Kind | Words of the slice | Lean argument |
|---|---|---|---|
| `loss_indicated` (trigger) | BOOL | `Ergibt sich bei Aufstellung der Jahresbilanz oder einer Zwischenbilanz oder ist bei pflichtmäßigem Ermessen anzunehmen` | `lossIndicated` |
| `loss_cents` | EUR_CENTS | `ein Verlust in Höhe` (amount of the loss) | `lossCents` |
| `grundkapital_cents` | EUR_CENTS | `der Hälfte des Grundkapitals` (share capital) | `grundkapitalCents` |

The two routes in `loss_indicated` (Jahres- or Zwischenbilanz, or pflichtmäßiges Ermessen) are alternatives of one condition and form one element. The threshold `der Hälfte des Grundkapitals` is modelled as `2 × loss_cents ≥ grundkapital_cents`, using only the fraction written in the slice (one half). No other number is taken from the text. Whether `in Höhe der Hälfte` is read as reaching or exceeding half is a modelling choice: this cluster reads it as `≥`, so an amount of exactly half counts as meeting the threshold.

## Verdict rule

- **`Holds`:** `loss_indicated` holds and `2 × loss_cents ≥ grundkapital_cents`.
- **`Negated`:** `loss_indicated` holds but the loss is below half of the share capital.
- **`Silent`:** `loss_indicated` does not hold. Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS92`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: a loss of exactly half the share capital (`Holds`) versus a loss one cent lower (`Negated`). Only `loss_cents` differs.
- `holds_requires_all_elements`: `Holds` forces `loss_indicated` and the threshold `grundkapital_cents ≤ 2 × loss_cents`.
- `silent_requires_no_indication`: `Silent` is reached only when `loss_indicated` is false.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/vorstand.json` (Vorstand, the party obliged under Abs. 1) and `seats/aktionaer.json` (Aktionär). Each seat question covers both routes of `loss_indicated` and the amount and share capital.

`tests/mirror_cases.json` holds seven cases: `Holds` (exactly half and above half), `Negated` (clearly below half, and one cent below half), `Silent` (no indication, all zero), and one isolated flip per element from the `Holds` vector (`loss_indicated` flip gives `Silent`, the amount one cent lower gives `Negated`, the share capital one cent higher gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the balance sheet is prepared, how the loss is measured, what counts as a Zwischenbilanz, the meaning of `unverzüglich`, or the content of the Hauptversammlung's duties. Abs. 2 is `(weggefallen)` in the pinned text and is not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
