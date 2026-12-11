# VwVfG § 28 — Anhörung Beteiligter

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 28, 88641, 90021, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Bevor ein Verwaltungsakt erlassen wird, der in Rechte eines Beteiligten eingreift, ist diesem Gelegenheit zu geben, sich zu den für die Entscheidung erheblichen Tatsachen zu äußern.</P><P>(2) Von der Anhörung kann abgesehen werden, wenn sie nach den Umständen des Einzelfalls nicht geboten ist, insbesondere wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">eine sofortige Entscheidung wegen Gefahr im Verzug oder im öffentlichen Interesse notwendig erscheint;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">durch die Anhörung die Einhaltung einer für die Entscheidung maßgeblichen Frist in Frage gestellt würde;</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">von den tatsächlichen Angaben eines Beteiligten, die dieser in einem Antrag oder einer Erklärung gemacht hat, nicht zu seinen Ungunsten abgewichen werden soll;</LA></DD> <DT>4.</DT><DD Font="normal"><LA Size="normal">die Behörde eine Allgemeinverfügung oder gleichartige Verwaltungsakte in größerer Zahl oder Verwaltungsakte mit Hilfe automatischer Einrichtungen erlassen will;</LA></DD> <DT>5.</DT><DD Font="normal"><LA Size="normal">Maßnahmen in der Verwaltungsvollstreckung getroffen werden sollen.</LA></DD> </DL> </P><P>(3) Eine Anhörung unterbleibt, wenn ihr ein zwingendes öffentliches Interesse entgegensteht.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 28 Abs. 1 Satz 1** (Anhörungspflicht vor Erlass eines Verwaltungsakts, der in Rechte eines Beteiligten eingreift). Out of scope and not modelled: Abs. 2 (Absehen von der Anhörung, Nr. 1 bis 5) and Abs. 3 (zwingendes öffentliches Interesse). The cluster takes the Abs. 1 conditions as Boolean inputs.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `verwaltungsakt_erlassen` | "Bevor ein Verwaltungsakt erlassen wird" | BOOL | `trigger` (norm engaged) |
| `in_rechte_eingreifend` | "der in Rechte … eingreift" | BOOL | `holds` |
| `beteiligter_betroffen` | "eines Beteiligten" | BOOL | `holds` |

The seats ask the same three conditions from two opposing positions: `seats/behoerde.json` (issuing authority) and `seats/betroffener.json` (affected person).

## Verdict rule

- **`Silent`:** `verwaltungsakt_erlassen` is false. No Verwaltungsakt is to be issued, so Abs. 1 is not engaged.
- **`Holds`:** `verwaltungsakt_erlassen`, `in_rechte_eingreifend` and `beteiligter_betroffen` all hold. The text then requires that the addressee be given the opportunity to comment ("Gelegenheit zu geben"). That consequence is what `Holds` means and is not an element.
- **`Negated`:** the trigger holds but at least one of the two further conditions fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: two inputs that differ only in `in_rechte_eingreifend`. Holds with the element set to true, Negated with it set to false.
- `holds_requires_all_elements`: a general lemma that `Holds` forces every element.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures. They include one isolated boundary case per element, flipped from the Holds vector.

## Scope and limits

- Abs. 2 and Abs. 3 are out of scope. The word "insbesondere" in Abs. 2 marks Nr. 1 to 5 as examples, so they are not modelled as a closed list here.
- The Beteiligten concept is taken from the words "eines Beteiligten" as Boolean input. The definition of who counts as a Beteiligter is not part of the pinned slice and is not modelled.
- Whether a measure "greift in Rechte ein" is a fact the seats answer. The cluster does not decide it.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
