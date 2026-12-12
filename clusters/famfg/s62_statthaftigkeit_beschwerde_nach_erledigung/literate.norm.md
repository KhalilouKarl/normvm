# FamFG § 62 — Statthaftigkeit der Beschwerde nach Erledigung der Hauptsache

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 62, 191674, 192636, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Hat sich die angefochtene Entscheidung in der Hauptsache erledigt, spricht das Beschwerdegericht auf Antrag aus, dass die Entscheidung des Gerichts des ersten Rechtszugs den Beschwerdeführer in seinen Rechten verletzt hat, wenn der Beschwerdeführer ein berechtigtes Interesse an der Feststellung hat.</P><P>(2) Ein berechtigtes Interesse liegt in der Regel vor, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">schwerwiegende Grundrechtseingriffe vorliegen oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">eine Wiederholung konkret zu erwarten ist.</LA></DD></DL></P><P>(3) In Verfahren der Abschiebungs-, Zurückschiebungs- und Zurückweisungshaft liegt ein berechtigtes Interesse auch bei Vorliegen der Voraussetzungen des § 70 Absatz 2 Satz 1 vor.</P><P>(4) Hat der Verfahrensbeistand oder der Verfahrenspfleger die Beschwerde eingelegt, gelten die Absätze 1 und 2 entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 62 Abs. 1** (Feststellung durch das Beschwerdegericht, wenn sich die angefochtene Entscheidung in der Hauptsache erledigt hat). Abs. 1 is the only operative rule modelled here. Abs. 2 (the presumption `in der Regel`), Abs. 3 (Haft-Verfahren) and Abs. 4 (Verfahrensbeistand or Verfahrenspfleger) are out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `erledigt_hauptsache` (trigger) | BOOL | `Hat sich die angefochtene Entscheidung in der Hauptsache erledigt` | `erledigtHauptsache` |
| `auf_antrag` | BOOL | `spricht das Beschwerdegericht auf Antrag aus` | `aufAntrag` |
| `berechtigtes_interesse` | BOOL | `wenn der Beschwerdeführer ein berechtigtes Interesse an der Feststellung hat` | `berechtigtesInteresse` |

No element is an integer: the slice states no period, amount or count for this subsection. The consequence (`spricht ... aus`, the finding that the decision infringed the appellant's rights) is not an input element. `Holds` means that the consequence of Abs. 1 applies.

## Verdict rule

- **`Holds`:** the trigger holds, the finding is sought on application, and the appellant has a legitimate interest in the finding (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two further conditions fails. Example: `Negated` with no application and no legitimate interest (`factsMultiFail`).
- **`Silent`:** the trigger fails. The main matter is not settled, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS62`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same settled appeal with application and legitimate interest, `Holds`, versus the same appeal without a legitimate interest, `Negated`. Only `berechtigtes_interesse` differs.
- `holds_requires_all_elements`: `Holds` forces every element to be true.
- `silent_requires_no_settlement`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/beschwerdefuehrer.json` (Beschwerdeführer) and `seats/beschwerdegegner.json` (Beschwerdegegner). `tests/mirror_cases.json` holds seven cases: `Holds`, `Silent` (main matter not settled, all false), `Negated` (no application and no interest), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`), plus one further `Silent` vector with the trigger absent.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, the content of the finding, or the procedural consequences of a decision under Abs. 1.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
