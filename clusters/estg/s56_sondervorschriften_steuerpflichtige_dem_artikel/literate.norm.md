# EStG § 56 — Sondervorschriften für Steuerpflichtige in dem in Artikel 3 des Einigungsvertrages genannten Gebiet

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 56, 1320842, 1321343, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>Bei Steuerpflichtigen, die am 31. Dezember 1990 einen Wohnsitz oder ihren gewöhnlichen Aufenthalt in dem in Artikel 3 des Einigungsvertrages genannten Gebiet und im Jahre 1990 keinen Wohnsitz oder gewöhnlichen Aufenthalt im bisherigen Geltungsbereich dieses Gesetzes hatten, gilt Folgendes: <BR/><BR/>§ 7 Absatz 5 ist auf Gebäude anzuwenden, die in dem Artikel 3 des Einigungsvertrages genannten Gebiet nach dem 31. Dezember 1990 angeschafft oder hergestellt worden sind.</P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 56** has no Absatz numbering. Its single sentence contains the rule (`Bei Steuerpflichtigen, … gilt Folgendes`) and its consequence (`§ 7 Absatz 5 ist auf Gebäude anzuwenden`). The sentence is modelled as one rule. The content of § 7 Absatz 5 is only cross-referenced and is not modelled. The consequence is not an input element; `Holds` means that the consequence applies.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `taxpayer_east_1990` (trigger) | BOOL | `Bei Steuerpflichtigen, die am 31. Dezember 1990 einen Wohnsitz oder ihren gewöhnlichen Aufenthalt in dem in Artikel 3 des Einigungsvertrages genannten Gebiet und im Jahre 1990 keinen Wohnsitz oder gewöhnlichen Aufenthalt im bisherigen Geltungsbereich dieses Gesetzes hatten` | `taxpayerEast1990` |
| `building_in_east_area` | BOOL | `Gebäude, die in dem Artikel 3 des Einigungsvertrages genannten Gebiet … angeschafft oder hergestellt worden sind` | `buildingInEastArea` |
| `acquisition_date` | ISO_DATE (YYYYMMDD) | `nach dem 31. Dezember 1990` | `acquisitionDate` |

Element notes:
- `taxpayer_east_1990` is one BOOL for the whole trigger condition. Its alternatives `einen Wohnsitz oder ihren gewöhnlichen Aufenthalt` are kept inside it, and the seat questions cover both.
- `building_in_east_area` covers the location of the acquisition or manufacture. Its alternatives `angeschafft oder hergestellt` are kept inside it, and the seat questions cover both.
- `acquisition_date` is the one date window of the text. The threshold `31. Dezember 1990` is taken from the slice and modelled as `gt` (`acquisition_date > 19901231`).

## Verdict rule

- **`Holds`:** the trigger holds, `building_in_east_area` holds and `acquisition_date` is later than 19901231 (`holds` = `all` of the trigger, the building condition and `gt(acquisition_date, 19901231)`).
- **`Negated`:** the trigger holds but the building is not in the area, or the acquisition date is not after 31 December 1990.
- **`Silent`:** the trigger fails. The taxpayer condition is not met, so § 56 is not engaged.

Date encoding: the integer is written as YYYYMMDD (for example `19901231`). The Lean export uses `Int`.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS56`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same taxpayer and building with acquisition date `19910101` (`Holds`) versus `19901231` (`Negated`). Only `acquisition_date` differs. These are the last day of 1990 and the first day after it.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.
- `holds_requires_all_elements`: `Holds` forces the trigger, the building condition and the date after 31 December 1990.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzamt.json` (Finanzamt). `tests/mirror_cases.json` holds eight cases: `Holds` (two cases), `Silent` (trigger absent), `Negated` (building not in the area, date not after 31 December 1990), and one isolated flip per element from the `Holds` vector `(true, true, 19910101)`: the trigger flip gives `Silent`, the building flip and the date flip give `Negated`.

## Scope and limits

The verdict only states whether the conditions of the sentence are met in the input facts. Out of scope: the content of § 7 Absatz 5 EStG (cross-reference only), the definition of the territory in Artikel 3 des Einigungsvertrages (used only as a Boolean fact), the meaning of `Wohnsitz` and `gewöhnlicher Aufenthalt`, the calculation of any depreciation, and the procedural consequences of a decision.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
