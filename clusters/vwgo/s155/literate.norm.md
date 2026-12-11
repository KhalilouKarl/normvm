# VwGO § 155 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 155, 209252, 210003, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Wenn ein Beteiligter teils obsiegt, teils unterliegt, so sind die Kosten gegeneinander aufzuheben oder verhältnismäßig zu teilen. Sind die Kosten gegeneinander aufgehoben, so fallen die Gerichtskosten jedem Teil zur Hälfte zur Last. Einem Beteiligten können die Kosten ganz auferlegt werden, wenn der andere nur zu einem geringen Teil unterlegen ist.</P><P>(2) Wer einen Antrag, eine Klage, ein Rechtsmittel oder einen anderen Rechtsbehelf zurücknimmt, hat die Kosten zu tragen.</P><P>(3) Kosten, die durch einen Antrag auf Wiedereinsetzung in den vorigen Stand entstehen, fallen dem Antragsteller zur Last.</P><P>(4) Kosten, die durch Verschulden eines Beteiligten entstanden sind, können diesem auferlegt werden.</P></Content>
```

## Modelled subsection

This cluster models **Abs. 1 Satz 1** of `VwGO § 155` (teilweises Obsiegen und Unterliegen). The other subsections are out of scope: Abs. 1 Satz 2 and Satz 3 (Gerichtskosten zur Hälfte, ganze Auferlegung bei geringem Unterliegen), Abs. 2 (Zurücknahme), Abs. 3 (Wiedereinsetzung) and Abs. 4 (Verschulden).

## Tatbestand → elements

| Element id | Kind | Statutory words (verbatim slice) | Role |
|---|---|---|---|
| `mixed_outcome` | BOOL | "Wenn ein Beteiligter teils obsiegt, teils unterliegt" | trigger; also in `holds` |
| `is_beteiligter` | BOOL | "ein Beteiligter" | required in `holds` |

The consequence "so sind die Kosten gegeneinander aufzuheben oder verhältnismäßig zu teilen" is not an element. `Holds` already means that the consequence applies.

No integer element is modelled. The modelled sentence states no number, so no threshold is taken from the text.

## Verdict rule

- `trigger` = `mixed_outcome`. If false, the verdict is **Silent**.
- `holds` = `all` of (`mixed_outcome`, `is_beteiligter`). If true, the verdict is **Holds**.
- Otherwise the verdict is **Negated**.

## Witnesses

`core.lean`:
- `silent_witness`: `mixed_outcome = false`, `is_beteiligter = true`.
- `negated_witness`: `mixed_outcome = true`, `is_beteiligter = false`.
- `holds_witness`: `mixed_outcome = true`, `is_beteiligter = true`.
- `boundary_witness`: the Negated and Holds inputs differ only in `is_beteiligter`.
- `trigger_boundary_witness`: the Holds input turns Silent when `mixed_outcome` is set to false.
- `holds_requires_all_elements` and `silent_requires_no_mixed_outcome` as structural lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter) both project onto the same two core fields `mixed_outcome` and `is_beteiligter`. `tests/mirror_cases.json` holds six fixtures covering Holds, Negated and Silent and both boundaries.

## Scope and limits

This cluster decides only whether the Abs. 1 Satz 1 condition is met for one person in one proceeding. It does not compute any cost amount, any split ratio, or the allocation of Gerichtskosten. It does not decide whether an exception under Satz 2 or Satz 3 applies.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
