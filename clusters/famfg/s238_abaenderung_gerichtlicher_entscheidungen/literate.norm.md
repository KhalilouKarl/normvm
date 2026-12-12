# FamFG § 238 — Abänderung gerichtlicher Entscheidungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 238, 411871, 413296, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Enthält eine in der Hauptsache ergangene Endentscheidung des Gerichts eine Verpflichtung zu künftig fällig werdenden wiederkehrenden Leistungen, kann jeder Teil die Abänderung beantragen. Der Antrag ist zulässig, sofern der Antragsteller Tatsachen vorträgt, aus denen sich eine wesentliche Veränderung der der Entscheidung zugrunde liegenden tatsächlichen oder rechtlichen Verhältnisse ergibt.</P><P>(2) Der Antrag kann nur auf Gründe gestützt werden, die nach Schluss der Tatsachenverhandlung des vorausgegangenen Verfahrens entstanden sind und deren Geltendmachung durch Einspruch nicht möglich ist oder war.</P><P>(3) Die Abänderung ist zulässig für die Zeit ab Rechtshängigkeit des Antrags. Ist der Antrag auf Erhöhung des Unterhalts gerichtet, ist er auch zulässig für die Zeit, für die nach den Vorschriften des bürgerlichen Rechts Unterhalt für die Vergangenheit verlangt werden kann. Ist der Antrag auf Herabsetzung des Unterhalts gerichtet, ist er auch zulässig für die Zeit ab dem Ersten des auf ein entsprechendes Auskunfts- oder Verzichtsverlangen des Antragstellers folgenden Monats. Für eine mehr als ein Jahr vor Rechtshängigkeit liegende Zeit kann eine Herabsetzung nicht verlangt werden.</P><P>(4) Liegt eine wesentliche Veränderung der tatsächlichen oder rechtlichen Verhältnisse vor, ist die Entscheidung unter Wahrung ihrer Grundlagen anzupassen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 238 Abs. 1** (Abänderung einer in der Hauptsache ergangenen Endentscheidung über künftig fällig werdende wiederkehrende Leistungen). Sentence 1 carries the trigger and the first condition (`Enthält eine in der Hauptsache ergangene Endentscheidung des Gerichts eine Verpflichtung zu künftig fällig werdenden wiederkehrenden Leistungen`). Sentence 2 carries the second condition (`Der Antrag ist zulässig, sofern der Antragsteller Tatsachen vorträgt, aus denen sich eine wesentliche Veränderung der der Entscheidung zugrunde liegenden tatsächlichen oder rechtlichen Verhältnisse ergibt.`). The consequence of Satz 1 (`kann jeder Teil die Abänderung beantragen`) and the admissibility wording of Satz 2 (`ist zulässig`) are not input elements.

Out of scope: Abs. 2 (grounds arising after the close of the oral hearing), Abs. 3 (time from which a modification is admissible, including the maintenance-specific rules and the one-year limit for reductions), and Abs. 4 (adaptation of the decision once a substantial change exists).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `final_decision_in_main_proceedings` (trigger) | BOOL | `Enthält eine in der Hauptsache ergangene Endentscheidung des Gerichts` | `finalDecisionInMainProceedings` |
| `recurring_future_obligation` | BOOL | `eine Verpflichtung zu künftig fällig werdenden wiederkehrenden Leistungen` | `recurringFutureObligation` |
| `substantial_change_alleged` | BOOL | `sofern der Antragsteller Tatsachen vorträgt, aus denen sich eine wesentliche Veränderung der der Entscheidung zugrunde liegenden tatsächlichen oder rechtlichen Verhältnisse ergibt` | `substantialChangeAlleged` |

No element is an integer: the slice of Abs. 1 states no amount, period or count. The trigger is the decision type, so an interim order outside the main proceedings is Silent. The consequence (`kann jeder Teil die Abänderung beantragen`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `recurring_future_obligation` holds and `substantial_change_alleged` holds (`holds` = `all` of the two conditions).
- **`Negated`:** the trigger holds but at least one of the two conditions fails. Example: `Negated` with the recurring obligation absent (`factsNoRecurring`).
- **`Silent`:** the trigger fails. The decision is not a final decision in the main proceedings, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS238`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same final decision with the substantial change alleged, `Holds` with the recurring obligation present, versus `Negated` with it absent. Only `recurring_future_obligation` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions.
- `silent_requires_no_trigger`: `Silent` is reached only when the decision is not a final decision in the main proceedings.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). The question on the substantial change covers both alternatives of the statute, `tatsächlichen` and `rechtlichen Verhältnisse`, in one question. `tests/mirror_cases.json` holds eight cases, one for every input vector of the three elements: `Holds`, `Negated` (one failing condition), `Negated` (both conditions failing), `Silent` (four vectors without the trigger), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the two condition flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, whether a decision contains a recurring obligation in a given case, the time from which a modification is admissible under Abs. 3, or the adaptation of the decision under Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
