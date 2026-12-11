# BauNVO § 6 — Mischgebiete

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 6, 26250, 27409, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Mischgebiete dienen dem Wohnen und der Unterbringung von Gewerbebetrieben, die das Wohnen nicht wesentlich stören.</P><P>(2) Zulässig sind <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Wohngebäude,</LA></DD><DT>2.</DT><DD Font="normal"><LA>Geschäfts- und Bürogebäude,</LA></DD><DT>3.</DT><DD Font="normal"><LA>Einzelhandelsbetriebe, Schank- und Speisewirtschaften sowie Betriebe des Beherbergungsgewerbes,</LA></DD><DT>4.</DT><DD Font="normal"><LA>sonstige Gewerbebetriebe,</LA></DD><DT>5.</DT><DD Font="normal"><LA>Anlagen für Verwaltungen sowie für kirchliche, kulturelle, soziale, gesundheitliche und sportliche Zwecke,</LA></DD><DT>6.</DT><DD Font="normal"><LA>Gartenbaubetriebe,</LA></DD><DT>7.</DT><DD Font="normal"><LA>Tankstellen,</LA></DD><DT>8.</DT><DD Font="normal"><LA>Vergnügungsstätten im Sinne des § 4a Absatz 3 Nummer 2 in den Teilen des Gebiets, die überwiegend durch gewerbliche Nutzungen geprägt sind.</LA></DD></DL></P><P>(3) Ausnahmsweise können Vergnügungsstätten im Sinne des § 4a Absatz 3 Nummer 2 außerhalb der in Absatz 2 Nummer 8 bezeichneten Teile des Gebiets zugelassen werden.</P></Content>
```

## Tatbestand → elements

### Modelled subsection

Modelled: § 6 Absatz 2 Nummer 8 (Vergnügungsstätten im Sinne des § 4a Absatz 3 Nummer 2 in den Teilen des Gebiets, die überwiegend durch gewerbliche Nutzungen geprägt sind). Out of scope for this cluster: Absatz 1 (Zweckbestimmung), Absatz 2 Nummern 1 bis 7, and Absatz 3 (Ausnahmsweise Zulassung außerhalb der in Absatz 2 Nummer 8 bezeichneten Teile). Absatz 3 is not modelled, so a `Negated` verdict here does not decide whether Absatz 3 applies.

### Elements

| Element | Slice words | Kind | Lean field |
|---|---|---|---|
| `entertainment_venue` (trigger, E1) | "Vergnügungsstätten im Sinne des § 4a Absatz 3 Nummer 2" | BOOL | `entertainmentVenue` |
| `in_part_of_area` (E2) | "in den Teilen des Gebiets" | BOOL | `inPartOfArea` |
| `part_predominantly_commercial` (E3) | "die überwiegend durch gewerbliche Nutzungen geprägt sind" | BOOL | `partPredominantlyCommercial` |

The slice states no number, so no integer element is used. The statutory definition of Vergnügungsstätte is in § 4a Absatz 3 Nummer 2, which is outside this slice. E1 is therefore a Boolean input, not a computed value.

Modelling note: Absatz 2 Nummer 8 has one relative clause. E2 and E3 split it into location within a part of the area and the character of that part. The text does not separate them, so this split is a modelling choice for review.

### Verdict rule

- **`Holds`:** E1, E2 and E3 all hold. The conditions of Absatz 2 Nummer 8 are met.
- **`Negated`:** E1 holds, but E2 or E3 fails.
- **`Silent`:** E1 fails. The subsection is not engaged for that use. Silent does not mean the use is permitted or prohibited under other subsections.

### Witnesses

`core.lean` proves `silent_witness`, `negated_witness` and `holds_witness` (non-empty, by `decide`), a `boundary_witness` at 2 versus 3 satisfied conditions (E3 flips Negated to Holds), and the lemmas `holds_requires_all_elements` and `silent_requires_no_venue`.

`export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

### Opposing seats and fixtures

Two seats: `seats/betreiber.json` (operator or project applicant) and `seats/bauaufsicht.json` (building authority). Both map exactly the three element ids. `tests/mirror_cases.json` holds six fixtures: the Holds base vector, one isolated flip per element (E1 gives Silent, E2 and E3 give Negated), and two further distinct vectors.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
