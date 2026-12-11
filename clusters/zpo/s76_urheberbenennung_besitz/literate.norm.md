# ZPO § 76 — Urheberbenennung bei Besitz

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 76, 196098, 197460, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Wer als Besitzer einer Sache verklagt ist, die er auf Grund eines Rechtsverhältnisses der im § 868 des Bürgerlichen Gesetzbuchs bezeichneten Art zu besitzen behauptet, kann vor der Verhandlung zur Hauptsache unter Einreichung eines Schriftsatzes, in dem er den mittelbaren Besitzer benennt, und einer Streitverkündungsschrift die Ladung des mittelbaren Besitzers zur Erklärung beantragen. Bis zu dieser Erklärung oder bis zum Schluss des Termins, in dem sich der Benannte zu erklären hat, kann der Beklagte die Verhandlung zur Hauptsache verweigern.</P><P>(2) Bestreitet der Benannte die Behauptung des Beklagten oder erklärt er sich nicht, so ist der Beklagte berechtigt, dem Klageantrage zu genügen.</P><P>(3) Wird die Behauptung des Beklagten von dem Benannten als richtig anerkannt, so ist dieser berechtigt, mit Zustimmung des Beklagten an dessen Stelle den Prozess zu übernehmen. Die Zustimmung des Klägers ist nur insoweit erforderlich, als er Ansprüche geltend macht, die unabhängig davon sind, dass der Beklagte auf Grund eines Rechtsverhältnisses der im Absatz 1 bezeichneten Art besitzt.</P><P>(4) Hat der Benannte den Prozess übernommen, so ist der Beklagte auf seinen Antrag von der Klage zu entbinden. Die Entscheidung ist in Ansehung der Sache selbst auch gegen den Beklagten wirksam und vollstreckbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 76 Abs. 1 Satz 1** (Ladung des mittelbaren Besitzers auf Antrag des als Besitzer verklagten Beklagten). The conditions are taken from the words `Wer als Besitzer einer Sache verklagt ist`, `die er auf Grund eines Rechtsverhältnisses der im § 868 des Bürgerlichen Gesetzbuchs bezeichneten Art zu besitzen behauptet`, `unter Einreichung eines Schriftsatzes, in dem er den mittelbaren Besitzer benennt, und einer Streitverkündungsschrift` and `vor der Verhandlung zur Hauptsache`. The consequence (`die Ladung des mittelbaren Besitzers zur Erklärung beantragen`) and the right to refuse the hearing on the merits (`kann der Beklagte die Verhandlung zur Hauptsache verweigern`) are not input elements.

Out of scope: Abs. 2 (Behandlung der Behauptung des Benannten), Abs. 3 (Übernahme des Prozesses durch den Benannten) and Abs. 4 (Entbindung des Beklagten von der Klage). § 868 BGB enters only as a reference in the words of the slice; its content is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `sued_as_possessor` (trigger) | BOOL | `Wer als Besitzer einer Sache verklagt ist` | `suedAsPossessor` |
| `possession_claimed_under_868` | BOOL | `die er auf Grund eines Rechtsverhältnisses der im § 868 des Bürgerlichen Gesetzbuchs bezeichneten Art zu besitzen behauptet` | `possessionClaimedUnder868` |
| `indirect_possessor_named_with_notice` | BOOL | `unter Einreichung eines Schriftsatzes, in dem er den mittelbaren Besitzer benennt, und einer Streitverkündungsschrift` | `indirectPossessorNamedWithNotice` |
| `before_main_hearing` | BOOL | `kann vor der Verhandlung zur Hauptsache` | `beforeMainHearing` |

No element is an integer: the slice states no amount, period or count for this subsection. The element `indirect_possessor_named_with_notice` is one filing requirement (Schriftsatz together with Streitverkündungsschrift) and is kept as a single condition.

## Verdict rule

- **`Holds`:** the trigger holds, and `possession_claimed_under_868`, `indirect_possessor_named_with_notice` and `before_main_hearing` all hold (`holds` = `all` of the three conditions).
- **`Negated`:** the trigger holds but at least one of the three conditions fails.
- **`Silent`:** the trigger fails. The defendant is not sued as possessor, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS76`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same action with all conditions met (`Holds`) versus the same action with the request made after the hearing on the merits (`Negated`). Only `before_main_hearing` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and every condition of Abs. 1.
- `silent_requires_not_sued`: `Silent` is reached only when the defendant is not sued as possessor.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). The seat question for `indirect_possessor_named_with_notice` covers both filing alternatives (Schriftsatz and Streitverkündungsschrift). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (trigger present, no further condition), `Silent` (not sued as possessor), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other three give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, the content of § 868 BGB, the procedural effects of the summons, or the rules of Abs. 2 to 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
