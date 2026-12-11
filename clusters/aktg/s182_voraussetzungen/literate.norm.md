# AktG § 182 — Voraussetzungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 182, 404334, 405831, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Eine Erhöhung des Grundkapitals gegen Einlagen kann nur mit einer Mehrheit beschlossen werden, die mindestens drei Viertel des bei der Beschlußfassung vertretenen Grundkapitals umfaßt. Die Satzung kann eine andere Kapitalmehrheit, für die Ausgabe von Vorzugsaktien ohne Stimmrecht jedoch nur eine größere Kapitalmehrheit bestimmen. Sie kann weitere Erfordernisse aufstellen. Die Kapitalerhöhung kann nur durch Ausgabe neuer Aktien ausgeführt werden. Bei Gesellschaften mit Stückaktien muß sich die Zahl der Aktien in demselben Verhältnis wie das Grundkapital erhöhen.</P><P>(2) Sind mehrere Gattungen von stimmberechtigten Aktien vorhanden, so bedarf der Beschluß der Hauptversammlung zu seiner Wirksamkeit der Zustimmung der Aktionäre jeder Gattung. Über die Zustimmung haben die Aktionäre jeder Gattung einen Sonderbeschluß zu fassen. Für diesen gilt Absatz 1.</P><P>(3) Sollen die neuen Aktien für einen höheren Betrag als den geringsten Ausgabebetrag ausgegeben werden, so ist der Mindestbetrag, unter dem sie nicht ausgegeben werden sollen, im Beschluß über die Erhöhung des Grundkapitals festzusetzen.</P><P>(4) Das Grundkapital soll nicht erhöht werden, solange ausstehende Einlagen auf das bisherige Grundkapital noch erlangt werden können. Für Versicherungsgesellschaften kann die Satzung etwas anderes bestimmen. Stehen Einlagen in verhältnismäßig unerheblichem Umfang aus, so hindert dies die Erhöhung des Grundkapitals nicht.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 182 Abs. 1** (Mehrheit und Ausgabe neuer Aktien bei der Erhöhung des Grundkapitals gegen Einlagen). Satz 1 carries the majority condition, Satz 4 the execution by new shares and Satz 5 the proportional increase for Gesellschaften mit Stückaktien.

Out of scope: Abs. 1 Satz 2 and Satz 3 (the Satzung may set a different capital majority, a larger majority for Vorzugsaktien ohne Stimmrecht, and further requirements). These Satzung alternatives are not modelled, so the verdict does not cover a Satzung that sets another majority. Also out of scope: Abs. 2 (several classes of voting shares and Sonderbeschluss), Abs. 3 (minimum issue amount) and Abs. 4 (outstanding contributions).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `capital_increase_against_contributions` (trigger) | BOOL | `Eine Erhöhung des Grundkapitals gegen Einlagen` (Satz 1) | `capitalIncreaseAgainstContributions` |
| `three_quarter_majority_represented` | BOOL | `nur mit einer Mehrheit beschlossen werden, die mindestens drei Viertel des bei der Beschlußfassung vertretenen Grundkapitals umfaßt` (Satz 1) | `threeQuarterMajorityRepresented` |
| `executed_by_new_shares` | BOOL | `Die Kapitalerhöhung kann nur durch Ausgabe neuer Aktien ausgeführt werden.` (Satz 4) | `executedByNewShares` |
| `no_par_value_shares` | BOOL | `Bei Gesellschaften mit Stückaktien` (Satz 5, condition) | `noParValueShares` |
| `share_count_proportional` | BOOL | `muß sich die Zahl der Aktien in demselben Verhältnis wie das Grundkapital erhöhen.` (Satz 5) | `shareCountProportional` |

No element is an integer: the slice states the majority as the fraction `drei Viertel`, which is modelled as the Boolean `three_quarter_majority_represented` and not as a number. The consequence (`beschlossen werden` as a legal effect) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** `three_quarter_majority_represented` holds, `executed_by_new_shares` holds, and either `no_par_value_shares` does not hold or `share_count_proportional` holds. The `holds` block is `all` of the first two elements and `any` of `not no_par_value_shares` and `share_count_proportional`.
- **`Negated`:** the trigger holds but the majority, the new-shares execution or the Stückaktien proportionality condition fails.
- **`Silent`:** the trigger fails. No capital increase against contributions is resolved, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS182`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same capital increase with the majority reaching three quarters (`Holds`) versus the same increase with the majority below three quarters (`Negated`). Only `three_quarter_majority_represented` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the majority, the new-shares execution and the Stückaktien condition.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/gesellschaft.json` (Gesellschaft, management board) and `seats/aktionaer.json` (Aktionär). `tests/mirror_cases.json` holds eight cases: two `Holds` cases (with and without Stückaktien), `Negated` (multiple failures), `Silent` (no capital increase, all false), and one isolated flip per element from a `Holds` vector. The proportionality element's isolated flip is the same input vector as the Stückaktien flip (`AKTG182-C8`), because from a `Holds` vector with Stückaktien the only way to flip the proportionality element is the same vector. No separate case is listed for it.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1, 4 and 5 are met in the input facts. It does not model the Satzung alternatives of Satz 2 and 3, the class-vote rules of Abs. 2, or how the facts are established.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
