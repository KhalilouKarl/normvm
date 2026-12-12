# FamFG § 84a — Änderung der Kostenentscheidung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 84a, 219684, 221150, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Wird die Wertfestsetzung für die Gerichtsgebühren <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">nach § 55 Absatz 3 des Gesetzes über Gerichtskosten in Familiensachen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">nach § 79 Absatz 2 des Gerichts- und Notarkostengesetzes,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">infolge einer Beschwerde gegen die Festsetzung des Verfahrenswerts nach § 59 des Gesetzes über Gerichtskosten in Familiensachen oder</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">infolge einer Beschwerde gegen die Festsetzung des Geschäftswerts nach § 83 des Gerichts- und Notarkostengesetzes</LA></DD></DL>geändert, so kann das Gericht seine getroffene Kostenentscheidung von Amts wegen ändern. Wird die Kostenentscheidung nach Satz 1 geändert, ist auch eine bereits erfolgte Kostenfestsetzung von Amts wegen zu ändern.</P><P>(2) Für die Entscheidung nach Absatz 1 Satz 1 gilt § 42 Absatz 2 entsprechend. Vor der Entscheidung sind die Beteiligten zu hören. Die Änderung der Kostenentscheidung ist nur innerhalb von sechs Monaten zulässig, nachdem die Änderung der Wertfestsetzung Rechtskraft erlangt hat. Die Änderung der Kostenentscheidung hat keine Änderung der übrigen Teile des Beschlusses zur Folge.</P><P>(3) Entscheidungen nach Absatz 1 Satz 1 sind unanfechtbar. Auf Entscheidungen nach Absatz 1 Satz 2 ist § 85 anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 84a Abs. 2 Satz 3** (Frist für die Änderung der Kostenentscheidung). Sentence 3 reads: `Die Änderung der Kostenentscheidung ist nur innerhalb von sechs Monaten zulässig, nachdem die Änderung der Wertfestsetzung Rechtskraft erlangt hat.` Abs. 1 was not modelled because its only condition is the catalogue of value determinations, and its consequence (`kann das Gericht ... ändern`) is a power, not a further condition. The other sentences of Abs. 2 (`§ 42 Absatz 2` entsprechend, Anhörung der Beteiligten, Änderung der übrigen Teile des Beschlusses) and Abs. 3 are out of scope. The cross-reference to § 42 Absatz 2 is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `kostenentscheidung_geaendert` (trigger) | BOOL | `Die Änderung der Kostenentscheidung` (Abs. 2 Satz 3, the act whose time limit is set) | `kostenentscheidungGeaendert` |
| `wertfestsetzung_rechtskraft` | BOOL | `nachdem die Änderung der Wertfestsetzung Rechtskraft erlangt hat` | `wertfestsetzungRechtskraft` |
| `innerhalb_sechs_monaten` | BOOL | `nur innerhalb von sechs Monaten zulässig` | `innerhalbSechsMonaten` |

No element is an integer: the period is stated in months, so it is modelled as the Boolean `innerhalb_sechs_monaten` and not as a day count. The consequence (`zulässig`) is not an input element. `Holds` means that the change of the costs decision is permitted under Abs. 2 Satz 3.

## Verdict rule

- **`Holds`:** the trigger holds, `wertfestsetzung_rechtskraft` holds and `innerhalb_sechs_monaten` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the change of the value determination has not become final, or the change falls outside the six-month period (or both).
- **`Silent`:** the trigger fails. No change of the costs decision is sought, so Abs. 2 Satz 3 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS84a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same change after Rechtskraft, inside the six-month period (`Holds`), versus the same change outside the period (`Negated`). Only `innerhalb_sechs_monaten` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, Rechtskraft and the six-month period.
- `silent_requires_no_change`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). `tests/mirror_cases.json` holds six cases: `Holds`, two `Negated` cases (multiple failures, and each single failure), `Silent` (no change sought, all false), and an isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 3 are met in the input facts. It does not model when Rechtskraft occurs, how the six-month period is computed, the Anhörung under Abs. 2 Satz 2, or the procedural consequences of a change under Abs. 1 Satz 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
