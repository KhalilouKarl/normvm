# FamFG § 237 — Unterhalt bei Feststellung der Vaterschaft

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 237, 410373, 411612, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Ein Antrag, durch den ein Mann auf Zahlung von Unterhalt für ein Kind in Anspruch genommen wird, ist, wenn die Vaterschaft des Mannes nach § 1592 Nr. 1 und 2 oder § 1593 des Bürgerlichen Gesetzbuchs nicht besteht, nur zulässig, wenn das Kind minderjährig und ein Verfahren auf Feststellung der Vaterschaft nach § 1600d des Bürgerlichen Gesetzbuchs anhängig ist.</P><P>(2) Ausschließlich zuständig ist das Gericht, bei dem das Verfahren auf Feststellung der Vaterschaft im ersten Rechtszug anhängig ist.</P><P>(3) Im Fall des Absatzes 1 kann Unterhalt lediglich in Höhe des Mindestunterhalts und gemäß den Altersstufen nach § 1612a Abs. 1 Satz 3 des Bürgerlichen Gesetzbuchs und unter Berücksichtigung der Leistungen nach § 1612b oder § 1612c des Bürgerlichen Gesetzbuchs beantragt werden. Das Kind kann einen geringeren Unterhalt verlangen. Im Übrigen kann in diesem Verfahren eine Herabsetzung oder Erhöhung des Unterhalts nicht verlangt werden.</P><P>(4) Vor Rechtskraft des Beschlusses, der die Vaterschaft feststellt, oder vor Wirksamwerden der Anerkennung der Vaterschaft durch den Mann wird der Ausspruch, der die Verpflichtung zur Leistung des Unterhalts betrifft, nicht wirksam.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 237 Abs. 1** (Zulässigkeit eines Antrags, durch den ein Mann auf Zahlung von Unterhalt für ein Kind in Anspruch genommen wird). Sentence 1 of Abs. 1 is the only sentence modelled. Abs. 2 (ausschließliche Zuständigkeit), Abs. 3 (Höhe und Beschränkung des Unterhalts im Fall des Abs. 1) and Abs. 4 (Wirksamkeit des Ausspruchs vor Rechtskraft) are out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `paternity_not_established` (trigger) | BOOL | `wenn die Vaterschaft des Mannes nach § 1592 Nr. 1 und 2 oder § 1593 des Bürgerlichen Gesetzbuchs nicht besteht` | `paternityNotEstablished` |
| `child_minor` | BOOL | `wenn das Kind minderjährig` | `childMinor` |
| `paternity_proceeding_pending` | BOOL | `ein Verfahren auf Feststellung der Vaterschaft nach § 1600d des Bürgerlichen Gesetzbuchs anhängig ist` | `paternityProceedingPending` |

No element is an integer: the slice states no age, amount or period in this sentence. The consequence (`nur zulässig`) is not an input element. `Holds` means that the conditions of Abs. 1 sentence 1 are met, so the application is admissible under that sentence. The trigger is the condition under which Abs. 1 applies at all (paternity does not exist under the cited provisions); where paternity exists, the sentence does not engage and the verdict is `Silent`.

## Verdict rule

- **`Holds`:** the trigger holds, `child_minor` holds and `paternity_proceeding_pending` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the child is not a minor, or no paternity proceeding under § 1600d BGB is pending, or both.
- **`Silent`:** the trigger fails (paternity exists under § 1592 Nr. 1, § 1592 Nr. 2 or § 1593 BGB). Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS237`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with all conditions met, `Holds`, versus the same case with the child not a minor, `Negated`. Only `child_minor` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_no_paternity_gap`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller, the person pursuing the maintenance claim) and `seats/antragsgegner.json` (Antragsgegner, the man against whom the claim is made). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (two failures), `Silent` (all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 sentence 1 are met in the input facts. It does not model how paternity is established under §§ 1592, 1593 BGB, the age of the child beyond the minority condition, the court competence under Abs. 2, the amount limits under Abs. 3, or the effect of Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
