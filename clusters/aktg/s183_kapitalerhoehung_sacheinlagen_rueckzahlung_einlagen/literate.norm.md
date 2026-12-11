# AktG § 183 — Kapitalerhöhung mit Sacheinlagen; Rückzahlung von Einlagen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 183, 406124, 406852, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Wird eine Sacheinlage (§ 27 Abs. 1 und 2) gemacht, so müssen ihr Gegenstand, die Person, von der die Gesellschaft den Gegenstand erwirbt, und der Nennbetrag, bei Stückaktien die Zahl der bei der Sacheinlage zu gewährenden Aktien im Beschluß über die Erhöhung des Grundkapitals festgesetzt werden. Der Beschluß darf nur gefaßt werden, wenn die Einbringung von Sacheinlagen und die Festsetzungen nach Satz 1 ausdrücklich und ordnungsgemäß bekanntgemacht worden sind.</P><P>(2) § 27 Abs. 3 und 4 gilt entsprechend.</P><P>(3) Bei der Kapitalerhöhung mit Sacheinlagen hat eine Prüfung durch einen oder mehrere Prüfer stattzufinden. § 33 Abs. 3 bis 5, die §§ 34, 35 gelten sinngemäß.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 183 Abs. 1** (Festsetzungen im Beschluss über die Erhöhung des Grundkapitals bei Sacheinlagen und Voraussetzung der Beschlussfassung). Sentence 1 carries the determinations (`Gegenstand`, `Person`, `Nennbetrag` bzw. bei Stückaktien die Zahl der Aktien). Sentence 2 carries the announcement condition for the resolution. Out of scope: Abs. 2 (cross-reference to § 27 Abs. 3 and 4), Abs. 3 (audit by auditors, cross-references to § 33 Abs. 3 to 5 and §§ 34, 35). The reference `§ 27 Abs. 1 und 2` in the trigger is a cross-reference and is not modelled beyond the boolean trigger.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `sacheinlage_made` (trigger) | BOOL | `Wird eine Sacheinlage (§ 27 Abs. 1 und 2) gemacht` | `sacheinlageMade` |
| `determinations_fixed` | BOOL | `ihr Gegenstand, die Person, von der die Gesellschaft den Gegenstand erwirbt, und der Nennbetrag, bei Stückaktien die Zahl der bei der Sacheinlage zu gewährenden Aktien im Beschluß über die Erhöhung des Grundkapitals festgesetzt werden` | `determinationsFixed` |
| `announced_expressly_properly` | BOOL | `Der Beschluß darf nur gefaßt werden, wenn die Einbringung von Sacheinlagen und die Festsetzungen nach Satz 1 ausdrücklich und ordnungsgemäß bekanntgemacht worden sind` | `announcedExpresslyProperly` |

The alternative in the determinations element (Nennbetrag, or for Stückaktien the number of shares) is a single boolean: the resolution fixes the nominal amount or, for no-par shares, the number of shares. Seats ask both alternatives in one question. No element is an integer: the slice states no amount, period or count as a threshold.

The consequence (`Der Beschluß darf nur gefaßt werden`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** `sacheinlage_made`, `determinations_fixed` and `announced_expressly_properly` all hold (`holds` = `all` of the three).
- **`Negated`:** the trigger holds but at least one of the two conditions fails.
- **`Silent`:** the trigger fails. No Sacheinlage is made, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS183`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same contribution with all conditions met, `Holds`, versus the same contribution with the announcement not express and proper, `Negated`. Only `announced_expressly_properly` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the determinations and the announcement.
- `silent_requires_no_sacheinlage`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/sacheinleger.json` (Sacheinleger) and `seats/gesellschaft.json` (Gesellschaft). `tests/mirror_cases.json` holds six cases: `Holds`, `Silent` with the trigger flipped from the `Holds` vector, `Negated` with the determinations flipped, `Negated` with the announcement flipped, `Silent` with all elements false, and `Negated` with two failures.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model the content of the determinations, whether the contributed object is valued or whether the auditor's review under Abs. 3 took place, and it does not model the consequences of a resolution that does not meet these conditions.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
