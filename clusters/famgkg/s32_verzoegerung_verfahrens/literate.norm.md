# FamGKG § 32 — Verzögerung des Verfahrens

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famgkg, § 32, 51303, 52112, 2e8974b9acf3e4e385f40006eedf66e534651a482eab424d85894f6d456c9cd3) -->
```xml-slice
<Content><P>Wird in einer selbständigen Familienstreitsache außer im Fall des § 335 der Zivilprozessordnung durch Verschulden eines Beteiligten oder seines Vertreters die Vertagung einer mündlichen Verhandlung oder die Anberaumung eines neuen Termins zur mündlichen Verhandlung nötig oder ist die Erledigung des Verfahrens durch nachträgliches Vorbringen von Angriffs- oder Verteidigungsmitteln, Beweismitteln oder Beweiseinreden, die früher vorgebracht werden konnten, verzögert worden, kann das Gericht dem Beteiligten von Amts wegen eine besondere Gebühr mit einem Gebührensatz von 1,0 auferlegen. Die Gebühr kann bis auf einen Gebührensatz von 0,3 ermäßigt werden. Dem Antragsteller, dem Antragsgegner oder dem Vertreter stehen der Nebenintervenient und sein Vertreter gleich.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 32 FamGKG, the single operative sentence of the norm** (the text carries no Absatz numbering). It covers the delay-fee condition (Verschulden, Vertagung or new hearing date, verzögerte Erledigung), the scope of an independent family dispute and the exception for § 335 ZPO. The legal consequence (das Gericht kann dem Beteiligten eine besondere Gebühr mit einem Gebührensatz von 1,0 auferlegen) is not an element; `Holds` means that the consequence applies. The fee reduction to a Gebührensatz von 0,3 and the sentence on the Nebenintervenient are out of scope: the first modifies the consequence, the second is an equivalence rule for who counts as a party and is not modelled.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `verzoegerung_durch_verschulden` | „durch Verschulden eines Beteiligten oder seines Vertreters die Vertagung einer mündlichen Verhandlung oder die Anberaumung eines neuen Termins zur mündlichen Verhandlung nötig oder ist die Erledigung des Verfahrens durch nachträgliches Vorbringen … verzögert worden“ | BOOL | `trigger` and condition in `holds` |
| `selbstaendige_familienstreitsache` | „in einer selbständigen Familienstreitsache“ | BOOL | condition in `holds` |
| `nicht_fall_des_335_zpo` | „außer im Fall des § 335 der Zivilprozessordnung“ | BOOL | condition in `holds` (exception clause, true when the case is not the § 335 ZPO case) |

The slice states no integer threshold that is a condition: the only numbers (Gebührensatz 1,0 and 0,3) belong to the consequence, so no integer element is used. The two delay alternatives (Vertagung or neuer Termin nötig; Erledigung verzögert) are kept in one Boolean element, because both are tied to the same Verschulden.

## Verdict rule

- **`Silent`:** `verzoegerung_durch_verschulden` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `selbstaendige_familienstreitsache` is true and `nicht_fall_des_335_zpo` is true.
- **`Negated`:** the trigger is true, but at least one of the two other conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Negated from single conditions, one Negated with the trigger alone, one Silent with all others set, and one Silent with all elements false. Each element is flipped once from the Holds vector (C2 to C4).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `selbstaendige_familienstreitsache` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/gericht.json` (Gericht, which may impose the fee) and `seats/beteiligter.json` (Beteiligter, on whom the fee may be imposed) map the same three core fields. The trigger question on each seat names both delay alternatives (Vertagung or neuer Termin, verzögerte Erledigung durch nachträgliches Vorbringen) and the fault of the Beteiligter or Vertreter. The scope question names the selbständige Familienstreitsache, and the exception question names § 335 der Zivilprozessordnung.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
