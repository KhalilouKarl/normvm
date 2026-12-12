# ZPO § 323 — Abänderung von Urteilen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 323, 470703, 471549, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Enthält ein Urteil eine Verpflichtung zu künftig fällig werdenden wiederkehrenden Leistungen, kann jeder Teil die Abänderung beantragen. Die Klage ist nur zulässig, wenn der Kläger Tatsachen vorträgt, aus denen sich eine wesentliche Veränderung der der Entscheidung zugrunde liegenden tatsächlichen oder rechtlichen Verhältnisse ergibt.</P><P>(2) Die Klage kann nur auf Gründe gestützt werden, die nach Schluss der Tatsachenverhandlung des vorausgegangenen Verfahrens entstanden sind und deren Geltendmachung durch Einspruch nicht möglich ist oder war.</P><P>(3) Die Abänderung ist zulässig für die Zeit ab Rechtshängigkeit der Klage.</P><P>(4) Liegt eine wesentliche Veränderung der tatsächlichen oder rechtlichen Verhältnisse vor, ist die Entscheidung unter Wahrung ihrer Grundlagen anzupassen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 323 Abs. 1 Satz 1** (trigger: Urteil mit Verpflichtung zu künftig fällig werdenden wiederkehrenden Leistungen), **Abs. 1 Satz 2** (Zulässigkeit der Klage nur bei vorgetragener wesentlicher Veränderung) and **Abs. 2** (Klage nur auf Gründe nach Schluss der Tatsachenverhandlung, die durch Einspruch nicht geltend zu machen waren). Together these state the conditions under which the Abänderungsklage may rest on the grounds it asserts.

Out of scope: Abs. 1 Satz 1 "jeder Teil kann die Abänderung beantragen" (party capacity, not a condition of the modelled rule), Abs. 3 (time from which the modification is admissible, `Rechtshängigkeit`) and Abs. 4 (adjustment of the decision once a material change is present). Abs. 4 is the consequence of a material change and is not modelled as an input.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `judgment_recurring_obligation` (trigger) | BOOL | `Enthält ein Urteil eine Verpflichtung zu künftig fällig werdenden wiederkehrenden Leistungen` (Abs. 1 Satz 1) | `judgmentRecurringObligation` |
| `material_change_pleaded` | BOOL | `Die Klage ist nur zulässig, wenn der Kläger Tatsachen vorträgt, aus denen sich eine wesentliche Veränderung der der Entscheidung zugrunde liegenden tatsächlichen oder rechtlichen Verhältnisse ergibt` (Abs. 1 Satz 2) | `materialChangePleaded` |
| `grounds_after_hearing_close` | BOOL | `Gründe, die nach Schluss der Tatsachenverhandlung des vorausgegangenen Verfahrens entstanden sind` (Abs. 2) | `groundsAfterHearingClose` |
| `grounds_not_assertable_by_objection` | BOOL | `deren Geltendmachung durch Einspruch nicht möglich ist oder war` (Abs. 2) | `groundsNotAssertableByObjection` |

No element is an integer: the modelled sentences state no amount, count or day period. The consequence (`ist ... zulässig`, `ist anzupassen`) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 2 and Abs. 2 are met for the modelled Abänderungsklage.

## Verdict rule

- **`Holds`:** the trigger holds, and `material_change_pleaded`, `grounds_after_hearing_close` and `grounds_not_assertable_by_objection` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three conditions fails.
- **`Silent`:** the trigger fails. The judgment contains no obligation to recurring future payments, so § 323 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS323`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with all conditions met, `Holds`, versus the same facts with `grounds_after_hearing_close` absent, `Negated`. Only that element differs.
- `holds_requires_all_elements`: `Holds` forces each of the four elements.
- `silent_requires_no_obligation`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/klaeger.json` (Kläger der Abänderungsklage) and `seats/beklagter.json` (Beklagter der Abänderungsklage). Each seat question covers both alternatives of the element it maps to: `tatsächlichen oder rechtlichen Verhältnisse` (`material_change_pleaded`) and `nicht möglich ist oder war` (`grounds_not_assertable_by_objection`).

`tests/mirror_cases.json` holds seven cases with distinct input vectors: `Holds` (all true), `Negated` (multiple failures), `Silent` (all false), `Silent` (trigger flip from the `Holds` vector), and one isolated flip per remaining element from the `Holds` vector (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 2 and Abs. 2 are met by the input facts. It does not model how the facts are established, whether a material change has occurred, the content of the modified decision under Abs. 4, or the time limit under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
