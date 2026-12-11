# StBerG § 43 — Berufsbezeichnung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 43, 167536, 168400, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Die Berufsbezeichnung lautet &quot;Steuerberater&quot; oder &quot;Steuerbevollmächtigter&quot;. Frauen können die Berufsbezeichnung &quot;Steuerberaterin&quot; oder &quot;Steuerbevollmächtigte&quot; wählen. Die Berufsangehörigen haben im beruflichen Verkehr die Berufsbezeichnung zu führen.</P><P>(2) Die Führung weiterer Berufsbezeichnungen ist nur gestattet, wenn sie amtlich verliehen worden sind. Andere Zusätze und der Hinweis auf eine ehemalige Beamteneigenschaft sind im beruflichen Verkehr unzulässig.</P><P>(3) Zusätze, die auf einen akademischen Grad oder eine staatlich verliehene Graduierung hinweisen, sind erlaubt.</P><P>(4) Die Bezeichnung „Steuerberater“, „Steuerberaterin“, „Steuerbevollmächtigter“ oder „Steuerbevollmächtigte“ darf nur führen, wer nach diesem Gesetz dazu berechtigt ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 43 Abs. 2 Satz 2** (Zusätze im beruflichen Verkehr). Satz 2 is the rule modelled here; it is the only sentence of Abs. 2 whose consequence (`unzulässig`) attaches to the listed uses. The consequence is not an input element; `Holds` means that the prohibition of Satz 2 applies to the use.

Out of scope: Abs. 1 (designation and gender forms), Abs. 2 Satz 1 (amtlich verliehene weitere Berufsbezeichnungen), Abs. 3 (academic degrees and state-conferred graduations, `erlaubt`), Abs. 4 (who may use the protected designation, `darf nur führen`).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `professional_dealings` (trigger) | BOOL | `im beruflichen Verkehr` | `professionalDealings` |
| `other_addition_used` | BOOL | `Andere Zusätze` | `otherAddition` |
| `former_civil_servant_reference` | BOOL | `der Hinweis auf eine ehemalige Beamteneigenschaft` | `formerCivilServantReference` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`sind ... unzulässig`) is not an input element.

## Verdict rule

- **`Holds`:** `professional_dealings` holds and at least one of `other_addition_used` or `former_civil_servant_reference` holds (`holds` = `all` of the trigger and `any` of the two listed items).
- **`Negated`:** the trigger holds but neither listed item holds (`factsNegated`).
- **`Silent`:** the trigger fails. The use is not in professional dealings, so Satz 2 is not engaged.

The two listed items are joined by `any` because the slice lists them alternatively (`Andere Zusätze und der Hinweis auf …`) as separate prohibited uses; each alone is sufficient for `Holds`.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS43`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same use with `other_addition_used` present (`Holds`) versus the use without any listed item (`Negated`); the two vectors differ in that one element.
- `holds_requires_trigger_and_item`: `Holds` forces the trigger and at least one listed item.
- `silent_requires_no_professional_dealings`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/berufsangehoeriger.json` (Berufsangehöriger) and `seats/berufsaufsicht.json` (Berufsaufsicht). Each seat question covers every element and both listed alternatives of Satz 2.

`tests/mirror_cases.json` holds eight cases: three `Holds` vectors (one listed item alone, the other alone, both), one `Negated`, and four `Silent` vectors. The isolated flips from the `Holds` vectors are: trigger flips give `Silent` (cases C5, C6, C8); the flip of `other_addition_used` from C1 gives the vector of C4 (`Negated`); the flip of `former_civil_servant_reference` from C2 gives the same vector of C4. Because both listed items map to the same `Negated` vector, that vector is listed once.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 2 are met in the input facts. It does not model whether a given addition is amtlich verliehen, whether a title is an academic degree under Abs. 3, or who is entitled under Abs. 4. It does not model the facts that establish a use, or any sanction.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
