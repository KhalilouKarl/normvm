# FamFG § 142 — Einheitliche Endentscheidung; Abweisung des Scheidungsantrags

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 142, 292378, 293115, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Im Fall der Scheidung ist über sämtliche im Verbund stehenden Familiensachen durch einheitlichen Beschluss zu entscheiden. Dies gilt auch, soweit eine Versäumnisentscheidung zu treffen ist.</P><P>(2) Wird der Scheidungsantrag abgewiesen, werden die Folgesachen gegenstandslos. Dies gilt nicht für Folgesachen nach § 137 Abs. 3 sowie für Folgesachen, hinsichtlich derer ein Beteiligter vor der Entscheidung ausdrücklich erklärt hat, sie fortführen zu wollen. Diese werden als selbständige Familiensachen fortgeführt.</P><P>(3) Enthält der Beschluss nach Absatz 1 eine Entscheidung über den Versorgungsausgleich, so kann insoweit bei der Verkündung auf die Beschlussformel Bezug genommen werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 142 Abs. 2 Satz 1** (Folgesachen werden gegenstandslos, wenn der Scheidungsantrag abgewiesen wird). The exceptions in **Abs. 2 Satz 2** (`Dies gilt nicht für ...`) are modelled as negated conditions. The clause `Diese werden als selbständige Familiensachen fortgeführt.` is a consequence and is not modelled as an input.

Out of scope: Abs. 1 (einheitlicher Beschluss, Versäumnisentscheidung), Abs. 2 Satz 3 (`Diese werden als selbständige Familiensachen fortgeführt`, consequence only), Abs. 3 (Versorgungsausgleich). The content of § 137 Abs. 3 is not modelled; it enters only as the Boolean `folgesache_137_abs3`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `divorce_petition_dismissed` (trigger) | BOOL | `Wird der Scheidungsantrag abgewiesen` | `divorcePetitionDismissed` |
| `folgesache_137_abs3` | BOOL | `Dies gilt nicht für Folgesachen nach § 137 Abs. 3` (exception) | `folgesache137Abs3` |
| `continuation_declared` | BOOL | `für Folgesachen, hinsichtlich derer ein Beteiligter vor der Entscheidung ausdrücklich erklärt hat, sie fortführen zu wollen` (exception) | `continuationDeclared` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`werden die Folgesachen gegenstandslos`) is not an input element. `Holds` means that the consequence of Abs. 2 Satz 1 applies to the Folgesache under consideration.

## Verdict rule

- **`Holds`:** the trigger holds and neither exception of Satz 2 applies (`holds` = `divorce_petition_dismissed` AND NOT `folgesache_137_abs3` AND NOT `continuation_declared`).
- **`Negated`:** the trigger holds but at least one exception of Satz 2 applies.
- **`Silent`:** the trigger fails. The petition is not dismissed, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS142`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same dismissal with no exception, `Holds`, versus the same dismissal with the § 137 Abs. 3 exception present, `Negated`. Only `folgesache_137_abs3` differs.
- `holds_requires_all_elements`: `Holds` forces the dismissal and the absence of both exceptions.
- `silent_requires_no_dismissal`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). Both seats cover the statutory alternatives of `continuation_declared` (declaration by any party, `ein Beteiligter`). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (one exception), `Negated` (the other exception), `Negated` (both exceptions), and `Silent` (no dismissal, with and without exceptions). The isolated flips from the `Holds` vector are covered: the trigger flip gives `Silent`, each exception flip gives `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 and Satz 2 are met in the input facts for one Folgesache. It does not model the Verbund, the classification of a Folgesache, how the facts are established, or the procedural consequences of a decision under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
