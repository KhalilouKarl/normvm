# FamFG § 89 — Ordnungsmittel

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 89, 225597, 226736, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Bei der Zuwiderhandlung gegen einen Vollstreckungstitel zur Herausgabe von Personen und zur Regelung des Umgangs kann das Gericht gegenüber dem Verpflichteten Ordnungsgeld und für den Fall, dass dieses nicht beigetrieben werden kann, Ordnungshaft anordnen. Verspricht die Anordnung eines Ordnungsgelds keinen Erfolg, kann das Gericht Ordnungshaft anordnen. Die Anordnungen ergehen durch Beschluss.</P><P>(2) Der Beschluss, der die Herausgabe der Person oder die Regelung des Umgangs anordnet, hat auf die Folgen einer Zuwiderhandlung gegen den Vollstreckungstitel hinzuweisen.</P><P>(3) Das einzelne Ordnungsgeld darf den Betrag von 25 000 Euro nicht übersteigen. Für den Vollzug der Haft gelten § 802g Abs. 1 Satz 2 und Abs. 2, die §§ 802h und 802j Abs. 1 der Zivilprozessordnung entsprechend.</P><P>(4) Die Festsetzung eines Ordnungsmittels unterbleibt, wenn der Verpflichtete Gründe vorträgt, aus denen sich ergibt, dass er die Zuwiderhandlung nicht zu vertreten hat. Werden Gründe, aus denen sich das fehlende Vertretenmüssen ergibt, nachträglich vorgetragen, wird die Festsetzung aufgehoben.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 89 Abs. 1** (Ordnungsgeld and Ordnungshaft bei Zuwiderhandlung gegen einen Herausgabe- oder Umgangstitel). The Holds rule is the Ordnungshaft condition of Satz 1 (fallback: Ordnungsgeld not collectable) and of Satz 2 (Ordnungsgeld promises no success). The verdict states whether these conditions are met. The power to order (`kann … anordnen`) is not modelled as an element.

Out of scope: Abs. 2 (Hinweispflicht in the Beschluss), Abs. 3 (25 000 EUR cap on a single Ordnungsgeld and Haftvollzug by reference to the ZPO), Abs. 4 (Vertretenmüssen and its later submission). Abs. 3 and Abs. 4 are separate rules with their own consequences and are not modelled here.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `zuwiderhandlung_titel` (trigger) | BOOL | `Bei der Zuwiderhandlung gegen einen Vollstreckungstitel zur Herausgabe von Personen und zur Regelung des Umgangs` (Abs. 1 Satz 1) | `zuwiderhandlungTitel` |
| `ordnungsgeld_nicht_beitreibbar` | BOOL | `für den Fall, dass dieses nicht beigetrieben werden kann` (Abs. 1 Satz 1) | `ordnungsgeldNichtBeitreibbar` |
| `ordnungsgeld_ohne_erfolg` | BOOL | `Verspricht die Anordnung eines Ordnungsgelds keinen Erfolg` (Abs. 1 Satz 2) | `ordnungsgeldOhneErfolg` |

No element is an integer: the modelled sentences state no amount, period or count. The consequence (`Ordnungshaft anordnen`) is not an input element. `Holds` means that the conditions for Ordnungshaft are met.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `ordnungsgeld_nicht_beitreibbar` or `ordnungsgeld_ohne_erfolg` holds (`holds` = `all` of the trigger and `any` of the two alternatives).
- **`Negated`:** the trigger holds but neither alternative holds, so Ordnungshaft is not available under Abs. 1.
- **`Silent`:** the trigger fails. No Zuwiderhandlung against such a title, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS89`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same contravention with the Satz 1 condition present (`Holds`) versus absent (`Negated`). Only `ordnungsgeld_nicht_beitreibbar` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_contravention`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/verpflichteter.json` (Verpflichteter). `tests/mirror_cases.json` holds six cases: `Holds` under Satz 1 alone, `Holds` under Satz 2 alone, `Holds` with both, `Negated` with no alternative, `Silent` with no contravention, and the trigger flip from the Satz 1 vector (`Silent`).

Note on isolated flips: because the two alternatives are disjunctive, flipping one of them from a `Holds` vector gives `Negated` only when the other is already absent. Both flips therefore produce the same vector, which is recorded once as `FAMFG89-C4-NO-ALTERNATIVE-NEGATED`.

## Scope and limits

The verdict only states whether the Ordnungshaft conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, the discretion of the court (`kann`), the Ordnungsgeld amount under Abs. 3, the Vertretenmüssen under Abs. 4, or the Hinweispflicht under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
