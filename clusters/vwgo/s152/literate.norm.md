# VwGO § 152 — Beschwerdeausschluss für Entscheidungen des Oberverwaltungsgerichts

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 152, 203370, 203847, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Entscheidungen des Oberverwaltungsgerichts können vorbehaltlich des § 99 Abs. 2 und des § 133 Abs. 1 dieses Gesetzes sowie des § 17a Abs. 4 Satz 4 des Gerichtsverfassungsgesetzes nicht mit der Beschwerde an das Bundesverwaltungsgericht angefochten werden.</P><P>(2) Im Verfahren vor dem Bundesverwaltungsgericht gilt für Entscheidungen des beauftragten oder ersuchten Richters oder des Urkundsbeamten der Geschäftsstelle § 151 entsprechend.</P></Content>
```

## Modelled subsection

This cluster models **§ 152 Abs. 1 VwGO** only. § 152 Abs. 2 (Verfahren vor dem Bundesverwaltungsgericht, beauftragter oder ersuchter Richter, Urkundsbeamter der Geschäftsstelle, Verweis auf § 151) is out of scope and is not modelled.

The provisions referred to in Abs. 1 (§ 99 Abs. 2 VwGO, § 133 Abs. 1 VwGO, § 17a Abs. 4 Satz 4 GVG) are not part of the pinned slice. Their content is not modelled here. Each one enters only as a Boolean input stating whether that reservation applies to the decision.

## Tatbestand → elements

| Element id | Statutory words in the slice | Kind |
|---|---|---|
| `ovg_entscheidung` (trigger) | „Entscheidungen des Oberverwaltungsgerichts“ | BOOL |
| `vorbehalt_99_abs2` | „vorbehaltlich des § 99 Abs. 2“ | BOOL |
| `vorbehalt_133_abs1` | „und des § 133 Abs. 1 dieses Gesetzes“ | BOOL |
| `vorbehalt_17a_abs4_satz4_gvg` | „sowie des § 17a Abs. 4 Satz 4 des Gerichtsverfassungsgesetzes“ | BOOL |

The consequence „nicht mit der Beschwerde an das Bundesverwaltungsgericht angefochten werden“ is not an input. It is what `holds` expresses.

The statutory text has no numeric quantity (no amount, day count or percentage). The numbers in the slice are section references. No integer element is used.

## Verdict rule

- **Trigger:** `ovg_entscheidung`. If it is false, the verdict is `Silent`.
- **Holds:** `ovg_entscheidung` and no reservation applies (`not` of `any` over the three `vorbehalt_*` elements). The Beschwerde exclusion applies.
- **Negated:** `ovg_entscheidung` and at least one reservation applies.

The Lean function `NormVM.Clusters.VwgoS152.Export.evalVerdict` implements the same rule. `scripts/verify_tatbestand.py` checks it against the Rust kernel on every Boolean vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no OVG decision, `Silent`.
- `holds_witness`: OVG decision without reservation, `Holds`.
- `negated_witness`: OVG decision with the § 99 Abs. 2 reservation, `Negated`.
- `boundary_witness`: the two inputs `factsHolds` and `factsNegated` differ only in `vorbehalt_99_abs2`, and the verdict flips from `Holds` to `Negated`.
- `holds_requires_ovg_and_no_reservation` and `silent_requires_no_ovg_decision` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

- `seats/beschwerdefuehrer.json`: the party who seeks an appeal to the Bundesverwaltungsgericht.
- `seats/beschwerdegegner.json`: the opposing party.

Both seats map the same four core fields under distinct wording.

## Scope limits

- Only Abs. 1 is modelled. Abs. 2 is not.
- The content of §§ 99 Abs. 2, 133 Abs. 1 VwGO and § 17a Abs. 4 Satz 4 GVG is not modelled. Each is a Boolean input.
- The verdict says whether the Beschwerde exclusion of Abs. 1 applies on these Boolean inputs. It does not decide whether a given decision falls under a reservation.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
