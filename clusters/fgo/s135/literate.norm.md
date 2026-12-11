# FGO § 135 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(fgo, § 135, 154949, 155703, 0ca08cc0abd790da04ce3d8f7707950c8e837234a28a50669a02118729abcafe) -->
```xml-slice
<Content><P>(1) Der unterliegende Beteiligte trägt die Kosten des Verfahrens.</P><P>(2) Die Kosten eines ohne Erfolg eingelegten Rechtsmittels fallen demjenigen zur Last, der das Rechtsmittel eingelegt hat.</P><P>(3) Dem Beigeladenen können Kosten nur auferlegt werden, soweit er Anträge gestellt oder Rechtsmittel eingelegt hat.</P><P>(4) Die Kosten des erfolgreichen Wiederaufnahmeverfahrens können der Staatskasse auferlegt werden, soweit sie nicht durch das Verschulden eines Beteiligten entstanden sind.</P><P>(5) Besteht der kostenpflichtige Teil aus mehreren Personen, so haften diese nach Kopfteilen. Bei erheblicher Verschiedenheit ihrer Beteiligung kann nach Ermessen des Gerichts die Beteiligung zum Maßstab genommen werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **Abs. 1 Satz 1** only. Abs. 2 to 5 (Rechtsmittel, Beigeladene, Wiederaufnahme, Haftung nach Kopfteilen) are out of scope for this cluster and are not modelled.

| Element id | Kind | Statutory words (Abs. 1) | Role |
|---|---|---|---|
| `beteiligter` | BOOL | "Beteiligte" | trigger: the norm is engaged only for a Beteiligter |
| `unterliegend` | BOOL | "unterliegende" | holds: the Beteiligte is the losing party |

The consequence "trägt die Kosten des Verfahrens" is not an element. It is the meaning of `Holds`.

## Verdict rule

- `Silent`: `beteiligter` is false. Abs. 1 is not engaged.
- `Holds`: `beteiligter` and `unterliegend` are both true.
- `Negated`: `beteiligter` is true and `unterliegend` is false.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `holds_witness`: Beteiligter and unterliegend (`Holds`).
- `negated_witness`: Beteiligter, not unterliegend (`Negated`).
- `silent_witness`: not a Beteiligter (`Silent`).
- `boundary_witness`: the two inputs that differ only in `unterliegend` give `Holds` and `Negated`.
- `holds_requires_all_elements` and `silent_requires_not_beteiligter` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Scope limits

- Only Abs. 1 Satz 1 is modelled. No other subsection of § 135 is decided by this cluster.
- The element `unterliegend` is a Boolean input. The cluster does not decide how the losing party is determined in a given proceeding.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
