# ZPO § 189 — Heilung von Zustellungsmängeln

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 189, 346852, 347226, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Lässt sich die formgerechte Zustellung eines Dokuments nicht nachweisen oder ist das Dokument unter Verletzung zwingender Zustellungsvorschriften zugegangen, so gilt es in dem Zeitpunkt als zugestellt, in dem das Dokument der Person, an die die Zustellung dem Gesetz gemäß gerichtet war oder gerichtet werden konnte, tatsächlich zugegangen ist.</P></Content>
```

## Tatbestand → elements

Modelled sentence: **§ 189 Satz 1** (the whole section is one sentence and has no Absatz). Out of scope: none; § 189 consists of this single sentence in the pinned text. The consequence (`gilt ... als zugestellt`) is not an input element. `Holds` means that the consequence applies.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `formal_service_unprovable` | BOOL | `Lässt sich die formgerechte Zustellung eines Dokuments nicht nachweisen` (first alternative) | part of trigger |
| `delivered_despite_mandatory_rules` | BOOL | `ist das Dokument unter Verletzung zwingender Zustellungsvorschriften zugegangen` (second alternative) | part of trigger |
| `actually_received` | BOOL | `in dem das Dokument der Person ... tatsächlich zugegangen ist` (time point of the deemed service) | condition of `holds` |

The two defect alternatives are joined by `oder` in the slice. They are modelled as two elements, and the trigger is their disjunction (`any`). No element is an integer, because the slice states no period, amount or count.

## Verdict rule

- **Trigger:** `formal_service_unprovable` or `delivered_despite_mandatory_rules` holds (`any`). If neither holds, the verdict is `Silent`.
- **`Holds`:** the trigger holds and `actually_received` holds (`all` of the trigger and `actually_received`).
- **`Negated`:** the trigger holds and `actually_received` does not hold.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS189`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: a proven-missing service with actual receipt (`Holds`) versus the same defect without actual receipt (`Negated`). Only `actually_received` differs.
- `holds_requires_all_elements`: `Holds` forces one defect alternative and `actually_received`.
- `silent_requires_no_defect`: `Silent` is reached only when neither defect alternative is present.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/zustellende_partei.json` (Zustellende Partei) and `seats/zustellungsadressat.json` (Zustellungsadressat). Each seat asks about both defect alternatives and about the actual receipt.

`tests/mirror_cases.json` holds seven cases: three `Holds` vectors (each defect alternative alone with receipt, and both together), two `Negated` vectors (receipt absent), and two `Silent` vectors (no defect, with and without receipt). The isolated flips are: `actually_received` flipped from C1 gives C4 (`Negated`), and flipped from C2 gives C5 (`Negated`). Flipping the first defect alternative from C1 gives C6 (`Silent`), and flipping the second defect alternative from C2 yields the same vector, so C6 covers both.

## Scope and limits

The verdict only states whether the conditions of § 189 Satz 1 are met in the input facts. It does not model how service is proven, which formal requirements apply to a particular kind of service, or the time at which a specific document reached a specific person. Other service provisions of the ZPO are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
