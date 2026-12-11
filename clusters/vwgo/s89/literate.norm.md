# VwGO § 89 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 89, 134633, 135086, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Bei dem Gericht der Klage kann eine Widerklage erhoben werden, wenn der Gegenanspruch mit dem in der Klage geltend gemachten Anspruch oder mit den gegen ihn vorgebrachten Verteidigungsmitteln zusammenhängt. Dies gilt nicht, wenn in den Fällen des § 52 Nr. 1 für die Klage wegen des Gegenanspruchs ein anderes Gericht zuständig ist.</P><P>(2) Bei Anfechtungs- und Verpflichtungsklagen ist die Widerklage ausgeschlossen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 89 Abs. 1** (Widerklage bei dem Gericht der Klage). Sentence 1 carries the rule (`Bei dem Gericht der Klage kann eine Widerklage erhoben werden, wenn der Gegenanspruch mit dem in der Klage geltend gemachten Anspruch oder mit den gegen ihn vorgebrachten Verteidigungsmitteln zusammenhängt.`). Sentence 2 (`Dies gilt nicht, wenn in den Fällen des § 52 Nr. 1 für die Klage wegen des Gegenanspruchs ein anderes Gericht zuständig ist.`) is modelled as a negative condition.

Out of scope: **Abs. 2** (`Bei Anfechtungs- und Verpflichtungsklagen ist die Widerklage ausgeschlossen.`). Abs. 2 is a separate exclusion for action types and is not modelled here. The content of § 52 Nr. 1 appears only as a cross-reference and enters only as the Boolean `other_court_under_52_nr1`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `counterclaim_at_court_of_action` (trigger) | BOOL | `Bei dem Gericht der Klage kann eine Widerklage erhoben werden` | `counterclaimAtCourtOfAction` |
| `counterclaim_connected` | BOOL | `wenn der Gegenanspruch mit dem in der Klage geltend gemachten Anspruch oder mit den gegen ihn vorgebrachten Verteidigungsmitteln zusammenhängt` | `counterclaimConnected` |
| `other_court_under_52_nr1` | BOOL | `in den Fällen des § 52 Nr. 1 für die Klage wegen des Gegenanspruchs ein anderes Gericht zuständig ist` (Satz 2, exception) | `otherCourtUnder52Nr1` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`kann ... erhoben werden`, admissibility of the counterclaim at this court) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `counterclaim_connected` holds, and `other_court_under_52_nr1` does not hold (`holds` = `all` of the trigger, the connection, and `not` of the exception).
- **`Negated`:** the trigger holds but the counterclaim is not connected, or the Satz 2 exception applies (or both).
- **`Silent`:** the trigger fails. No counterclaim is brought at the court of the action, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS89`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same counterclaim with all conditions met, `Holds`, versus the same counterclaim with the Satz 2 exception present, `Negated`. Only `other_court_under_52_nr1` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the connection, and the absence of the exception.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). The connection question in each seat names both alternatives of Satz 1 (the claim asserted in the action, and the defences raised against it). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (exception present, connection absent, and both), `Silent` (trigger absent with and without other elements, and all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; connection flip and exception flip give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model the reasons for connection, the assessment of whether the defence or claim is well founded, the Abs. 2 exclusion for Anfechtungs- and Verpflichtungsklagen, or the procedural consequences of an admitted or rejected counterclaim.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
