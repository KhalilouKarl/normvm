# ZPO § 694 — Widerspruch gegen den Mahnbescheid

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 694, 735420, 735804, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Der Antragsgegner kann gegen den Anspruch oder einen Teil des Anspruchs bei dem Gericht, das den Mahnbescheid erlassen hat, schriftlich Widerspruch erheben, solange der Vollstreckungsbescheid nicht verfügt ist.</P><P>(2) Ein verspäteter Widerspruch wird als Einspruch behandelt. Dies ist dem Antragsgegner, der den Widerspruch erhoben hat, mitzuteilen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 694 Abs. 1 Satz 1** (schriftlicher Widerspruch gegen den Anspruch oder einen Teil des Anspruchs beim Gericht, das den Mahnbescheid erlassen hat, solange der Vollstreckungsbescheid nicht verfügt ist). Abs. 2 (Behandlung eines verspäteten Widerspruchs als Einspruch sowie die Mitteilungspflicht) is out of scope and is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `widerspruch_submitted` (trigger) | BOOL | `kann gegen den Anspruch oder einen Teil des Anspruchs ... Widerspruch erheben` | `widerspruchSubmitted` |
| `in_writing` | BOOL | `schriftlich` | `inWriting` |
| `filed_with_issuing_court` | BOOL | `bei dem Gericht, das den Mahnbescheid erlassen hat` | `filedWithIssuingCourt` |
| `before_vollstreckungsbescheid` | BOOL | `solange der Vollstreckungsbescheid nicht verfügt ist` | `beforeVollstreckungsbescheid` |

The two alternatives of the object of the objection (`den Anspruch` or `einen Teil des Anspruchs`) are covered by the single trigger element, so they do not split the element. No element is an integer: the slice states no amount, period or count for this subsection. The consequence of the objection is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds and `in_writing`, `filed_with_issuing_court` and `before_vollstreckungsbescheid` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three form, court or time conditions fails.
- **`Silent`:** the trigger fails. No objection is filed, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS694`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same objection filed at the issuing court before the Vollstreckungsbescheid, `Holds`, versus the same objection not raised in writing, `Negated`. Only `in_writing` differs.
- `holds_requires_all_elements`: `Holds` forces every element of Abs. 1 Satz 1.
- `silent_requires_no_objection`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsgegner.json` (Antragsgegner) and `seats/antragsteller.json` (Antragsteller). `tests/mirror_cases.json` holds nine cases with distinct input vectors: `Holds`; `Silent` (no objection, all false); three `Negated` multi-failure cases; and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the three other flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, the time at which the Vollstreckungsbescheid was issued beyond the yes/no fact, or the consequences of Abs. 2 for a late objection.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
