# AktG § 136 — Ausschluß des Stimmrechts

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 136, 334426, 335269, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Niemand kann für sich oder für einen anderen das Stimmrecht ausüben, wenn darüber Beschluß gefaßt wird, ob er zu entlasten oder von einer Verbindlichkeit zu befreien ist oder ob die Gesellschaft gegen ihn einen Anspruch geltend machen soll. Für Aktien, aus denen der Aktionär nach Satz 1 das Stimmrecht nicht ausüben kann, kann das Stimmrecht auch nicht durch einen anderen ausgeübt werden.</P><P>(2) Ein Vertrag, durch den sich ein Aktionär verpflichtet, nach Weisung der Gesellschaft, des Vorstands oder des Aufsichtsrats der Gesellschaft oder nach Weisung eines abhängigen Unternehmens das Stimmrecht auszuüben, ist nichtig. Ebenso ist ein Vertrag nichtig, durch den sich ein Aktionär verpflichtet, für die jeweiligen Vorschläge des Vorstands oder des Aufsichtsrats der Gesellschaft zu stimmen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 136 Abs. 1 Satz 1** (Stimmverbot bei Beschlüssen über Entlastung, Befreiung von einer Verbindlichkeit oder Geltendmachung eines Anspruchs). The slice quotes it as `Niemand kann für sich oder für einen anderen das Stimmrecht ausüben, wenn darüber Beschluß gefaßt wird, ob er zu entlasten oder von einer Verbindlichkeit zu befreien ist oder ob die Gesellschaft gegen ihn einen Anspruch geltend machen soll.`

Out of scope: Abs. 1 Satz 2 (`Für Aktien, aus denen der Aktionär nach Satz 1 das Stimmrecht nicht ausüben kann, kann das Stimmrecht auch nicht durch einen anderen ausgeübt werden.`), which is a separate proxy-voting rule, and Abs. 2 (nichtig erklärte Stimmbindungsverträge). The word `Niemand` is the addressee and is not an element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `resolution_being_taken` (trigger) | BOOL | `wenn darüber Beschluß gefaßt wird` | `resolutionBeingTaken` |
| `resolution_concerns_discharge_release_or_claim` | BOOL | `ob er zu entlasten oder von einer Verbindlichkeit zu befreien ist oder ob die Gesellschaft gegen ihn einen Anspruch geltend machen soll` | `resolutionConcernsDischargeReleaseOrClaim` |
| `votes_for_self_or_other` | BOOL | `für sich oder für einen anderen das Stimmrecht ausüben` | `votesForSelfOrOther` |

No element is an integer: the slice states no amount, period or count. The consequence (the prohibition to vote) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, the resolution concerns discharge, release or a company claim against the person, and the person votes for themselves or for another person (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the subject-matter condition or the voting condition fails.
- **`Silent`:** the trigger fails. No resolution is taken, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS136`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same resolution with all conditions met, `Holds`, versus the same resolution where the subject matter is not covered, `Negated`. Only `resolution_concerns_discharge_release_or_claim` differs.
- `holds_requires_all_elements`: `Holds` forces each of the three conditions.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/betroffener_aktionaer.json` (Betroffener Aktionär) and `seats/gesellschaft.json` (Gesellschaft). Each seat question covers both alternatives of the subject-matter element (Entlastung, Befreiung von einer Verbindlichkeit, Anspruch der Gesellschaft) and both alternatives of the voting element (für sich, für einen anderen). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (subject not covered), `Silent` (no resolution, all false), the trigger flip from the `Holds` vector (`Silent`), and the isolated flips of the subject-matter and voting elements from the `Holds` vector (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not decide whether a person is a shareholder entitled to vote, how a particular resolution is characterised, or the consequences of a vote cast in breach of the prohibition, and it does not model Abs. 1 Satz 2 or Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
