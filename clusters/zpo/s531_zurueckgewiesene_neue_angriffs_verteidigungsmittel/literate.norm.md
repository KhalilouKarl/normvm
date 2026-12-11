# ZPO § 531 — Zurückgewiesene und neue Angriffs- und Verteidigungsmittel

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 531, 638001, 638931, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Angriffs- und Verteidigungsmittel, die im ersten Rechtszuge zu Recht zurückgewiesen worden sind, bleiben ausgeschlossen.</P><P>(2) Neue Angriffs- und Verteidigungsmittel sind nur zuzulassen, wenn sie <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">einen Gesichtspunkt betreffen, der vom Gericht des ersten Rechtszuges erkennbar übersehen oder für unerheblich gehalten worden ist,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">infolge eines Verfahrensmangels im ersten Rechtszug nicht geltend gemacht wurden oder</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">im ersten Rechtszug nicht geltend gemacht worden sind, ohne dass dies auf einer Nachlässigkeit der Partei beruht.</LA></DD> </DL>Das Berufungsgericht kann die Glaubhaftmachung der Tatsachen verlangen, aus denen sich die Zulässigkeit der neuen Angriffs- und Verteidigungsmittel ergibt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 531 Abs. 2 Satz 1** (Zulassung neuer Angriffs- und Verteidigungsmittel). The sentence `Neue Angriffs- und Verteidigungsmittel sind nur zuzulassen, wenn sie` is the rule. Its three alternatives `1.`, `2.` and `3.` are the grounds. Abs. 1 (exclusion of means rejected in the first instance) is not modelled: it contains only two conditions and falls below the three-condition threshold.

Out of scope: Abs. 2 Satz 2 (`Das Berufungsgericht kann die Glaubhaftmachung der Tatsachen verlangen ...`), which is a power of the court and not a condition of admission.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `new_means_in_appeal` (trigger) | BOOL | `Neue Angriffs- und Verteidigungsmittel` and the `im ersten Rechtszuge` contrast | trigger: the means is new |
| `overlooked_in_first_instance` | BOOL | `einen Gesichtspunkt betreffen, der vom Gericht des ersten Rechtszuges erkennbar übersehen oder für unerheblich gehalten worden ist` | ground Nr. 1 |
| `procedural_defect_in_first_instance` | BOOL | `infolge eines Verfahrensmangels im ersten Rechtszug nicht geltend gemacht wurden` | ground Nr. 2 |
| `no_party_negligence` | BOOL | `ohne dass dies auf einer Nachlässigkeit der Partei beruht` | ground Nr. 3 (the condition of the non-raising) |

No element is an integer: the slice states no period, amount or count. The consequence `zuzulassen` is not an input element. `Holds` means that the means is admitted under Abs. 2 Satz 1.

Ground Nr. 3 is split into a trigger part and a condition part only in the sense that the non-raising in the first instance is the trigger itself (`new_means_in_appeal`). The element `no_party_negligence` carries only the condition `ohne ... Nachlässigkeit der Partei`, so the non-raising fact is not counted twice.

## Verdict rule

- **`Holds`:** `new_means_in_appeal` holds and at least one of `overlooked_in_first_instance`, `procedural_defect_in_first_instance`, `no_party_negligence` holds (`holds` = `all` of the trigger and `any` of the three grounds).
- **`Negated`:** the means is new but no ground holds.
- **`Silent`:** the means is not new. Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS531`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same new means with ground Nr. 1 present (`Holds`) versus with no ground (`Negated`). Only `overlooked_in_first_instance` differs.
- `holds_requires_trigger_and_ground`: `Holds` forces the trigger and at least one ground.
- `silent_requires_not_new`: `Silent` is reached only when the means is not new.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/berufungsklaeger.json` (Berufungskläger) and `seats/berufungsbeklagter.json` (Berufungsbeklagter). Each seat asks one question per element, so every statutory ground (Nr. 1, Nr. 2, Nr. 3) is covered.

`tests/mirror_cases.json` holds seven cases:
- `Holds` with one ground only (Nr. 1, Nr. 2 and Nr. 3 each have a case), and `Holds` with all grounds.
- `Negated` with a new means and no ground.
- `Silent` with the trigger absent, both with other elements true and with all elements false.

Isolated boundary per element: the trigger is flipped from the all-true vector (`ZPO531-C2`) to `ZPO531-C6`, which gives `Silent`. Each ground is flipped from its single-ground `Holds` vector (`ZPO531-C1`, `ZPO531-C3`, `ZPO531-C4`). Each flip gives the same vector `ZPO531-C5`, which is `Negated`. This vector is therefore the isolated boundary for three grounds at once. The three flips cannot be separate vectors, because each single-ground `Holds` vector has exactly one true ground.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts. It does not model how the facts are established, whether the court exercises its power under Abs. 2 Satz 2, or the question whether a means was rejected in the first instance under Abs. 1.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
