# FamFG § 54 — Aufhebung oder Änderung der Entscheidung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 54, 183439, 184366, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Das Gericht kann die Entscheidung in der einstweiligen Anordnungssache aufheben oder ändern. Die Aufhebung oder Änderung erfolgt nur auf Antrag, wenn ein entsprechendes Hauptsacheverfahren nur auf Antrag eingeleitet werden kann. Dies gilt nicht, wenn die Entscheidung ohne vorherige Durchführung einer nach dem Gesetz notwendigen Anhörung erlassen wurde.</P><P>(2) Ist die Entscheidung in einer Familiensache ohne mündliche Verhandlung ergangen, ist auf Antrag auf Grund mündlicher Verhandlung erneut zu entscheiden.</P><P>(3) Zuständig ist das Gericht, das die einstweilige Anordnung erlassen hat. Hat es die Sache an ein anderes Gericht abgegeben oder verwiesen, ist dieses zuständig.</P><P>(4) Während eine einstweilige Anordnungssache beim Beschwerdegericht anhängig ist, ist die Aufhebung oder Änderung der angefochtenen Entscheidung durch das erstinstanzliche Gericht unzulässig.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 54 Abs. 2** (erneute Entscheidung nach einer Entscheidung in einer Familiensache ohne mündliche Verhandlung). The rule is the single sentence `Ist die Entscheidung in einer Familiensache ohne mündliche Verhandlung ergangen, ist auf Antrag auf Grund mündlicher Verhandlung erneut zu entscheiden.`

Out of scope: Abs. 1 (Aufhebung oder Änderung der Entscheidung in der einstweiligen Anordnungssache, including its own application and exception clauses), Abs. 3 (local competence) and Abs. 4 (appeal pending before the Beschwerdegericht).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `ohne_muendliche_verhandlung` (trigger) | BOOL | `ohne mündliche Verhandlung ergangen` | `ohneMuendlicheVerhandlung` |
| `familiensache` | BOOL | `in einer Familiensache` | `familiensache` |
| `antrag_gestellt` | BOOL | `auf Antrag` (with `auf Grund mündlicher Verhandlung`) | `antragGestellt` |

No element is an integer: the slice states no amount, period or count. The consequence (`erneut zu entscheiden`) is not an input element. `Holds` means that the condition of Abs. 2 is met and the re-decision applies.

## Verdict rule

- **`Holds`:** the trigger holds, `familiensache` holds and `antrag_gestellt` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the decision is not a Familiensache decision, or no application has been made.
- **`Silent`:** the trigger fails. The decision was not issued without oral hearing, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS54`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same decision with all conditions met, `Holds`, versus the same decision without application, `Negated`. Only `antrag_gestellt` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). `tests/mirror_cases.json` holds six cases: `Holds`, `Silent` (all false), `Negated` (trigger and no other condition), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, whether the decision was made without oral hearing in a given case, the reasons for a decision, or the procedure of the re-decision.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
