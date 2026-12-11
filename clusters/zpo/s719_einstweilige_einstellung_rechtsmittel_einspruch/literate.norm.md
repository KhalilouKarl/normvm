# ZPO § 719 — Einstweilige Einstellung bei Rechtsmittel und Einspruch

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 719, 768157, 769094, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Wird gegen ein für vorläufig vollstreckbar erklärtes Urteil der Einspruch oder die Berufung eingelegt, so gelten die Vorschriften des § 707 entsprechend. Die Zwangsvollstreckung aus einem Versäumnisurteil darf nur gegen Sicherheitsleistung eingestellt werden, es sei denn, dass das Versäumnisurteil nicht in gesetzlicher Weise ergangen ist oder die säumige Partei glaubhaft macht, dass ihre Säumnis unverschuldet war.</P><P>(2) Wird Revision gegen ein für vorläufig vollstreckbar erklärtes Urteil eingelegt, so ordnet das Revisionsgericht auf Antrag an, dass die Zwangsvollstreckung einstweilen eingestellt wird, wenn die Vollstreckung dem Schuldner einen nicht zu ersetzenden Nachteil bringen würde und nicht ein überwiegendes Interesse des Gläubigers entgegensteht. Die Parteien haben die tatsächlichen Voraussetzungen glaubhaft zu machen.</P><P>(3) Die Entscheidung ergeht durch Beschluss.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 719 Abs. 2** (Revision; Einstellung der Zwangsvollstreckung durch das Revisionsgericht auf Antrag). The sentence `Wird Revision gegen ein für vorläufig vollstreckbar erklärtes Urteil eingelegt, so ordnet das Revisionsgericht auf Antrag an, dass die Zwangsvollstreckung einstweilen eingestellt wird, wenn die Vollstreckung dem Schuldner einen nicht zu ersetzenden Nachteil bringen würde und nicht ein überwiegendes Interesse des Gläubigers entgegensteht.` carries the conditions of the rule.

Out of scope: Abs. 1 (Einspruch and Berufung against a provisionally enforceable judgment, reference to § 707, and the stay against a Versäumnisurteil), Abs. 3 (form of the decision as Beschluss). The second sentence of Abs. 2 (`Die Parteien haben die tatsächlichen Voraussetzungen glaubhaft zu machen.`) is a burden of proof and is not modelled as an input element. The consequence (`einstweilen eingestellt`) is not an input element; `Holds` means that the conditions of Abs. 2 are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `revision_filed` (trigger) | BOOL | `Wird Revision gegen ein für vorläufig vollstreckbar erklärtes Urteil eingelegt` | `revisionFiled` |
| `application_made` | BOOL | `auf Antrag` | `applicationMade` |
| `irreparable_disadvantage` | BOOL | `wenn die Vollstreckung dem Schuldner einen nicht zu ersetzenden Nachteil bringen würde` | `irreparableDisadvantage` |
| `overriding_creditor_interest` | BOOL | `und nicht ein überwiegendes Interesse des Gläubigers entgegensteht` (negative condition, enters as the element `overriding_creditor_interest` and the holds-rule uses `not`) | `overridingCreditorInterest` |

No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** `revision_filed`, `application_made` and `irreparable_disadvantage` hold, and `overriding_creditor_interest` does not hold (`holds` = `all` of the three positive elements and `not` of the overriding interest).
- **`Negated`:** the trigger holds but at least one of the conditions fails, or an overriding creditor interest opposes the stay.
- **`Silent`:** the trigger fails. No revision was filed against a provisionally enforceable judgment, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS719`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same revision with all conditions met, `Holds`, versus the same revision with an overriding creditor interest present, `Negated`. Only `overriding_creditor_interest` differs.
- `holds_requires_all_elements`: `Holds` forces the three positive conditions and the absence of an overriding creditor interest.
- `silent_requires_no_revision`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/glaeubiger.json` (Gläubiger) and `seats/schuldner.json` (Schuldner). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no revision, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; the application, irreparable-disadvantage and overriding-interest flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, the burden of proof under the second sentence of Abs. 2, the scope of the stay, or any security or other conditions attached to a decision under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
