# ZPO § 767 — Vollstreckungsabwehrklage

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 767, 830160, 830868, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Einwendungen, die den durch das Urteil festgestellten Anspruch selbst betreffen, sind von dem Schuldner im Wege der Klage bei dem Prozessgericht des ersten Rechtszuges geltend zu machen.</P><P>(2) Sie sind nur insoweit zulässig, als die Gründe, auf denen sie beruhen, erst nach dem Schluss der mündlichen Verhandlung, in der Einwendungen nach den Vorschriften dieses Gesetzes spätestens hätten geltend gemacht werden müssen, entstanden sind und durch Einspruch nicht mehr geltend gemacht werden können.</P><P>(3) Der Schuldner muss in der von ihm zu erhebenden Klage alle Einwendungen geltend machen, die er zur Zeit der Erhebung der Klage geltend zu machen imstande war.</P></Content>
```

## Tatbestand → elements

Modelled sentence: **§ 767 Abs. 2 Satz 1** (`Sie sind nur insoweit zulässig, als die Gründe, auf denen sie beruhen, erst nach dem Schluss der mündlichen Verhandlung … entstanden sind und durch Einspruch nicht mehr geltend gemacht werden können.`). The pronoun `Sie` refers to the objections (`Einwendungen`) defined in Abs. 1 Satz 1 (`Einwendungen, die den durch das Urteil festgestellten Anspruch selbst betreffen`). Abs. 1 is therefore used only to identify the objects of the sentence, as the trigger. Abs. 1 Satz 2 (place and form of the action), Abs. 2 as a whole beyond the modelled sentence, and Abs. 3 (duty to raise all objections in the action) are out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `objection_against_claim` (trigger) | BOOL | `Einwendungen, die den durch das Urteil festgestellten Anspruch selbst betreffen` (Abs. 1 Satz 1, referred to by `Sie` in Abs. 2) | `objectionAgainstClaim` |
| `grounds_arose_after_oral_hearing` | BOOL | `die Gründe, auf denen sie beruhen, erst nach dem Schluss der mündlichen Verhandlung, in der Einwendungen nach den Vorschriften dieses Gesetzes spätestens hätten geltend gemacht werden müssen, entstanden sind` | `groundsAroseAfterOralHearing` |
| `not_raisable_by_einspruch` | BOOL | `durch Einspruch nicht mehr geltend gemacht werden können` | `notRaisableByEinspruch` |

No element is an integer: the slice states no amount, period or count for this sentence. The consequence (`nur insoweit zulässig`) is not an input element. `Holds` means that the conditions of Abs. 2 Satz 1 are met for the objection.

## Verdict rule

- **`Holds`:** the trigger holds, `grounds_arose_after_oral_hearing` holds and `not_raisable_by_einspruch` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two conditions of Abs. 2 Satz 1 fails.
- **`Silent`:** the trigger fails. The objection is not one against the claim itself, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS767`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same objection with both conditions met, `Holds`, versus the same objection in which the grounds arose before the close of the oral hearing, `Negated`. Only `grounds_arose_after_oral_hearing` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions.
- `silent_requires_no_objection`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/schuldner.json` (Schuldner, the party raising the objection) and `seats/glaeubiger.json` (Gläubiger, the party holding the judgment). `tests/mirror_cases.json` holds six cases: `Holds`, three `Negated` cases (single failures and a double failure), and two `Silent` cases. The isolated flips from the `Holds` vector are covered: the trigger flip gives `Silent`, each condition flip gives `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met for the facts given. It does not model how the time of the grounds or the oral hearing is established, which objections are raised in the action under Abs. 3, or the procedural consequences of a decision under this norm.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
