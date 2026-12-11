# PStG § 13 — Prüfung der Ehevoraussetzungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(pstg, § 13, 34081, 36044, 747253b1b7c3774ad3ae5afd15859cdb3120efb50ca9b541e75ddf502b8a4c1e) -->
```xml-slice
<Content><P>(1) Das Standesamt, bei dem die Eheschließung angemeldet ist, hat zu prüfen, ob der Eheschließung ein Hindernis entgegensteht. Reichen die nach § 12 Abs. 2 vorgelegten Urkunden nicht aus, so haben die Eheschließenden weitere Urkunden oder sonstige Nachweise vorzulegen.</P><P>(2) Bestehen konkrete Anhaltspunkte dafür, dass die zu schließende Ehe nach § 1314 Abs. 2 des Bürgerlichen Gesetzbuchs aufhebbar wäre, so können die Eheschließenden in dem hierzu erforderlichen Umfang einzeln oder gemeinsam befragt werden; zum Beleg der Angaben kann ihnen die Beibringung geeigneter Nachweise aufgegeben werden. Wenn diese Mittel nicht zur Aufklärung des Sachverhalts führen, so kann auch eine Versicherung an Eides statt über Tatsachen verlangt werden, die für das Vorliegen oder Nichtvorliegen von Aufhebungsgründen von Bedeutung sind.</P><P>(3) Soll die Ehe wegen lebensgefährlicher Erkrankung eines Eheschließenden ohne abschließende Prüfung nach Absatz 1 geschlossen werden, so muss durch ärztliches Zeugnis oder auf andere Weise nachgewiesen werden, dass die Eheschließung nicht aufgeschoben werden kann. In diesem Fall muss glaubhaft gemacht werden, dass kein Ehehindernis besteht.</P><P>(4) Wird bei der Prüfung der Ehevoraussetzungen ein Ehehindernis nicht festgestellt, so teilt das Standesamt den Eheschließenden mit, dass die Eheschließung vorgenommen werden kann; die Mitteilung ist für das Standesamt, das die Eheschließung vornimmt, verbindlich. Die Eheschließenden sind verpflichtet, Änderungen in ihren die Ehevoraussetzungen betreffenden tatsächlichen Verhältnissen unverzüglich anzuzeigen; die Mitteilung nach Satz 1 wird entsprechend geändert oder aufgehoben. Sind seit der Mitteilung an die Eheschließenden mehr als sechs Monate vergangen, ohne dass die Ehe geschlossen wurde, so bedarf die Eheschließung erneut der Anmeldung und der Prüfung der Voraussetzungen für die Eheschließung.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 13 Abs. 3** (Eheschließung wegen lebensgefährlicher Erkrankung eines Eheschließenden ohne abschließende Prüfung nach Absatz 1). Out of scope: § 13 Abs. 1 (Prüfungspflicht des Standesamts), Abs. 2 (Befragung und Versicherung an Eides statt bei konkreten Anhaltspunkten für Aufhebbarkeit), and Abs. 4 (Mitteilung nach der Prüfung, Änderungsanzeige, Sechs-Monats-Frist). The slice of Abs. 3 states no number, so no integer element is used.

The legal consequence is not an element. `Holds` means that both proof requirements of Abs. 3 are met in a case where the trigger is present.

| Element id | Words of the slice (Abs. 3) | Kind | Role |
|---|---|---|---|
| `lebensgefaehrliche_erkrankung_ohne_pruefung` | „Soll die Ehe wegen lebensgefährlicher Erkrankung eines Eheschließenden ohne abschließende Prüfung nach Absatz 1 geschlossen werden“ | BOOL | `trigger` |
| `aufschub_nicht_moeglich_nachgewiesen` | „so muss durch ärztliches Zeugnis oder auf andere Weise nachgewiesen werden, dass die Eheschließung nicht aufgeschoben werden kann“ (Satz 1) | BOOL | condition in `holds` |
| `kein_ehehindernis_glaubhaft_gemacht` | „In diesem Fall muss glaubhaft gemacht werden, dass kein Ehehindernis besteht“ (Satz 2) | BOOL | condition in `holds` |

The two proof requirements are separate statutory facts: the first concerns the non-postponability of the marriage, the second the absence of an impediment, and each is stated with its own standard (nachgewiesen, glaubhaft gemacht). The first element covers both alternative means named in the text (ärztliches Zeugnis, auf andere Weise) without distinguishing them.

## Verdict rule

- **`Silent`:** `lebensgefaehrliche_erkrankung_ohne_pruefung` is false. Abs. 3 is not engaged.
- **`Holds`:** the trigger is true, and `aufschub_nicht_moeglich_nachgewiesen` and `kein_ehehindernis_glaubhaft_gemacht` are both true.
- **`Negated`:** the trigger is true, but at least one of the two proof requirements is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Silent (no trigger, with and without the proofs), two Negated (one per proof requirement), and one Negated with both proofs missing. The isolated flips of the Holds vector are: trigger flipped (Silent), postponability proof flipped (Negated), impediment proof flipped (Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `aufschub_nicht_moeglich_nachgewiesen` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/standesamt.json` (Standesamt, which checks the requirements) and `seats/eheschliessende.json` (Eheschließende, who must furnish the proofs) map the same three core fields. The postponability question names both alternatives, „ärztliches Zeugnis“ and „auf andere Weise“. The trigger question names the single trigger alternative (lebensgefährliche Erkrankung eines Eheschließenden).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
