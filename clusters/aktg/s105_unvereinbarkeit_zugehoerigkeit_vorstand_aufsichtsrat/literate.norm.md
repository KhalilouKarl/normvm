# AktG § 105 — Unvereinbarkeit der Zugehörigkeit zum Vorstand und zum Aufsichtsrat

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 105, 221343, 222159, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Ein Aufsichtsratsmitglied kann nicht zugleich Vorstandsmitglied, dauernd Stellvertreter von Vorstandsmitgliedern, Prokurist oder zum gesamten Geschäftsbetrieb ermächtigter Handlungsbevollmächtigter der Gesellschaft sein.</P><P>(2) Nur für einen im voraus begrenzten Zeitraum, höchstens für ein Jahr, kann der Aufsichtsrat einzelne seiner Mitglieder zu Stellvertretern von fehlenden oder verhinderten Vorstandsmitgliedern bestellen. Eine wiederholte Bestellung oder Verlängerung der Amtszeit ist zulässig, wenn dadurch die Amtszeit insgesamt ein Jahr nicht übersteigt. Während ihrer Amtszeit als Stellvertreter von Vorstandsmitgliedern können die Aufsichtsratsmitglieder keine Tätigkeit als Aufsichtsratsmitglied ausüben. Das Wettbewerbsverbot des § 88 gilt für sie nicht.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 105 Abs. 1** (Unvereinbarkeit: ein Aufsichtsratsmitglied kann nicht zugleich Vorstandsmitglied, dauernd Stellvertreter von Vorstandsmitgliedern, Prokurist oder zum gesamten Geschäftsbetrieb ermächtigter Handlungsbevollmächtigter der Gesellschaft sein). The sentence is read as one rule with a trigger (Aufsichtsratsmitglied) and four alternative offices.

Out of scope: **§ 105 Abs. 2** (temporary appointment of supervisory board members as deputies of management board members, the one-year limit, and the exemption from § 88). Its terms are not modelled here.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `supervisory_board_member` (trigger) | BOOL | `Ein Aufsichtsratsmitglied` | `supervisoryBoardMember` |
| `also_management_board_member` | BOOL | `zugleich Vorstandsmitglied` | `alsoManagementBoardMember` |
| `permanent_deputy_of_management_board` | BOOL | `dauernd Stellvertreter von Vorstandsmitgliedern` | `permanentDeputyOfManagementBoard` |
| `procuration_holder` | BOOL | `Prokurist` | `procurationHolder` |
| `general_commercial_agent` | BOOL | `zum gesamten Geschäftsbetrieb ermächtigter Handlungsbevollmächtigter der Gesellschaft` | `generalCommercialAgent` |

No element is an integer: Abs. 1 states no amount, period or count. The prohibition itself (`kann nicht ... sein`) is not an input element; `Holds` means that the listed combination applies.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of the four office elements holds (`holds` = `all` of the trigger and `any` of the four offices).
- **`Negated`:** the trigger holds but none of the four offices holds.
- **`Silent`:** the trigger fails. The person is not a supervisory board member, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS105`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsNegated` (trigger only, `Negated`) versus `factsProcuraHolds` (trigger and Prokurist, `Holds`). Only `procurationHolder` differs.
- `holds_requires_trigger_and_office`: `Holds` forces the trigger and at least one office.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/aufsichtsratsmitglied.json` (the member) and `seats/gesellschaft.json` (the company). `tests/mirror_cases.json` holds eight cases: `Holds` for each office alone (C1 to C4) and for all offices together (C8), `Negated` (trigger, no office), `Silent` (no trigger), and one trigger-flip case (C7).

Isolated flips: because the four offices form a disjunction, switching one office off from a `Holds` vector only changes the verdict when it is the sole office held. Each such flip (from C1, C2, C3 or C4) yields the same vector as C5 (`Negated`). Switching the trigger off from C1 yields C7 (`Silent`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model the appointment procedure under Abs. 2, the duration of deputy appointments, or the consequences of a concurrent office under company law.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
