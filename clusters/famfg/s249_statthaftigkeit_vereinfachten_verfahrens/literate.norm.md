# FamFG § 249 — Statthaftigkeit des vereinfachten Verfahrens

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 249, 423264, 424060, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Auf Antrag wird der Unterhalt eines minderjährigen Kindes, das mit dem in Anspruch genommenen Elternteil nicht in einem Haushalt lebt, im vereinfachten Verfahren festgesetzt, soweit der Unterhalt vor Berücksichtigung der Leistungen nach § 1612b oder § 1612c des Bürgerlichen Gesetzbuchs das 1,2fache des Mindestunterhalts nach § 1612a Abs. 1 des Bürgerlichen Gesetzbuchs nicht übersteigt.</P><P>(2) Das vereinfachte Verfahren ist nicht statthaft, wenn zum Zeitpunkt, in dem der Antrag oder eine Mitteilung über seinen Inhalt dem Antragsgegner zugestellt wird, über den Unterhaltsanspruch des Kindes entweder ein Gericht entschieden hat, ein gerichtliches Verfahren anhängig ist oder ein zur Zwangsvollstreckung geeigneter Schuldtitel errichtet worden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 249 Abs. 1** (Festsetzung des Unterhalts eines minderjährigen Kindes im vereinfachten Verfahren auf Antrag). The sentence `Auf Antrag wird der Unterhalt eines minderjährigen Kindes, das mit dem in Anspruch genommenen Elternteil nicht in einem Haushalt lebt, im vereinfachten Verfahren festgesetzt, soweit ... nicht übersteigt.` carries the four conditions below. The consequence (`festgesetzt`) is not an input.

Out of scope: **Abs. 2** (Nichtstatthaftigkeit, wenn zum Zeitpunkt der Zustellung eine gerichtliche Entscheidung, ein anhängiges Verfahren oder ein Schuldtitel besteht). Abs. 2 is a separate sentence with its own timing condition and its own consequence, so it is not modelled here and is not borrowed into Abs. 1. The definitions of `§ 1612a Abs. 1`, `§ 1612b` and `§ 1612c BGB` are referenced only and their amounts are not stated in the slice.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `antrag_gestellt` (trigger) | BOOL | `Auf Antrag` | `antragGestellt` |
| `kind_minderjaehrig` | BOOL | `eines minderjährigen Kindes` | `kindMinderjaehrig` |
| `nicht_im_selben_haushalt` | BOOL | `das mit dem in Anspruch genommenen Elternteil nicht in einem Haushalt lebt` | `nichtImSelbenHaushalt` |
| `unterhalt_bis_1_2_mindestunterhalt` | BOOL | `soweit der Unterhalt vor Berücksichtigung der Leistungen nach § 1612b oder § 1612c des Bürgerlichen Gesetzbuchs das 1,2fache des Mindestunterhalts nach § 1612a Abs. 1 des Bürgerlichen Gesetzbuchs nicht übersteigt` | `unterhaltBis12Mindestunterhalt` |

No element is an integer. The slice gives the threshold only as the multiplier `1,2fache` of a base amount that the slice does not state, so the threshold is modelled as a Boolean condition (`übersteigt nicht`) and no amount is invented.

## Verdict rule

- **`Holds`:** `antrag_gestellt` holds, and `kind_minderjaehrig`, `nicht_im_selben_haushalt` and `unterhalt_bis_1_2_mindestunterhalt` all hold (`holds` = `all` of the four elements).
- **`Negated`:** `antrag_gestellt` holds but at least one of the three other conditions fails.
- **`Silent`:** `antrag_gestellt` fails. Abs. 1 is not engaged, because the procedure is only opened auf Antrag.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS249`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application with all conditions met, `Holds`, versus the same application where the Mindestunterhalt threshold condition fails, `Negated`. Only `unterhalt_bis_1_2_mindestunterhalt` differs.
- `holds_requires_all_elements`: `Holds` forces the application and every condition of Abs. 1.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner, the Elternteil in Anspruch genommen). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (several failures), `Silent` (no application, all false), `Silent` (no application, other conditions true), and `Negated` for each isolated failure of one of the three non-trigger elements from the `Holds` vector. The isolated flip of the trigger from the `Holds` vector is the `Silent` case `FAMFG249-C4-TRIGGER-ABSENT-SILENT`.

## Scope and limits

- The word `soweit` (to the extent) in Abs. 1 limits the simplified procedure to the part of the maintenance up to the threshold. The model reduces this to one Boolean for the whole claim (`übersteigt nicht`) and does not model partial festsetzung of an amount above the threshold.
- The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not establish the facts, the amount of the Mindestunterhalt, or the effect of benefits under § 1612b or § 1612c BGB.
- Abs. 2 is not modelled (see above).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
