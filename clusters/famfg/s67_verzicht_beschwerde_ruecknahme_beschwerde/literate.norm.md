# FamFG § 67 — Verzicht auf die Beschwerde; Rücknahme der Beschwerde

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 67, 196516, 197200, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Die Beschwerde ist unzulässig, wenn der Beschwerdeführer hierauf nach Bekanntgabe des Beschlusses durch Erklärung gegenüber dem Gericht verzichtet hat.</P><P>(2) Die Anschlussbeschwerde ist unzulässig, wenn der Anschlussbeschwerdeführer hierauf nach Einlegung des Hauptrechtsmittels durch Erklärung gegenüber dem Gericht verzichtet hat.</P><P>(3) Der gegenüber einem anderen Beteiligten erklärte Verzicht hat die Unzulässigkeit der Beschwerde nur dann zur Folge, wenn dieser sich darauf beruft.</P><P>(4) Der Beschwerdeführer kann die Beschwerde bis zum Erlass der Beschwerdeentscheidung durch Erklärung gegenüber dem Gericht zurücknehmen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 67 Abs. 1** (Unzulässigkeit der Beschwerde nach Verzicht des Beschwerdeführers). The rule is one sentence: `Die Beschwerde ist unzulässig, wenn der Beschwerdeführer hierauf nach Bekanntgabe des Beschlusses durch Erklärung gegenüber dem Gericht verzichtet hat.` The consequence (`ist unzulässig`) is not an input element; `Holds` means that the consequence applies.

Out of scope: Abs. 2 (Anschlussbeschwerde), Abs. 3 (waiver declared to another party, which has the effect only if that party invokes it), Abs. 4 (withdrawal of the appeal).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `waiver_declared` (trigger) | BOOL | `Der Beschwerdeführer hierauf ... verzichtet hat` | `waiverDeclared` |
| `declared_after_announcement` | BOOL | `nach Bekanntgabe des Beschlusses` | `declaredAfterAnnouncement` |
| `declared_to_court` | BOOL | `durch Erklärung gegenüber dem Gericht` | `declaredToCourt` |

No element is an integer: the slice states no period, amount or count. The waiver is the trigger: without it the norm is not engaged (`Silent`).

## Verdict rule

- **`Holds`:** `waiver_declared`, `declared_after_announcement` and `declared_to_court` all hold.
- **`Negated`:** the waiver was declared, but the timing condition or the form condition fails.
- **`Silent`:** no waiver was declared. § 67 Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS67`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same waiver declared after announcement and to the court, `Holds`, versus the same waiver with `declared_after_announcement` absent, `Negated`. Only that element differs.
- `holds_requires_all_elements`: `Holds` forces all three conditions.
- `silent_requires_no_waiver`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/beschwerdefuehrer.json` (Beschwerdeführer) and `seats/beschwerdegegner.json` (Beschwerdegegner). `tests/mirror_cases.json` holds eight cases, one per input vector: `Holds`, `Negated` (multiple failures), three `Silent` vectors (no waiver), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the waiver is established, whether a waiver to another party under Abs. 3 is invoked, or the procedural consequences of an inadmissible appeal.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
