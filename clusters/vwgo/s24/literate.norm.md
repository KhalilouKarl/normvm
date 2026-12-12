# VwGO § 24 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 24, 28336, 29944, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Ein ehrenamtlicher Richter ist von seinem Amt zu entbinden, wenn er <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">nach §§ 20 bis 22 nicht berufen werden konnte oder nicht mehr berufen werden kann oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">seine Amtspflichten gröblich verletzt hat oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">einen Ablehnungsgrund nach § 23 Abs. 1 geltend macht oder</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die zur Ausübung seines Amtes erforderlichen geistigen oder körperlichen Fähigkeiten nicht mehr besitzt oder</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">seinen Wohnsitz im Gerichtsbezirk aufgibt.</LA></DD></DL></P><P>(2) In besonderen Härtefällen kann außerdem auf Antrag von der weiteren Ausübung des Amtes entbunden werden.</P><P>(3) Die Entscheidung trifft ein Senat des Oberverwaltungsgerichts in den Fällen des Absatzes 1 Nr. 1, 2 und 4 auf Antrag des Präsidenten des Verwaltungsgerichts, in den Fällen des Absatzes 1 Nr. 3 und 5 und des Absatzes 2 auf Antrag des ehrenamtlichen Richters. Die Entscheidung ergeht durch Beschluß nach Anhörung des ehrenamtlichen Richters. Sie ist unanfechtbar.</P><P>(4) Absatz 3 gilt entsprechend in den Fällen des § 23 Abs. 2.</P><P>(5) Auf Antrag des ehrenamtlichen Richters ist die Entscheidung nach Absatz 3 von dem Senat des Oberverwaltungsgerichts aufzuheben, wenn Anklage nach § 21 Nr. 2 erhoben war und der Angeschuldigte rechtskräftig außer Verfolgung gesetzt oder freigesprochen worden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 24 Abs. 5** (Aufhebung einer Entscheidung nach Abs. 3 auf Antrag des ehrenamtlichen Richters). The other subsections are out of scope: Abs. 1 (the five grounds for Amtsentbindung, which have no single engaging condition to serve as trigger), Abs. 2 (Härtefall, discretionary), Abs. 3 (competence and procedure for the decision), Abs. 4 (cross-reference to Abs. 3).

The Abs. 5 sentence is read as: trigger (`Auf Antrag des ehrenamtlichen Richters`), plus two conditions joined by `und` (`Anklage ... erhoben war` and `rechtskräftig außer Verfolgung gesetzt oder freigesprochen worden ist`). The consequence (`ist ... aufzuheben`) is not an element. The Entscheidung nach Abs. 3 is the object of the consequence and is not an input.

| Element id | Kind | Words of the slice | Lean parameter |
|---|---|---|---|
| `antrag_des_ehrenamtlichen_richters` (trigger) | BOOL | `Auf Antrag des ehrenamtlichen Richters` | `antragDesEhrenamtlichenRichters` |
| `anklage_nach_21_nr2_erhoben` | BOOL | `wenn Anklage nach § 21 Nr. 2 erhoben war` | `anklageNach21Nr2Erhoben` |
| `rechtskraeftig_ausser_verfolgung_oder_freigesprochen` | BOOL | `der Angeschuldigte rechtskräftig außer Verfolgung gesetzt oder freigesprochen worden ist` | `rechtskraeftigAusserVerfolgungOderFreigesprochen` |

The `oder` inside the third element joins two alternatives (außer Verfolgung gesetzt; freigesprochen) of one fact about the accused. They are kept in one element and both alternatives are asked in the seat questions. No element is an integer: the slice states no period, amount or count.

## Verdict rule

- **`Holds`:** the trigger holds, `anklage_nach_21_nr2_erhoben` holds and `rechtskraeftig_ausser_verfolgung_oder_freigesprochen` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two conditions fails.
- **`Silent`:** the trigger fails. Without a request of the honorary judge, Abs. 5 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS24`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with all three conditions present, `Holds`, versus the same facts with the indictment absent, `Negated`. Only `anklageNach21Nr2Erhoben` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions.
- `silent_requires_no_request`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/ehrenamtlicher_richter.json` (the honorary judge who makes the request) and `seats/senat_oberverwaltungsgericht.json` (the Senat of the Oberverwaltungsgericht that decides). `tests/mirror_cases.json` holds six distinct input vectors: `Holds` (TTT), `Negated` with two failures (TFF), `Silent` with all inputs false (FFF), and one isolated flip per element from the `Holds` vector (trigger flip FTT gives `Silent`; indictment flip TFT and final-discontinuation flip TTF give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 5 are met in the input facts. It does not model the Entscheidung nach Abs. 3, the Anhörung, the finality of a decision, the content of § 21 Nr. 2 or the Aufhebung itself. The verdict is not a statement on whether a decision is to be set aside in a concrete case.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
