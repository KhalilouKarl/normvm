# VwVfG § 50 — Rücknahme und Widerruf im Rechtsbehelfsverfahren

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 50, 136163, 136518, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>§ 48 Abs. 1 Satz 2 und Abs. 2 bis 4 sowie § 49 Abs. 2 bis 4 und 6 gelten nicht, wenn ein begünstigender Verwaltungsakt, der von einem Dritten angefochten worden ist, während des Vorverfahrens oder während des verwaltungsgerichtlichen Verfahrens aufgehoben wird, soweit dadurch dem Widerspruch oder der Klage abgeholfen wird.</P></Content>
```

## Tatbestand → elements

Modelled provision: the single sentence of § 50 (it has no Absatz). It states an exception: the listed provisions of § 48 and § 49 (their content is out of scope and is only cross-referenced) do not apply when a beneficial administrative act that a third party has challenged is repealed during the objection procedure or the administrative court procedure, to the extent that the repeal remedies the objection or the action.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `begunstigender_va_von_dritten_angefochten` (trigger) | BOOL | `ein begünstigender Verwaltungsakt, der von einem Dritten angefochten worden ist` | `begunstigenderVaVonDrittenAngefochten` |
| `aufgehoben_im_rechtsbehelfsverfahren` | BOOL | `während des Vorverfahrens oder während des verwaltungsgerichtlichen Verfahrens aufgehoben wird` | `aufgehobenImRechtsbehelfsverfahren` |
| `abhilfe_dem_rechtsbehelf` | BOOL | `soweit dadurch dem Widerspruch oder der Klage abgeholfen wird` | `abhilfeDemRechtsbehelf` |

The alternatives of the second element (objection procedure or administrative court procedure) are one BOOL, because the text joins them with `oder`; the seat questions ask about both alternatives. No element is an integer: the slice states no amount, period or count. The legal consequence (that §§ 48 and 49 do not apply) is not an input element. `Holds` means that the conditions of the exception are met.

## Verdict rule

- **`Holds`:** the trigger holds, `aufgehoben_im_rechtsbehelfsverfahren` holds and `abhilfe_dem_rechtsbehelf` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the repeal is not made during the procedure, or the repeal does not remedy the objection or the action. Example: `Negated` with no remedy (`factsNoRemedy`).
- **`Silent`:** the trigger fails. No beneficial act has been challenged by a third party, so the exception is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS50`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with all conditions met, `Holds`, versus the same facts with the remedy absent, `Negated`. Only `abhilfe_dem_rechtsbehelf` differs.
- `holds_requires_all_elements`: `Holds` forces each of the three conditions.
- `silent_requires_no_challenge`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/drittanfechter.json` (Dritter, the third-party challenger) and `seats/beguenstigter.json` (Begünstigter, the beneficiary of the act). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (no remedy), `Negated` (not repealed during the procedure), `Silent` (trigger absent, with and without the other elements), `Negated` (multiple failures), and an isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; the two other flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of the exception in § 50 are met in the input facts. It does not model the content of § 48 Abs. 1 Satz 2, § 48 Abs. 2 to 4 or § 49 Abs. 2 to 4 and 6, which are only cross-referenced. It does not model whether a challenge is admissible, whether the act is beneficial under other provisions, or the reasons given for a repeal.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
