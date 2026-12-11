# GVG § 17a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(gvg, § 17a, 7037, 9037, 6ed9ac0d8f2a9950ae97841504cb1f69a6cb503ff7118690a781d7a35f174e38) -->
```xml-slice
<Content><P>(1) Hat ein Gericht den zu ihm beschrittenen Rechtsweg rechtskräftig für zulässig erklärt, sind andere Gerichte an diese Entscheidung gebunden.</P><P>(2) Ist der beschrittene Rechtsweg unzulässig, spricht das Gericht dies nach Anhörung der Parteien von Amts wegen aus und verweist den Rechtsstreit zugleich an das zuständige Gericht des zulässigen Rechtsweges. Sind mehrere Gerichte zuständig, wird an das vom Kläger oder Antragsteller auszuwählende Gericht verwiesen oder, wenn die Wahl unterbleibt, an das vom Gericht bestimmte. Der Beschluß ist für das Gericht, an das der Rechtsstreit verwiesen worden ist, hinsichtlich des Rechtsweges bindend.</P><P>(3) Ist der beschrittene Rechtsweg zulässig, kann das Gericht dies vorab aussprechen. Es hat vorab zu entscheiden, wenn eine Partei die Zulässigkeit des Rechtsweges rügt.</P><P>(4) Der Beschluß nach den Absätzen 2 und 3 kann ohne mündliche Verhandlung ergehen. Er ist zu begründen. Gegen den Beschluß ist die sofortige Beschwerde nach den Vorschriften der jeweils anzuwendenden Verfahrensordnung gegeben. Den Beteiligten steht die Beschwerde gegen einen Beschluß des oberen Landesgerichts an den obersten Gerichtshof des Bundes nur zu, wenn sie in dem Beschluß zugelassen worden ist. Die Beschwerde ist zuzulassen, wenn die Rechtsfrage grundsätzliche Bedeutung hat oder wenn das Gericht von der Entscheidung eines obersten Gerichtshofes des Bundes oder des Gemeinsamen Senats der obersten Gerichtshöfe des Bundes abweicht. Der oberste Gerichtshof des Bundes ist an die Zulassung der Beschwerde gebunden.</P><P>(5) Das Gericht, das über ein Rechtsmittel gegen eine Entscheidung in der Hauptsache entscheidet, prüft nicht, ob der beschrittene Rechtsweg zulässig ist.</P><P>(6) Die Absätze 1 bis 5 gelten für die in bürgerlichen Rechtsstreitigkeiten, Familiensachen und Angelegenheiten der freiwilligen Gerichtsbarkeit zuständigen Spruchkörper in ihrem Verhältnis zueinander entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 17a Abs. 1** (binding effect of a final declaration that a court has admitted the path of law). The paragraphs 2 to 6 of § 17a are out of scope for this cluster and are not modelled here: Abs. 2 (Verweisung), Abs. 3 (vorab-Entscheidung), Abs. 4 (Beschluss und Beschwerde), Abs. 5 (Prüfung durch das Rechtsmittelgericht) and Abs. 6 (Geltung für Spruchkörper).

Each element is a condition taken from the sentence "Hat ein Gericht den zu ihm beschrittenen Rechtsweg rechtskräftig für zulässig erklärt, sind andere Gerichte an diese Entscheidung gebunden." The legal consequence ("sind ... gebunden") is not an input. `Holds` means that the consequence applies.

| Element id | Words of the slice | Kind | Lean argument |
|---|---|---|---|
| `zulaessig_erklaert` (trigger) | "Hat ein Gericht den zu ihm beschrittenen Rechtsweg" and "für zulässig erklärt" | BOOL | `zulaessig_erklaert` |
| `rechtskraeftig` | "rechtskräftig" | BOOL | `rechtskraeftig` |
| `anderes_gericht` | "andere Gerichte" | BOOL | `anderes_gericht` |

All three elements are Boolean. The slice of Abs. 1 states no number, period or amount, so no integer element is declared.

## Verdict rule

- **`Holds`:** `zulaessig_erklaert` and `rechtskraeftig` and `anderes_gericht` all hold.
- **`Negated`:** `zulaessig_erklaert` holds, but `rechtskraeftig` or `anderes_gericht` fails.
- **`Silent`:** `zulaessig_erklaert` fails. The trigger is not engaged, so Abs. 1 is not applied.

`manifest.json` declares `trigger` = `zulaessig_erklaert` and `holds` = `all` of the three elements. `export.lean` (`evalVerdict`) and `core.lean` (`gvgS17aVerdict`) implement the same rule.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`), decided by kernel evaluation:
- `silent_witness`: no declaration (all elements false) gives `Silent`.
- `negated_witness`: a declaration that is not yet final gives `Negated`.
- `holds_witness`: a final declaration relied on by a different court gives `Holds`.
- `boundary_witness`: the two inputs differ in the single element `rechtskraeftig` (`Holds` versus `Negated`).
- `holds_requires_all_elements` and `silent_requires_no_declaration` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six distinct input vectors: the Holds base vector, one isolated flip per element (the trigger flip gives `Silent`, the other two give `Negated`), and one Silent and one Negated vector with further elements false.

## Seats

Two opposing seats map the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Each seat question covers the single statutory wording of its element.

## Scope limits

- The cluster decides only the Boolean conditions of Abs. 1. It does not decide whether a given decision is a declaration under Abs. 1, whether it is final under the procedural code, or which court counts as a court other than the declaring court in a particular case. These are given as inputs.
- Abs. 2 to 6 are not modelled. The Verweisung, the Beschwerde and the scope of Spruchkörper (Abs. 6) are outside this cluster.
- No fact about the parties, the value in dispute, or the time limits is an input.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
