# AktG § 137 — Abstimmung über Wahlvorschläge von Aktionären

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 137, 335550, 335956, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>Hat ein Aktionär einen Vorschlag zur Wahl von Aufsichtsratsmitgliedern nach § 127 gemacht und beantragt er in der Hauptversammlung die Wahl des von ihm Vorgeschlagenen, so ist über seinen Antrag vor dem Vorschlag des Aufsichtsrats zu beschließen, wenn es eine Minderheit der Aktionäre verlangt, deren Anteile zusammen den zehnten Teil des vertretenen Grundkapitals erreichen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 137 Satz 1** (the single sentence of the slice). The slice contains one rule: where a shareholder has made a nominee proposal under § 127 and requests the election of his nominee at the shareholders' meeting, the motion is voted on before the supervisory board's proposal if a minority demands it and the minority's combined shares reach one tenth of the represented share capital. The consequence (`ist ... zu beschließen`, the vote order) is not an input element. `Holds` means that the conditions are met.

Out of scope: the content of § 127 (the proposal procedure it cross-references), the rules on the supervisory board's proposal, and any other paragraph of § 137. The slice has no further subsection.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `proposal_under_127_made` (trigger) | BOOL | `Hat ein Aktionär einen Vorschlag zur Wahl von Aufsichtsratsmitgliedern nach § 127 gemacht` | `proposalMade` |
| `nominee_election_requested` | BOOL | `beantragt er in der Hauptversammlung die Wahl des von ihm Vorgeschlagenen` | `nomineeRequested` |
| `minority_demands_vote_order` | BOOL | `wenn es eine Minderheit der Aktionäre verlangt` | `minorityDemands` |
| `minority_share_bps` | BPS (0 to 10000) | `deren Anteile zusammen den zehnten Teil des vertretenen Grundkapitals erreichen` (one tenth = 1000 bps) | `minorityShareBps` |

The threshold `1000` bps is the arithmetic form of `den zehnten Teil`. No other number is taken from the slice.

## Verdict rule

- **`Holds`:** the trigger holds, `nominee_election_requested` and `minority_demands_vote_order` hold, and `minority_share_bps` is at least 1000 (`holds` = `all` of the trigger, the two Boolean conditions and `ge(minority_share_bps, 1000)`).
- **`Negated`:** the trigger holds but at least one condition fails, including a minority share below one tenth.
- **`Silent`:** the trigger fails. No nominee proposal under § 127 was made, so § 137 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS137`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same motion with the minority at exactly one tenth (1000 bps), `Holds`, versus 999 bps, `Negated`. Only `minorityShareBps` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, both Boolean conditions and the one-tenth threshold.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragstellender_aktionaer.json` (the shareholder who made the nominee proposal) and `seats/gesellschaft.json` (the company, through its management and supervisory boards). `tests/mirror_cases.json` holds eight cases: `Holds` (exactly one tenth and above one tenth), `Negated` (multiple failures), `Silent` (no proposal), one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the others give `Negated`), and the 999 bps boundary.

## Scope and limits

The verdict only states whether the conditions of § 137 Satz 1 are met in the input facts. It does not model how the share capital or the represented capital is established, how a minority's shares are counted, or the procedural consequences of the vote order.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
