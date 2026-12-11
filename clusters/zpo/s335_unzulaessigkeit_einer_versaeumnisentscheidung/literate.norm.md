# ZPO § 335 — Unzulässigkeit einer Versäumnisentscheidung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 335, 484584, 485934, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Der Antrag auf Erlass eines Versäumnisurteils oder einer Entscheidung nach Lage der Akten ist zurückzuweisen: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn die erschienene Partei die vom Gericht wegen eines von Amts wegen zu berücksichtigenden Umstandes erforderte Nachweisung nicht zu beschaffen vermag;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wenn die nicht erschienene Partei nicht ordnungsmäßig, insbesondere nicht rechtzeitig geladen war;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">wenn der nicht erschienenen Partei ein tatsächliches mündliches Vorbringen oder ein Antrag nicht rechtzeitig mittels Schriftsatzes mitgeteilt war;</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">wenn im Falle des § 331 Abs. 3 dem Beklagten die Frist des § 276 Abs. 1 Satz 1 nicht mitgeteilt oder er nicht gemäß § 276 Abs. 2 belehrt worden ist;</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">wenn in den Fällen des § 79 Abs. 3 die Zurückweisung des Bevollmächtigten oder die Untersagung der weiteren Vertretung erst in dem Termin erfolgt oder der nicht erschienenen Partei nicht rechtzeitig mitgeteilt worden ist.</LA></DD></DL></P><P>(2) Wird die Verhandlung vertagt, so ist die nicht erschienene Partei zu dem neuen Termin zu laden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 335 Abs. 1** (Zurückweisung des Antrags auf Erlass eines Versäumnisurteils oder einer Entscheidung nach Lage der Akten). The sentence `ist zurückzuweisen:` followed by the five numbered grounds Nr. 1 to 5 carries the conditions. Abs. 2 (new hearing date after an adjournment, `Wird die Verhandlung vertagt, so ist die nicht erschienene Partei zu dem neuen Termin zu laden.`) is out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `antrag_gestellt` (trigger) | BOOL | `Der Antrag auf Erlass eines Versäumnisurteils oder einer Entscheidung nach Lage der Akten` | `antragGestellt` |
| `nachweis_nicht_beschaffbar` | BOOL | Nr. 1: `wenn die erschienene Partei die vom Gericht wegen eines von Amts wegen zu berücksichtigenden Umstandes erforderte Nachweisung nicht zu beschaffen vermag` | `nachweisNichtBeschaffbar` |
| `nicht_ordnungsgemaess_geladen` | BOOL | Nr. 2: `wenn die nicht erschienene Partei nicht ordnungsmäßig, insbesondere nicht rechtzeitig geladen war` | `nichtOrdnungsgemaessGeladen` |
| `vorbringen_oder_antrag_verspaetet` | BOOL | Nr. 3: `wenn der nicht erschienenen Partei ein tatsächliches mündliches Vorbringen oder ein Antrag nicht rechtzeitig mittels Schriftsatzes mitgeteilt war` | `vorbringenOderAntragVerspaetet` |
| `frist_oder_belehrung_331_3_fehlt` | BOOL | Nr. 4: `wenn im Falle des § 331 Abs. 3 dem Beklagten die Frist des § 276 Abs. 1 Satz 1 nicht mitgeteilt oder er nicht gemäß § 276 Abs. 2 belehrt worden ist` | `fristOderBelehrung331_3Fehlt` |
| `zurueckweisung_79_3_verspaetet` | BOOL | Nr. 5: `wenn in den Fällen des § 79 Abs. 3 die Zurückweisung des Bevollmächtigten oder die Untersagung der weiteren Vertretung erst in dem Termin erfolgt oder der nicht erschienenen Partei nicht rechtzeitig mitgeteilt worden ist` | `zurueckweisung79_3Verspaetet` |

Modelling choices:
- The scope phrases `im Falle des § 331 Abs. 3` (Nr. 4) and `in den Fällen des § 79 Abs. 3` (Nr. 5) are not separate elements. They are part of the element they qualify, and the element is read as true only when the scope applies and the stated failure occurred. The seat questions repeat the scope.
- Nr. 4 covers the alternatives `nicht mitgeteilt` and `nicht belehrt` in one element. Nr. 5 covers `erst in dem Termin erfolgt` and `nicht rechtzeitig mitgeteilt` in one element. Both alternatives are covered by the seat questions.
- The consequence `ist zurückzuweisen` is not an input element. `Holds` means that the rejection applies.
- No element is an integer. The slice states no amount, period or count.

## Verdict rule

- **`Holds`:** `antrag_gestellt` holds and at least one of the five grounds holds (`holds` = `all` of the trigger and `any` of Nr. 1 to 5).
- **`Negated`:** `antrag_gestellt` holds and none of the five grounds holds.
- **`Silent`:** `antrag_gestellt` does not hold. No application is made, so § 335 Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS335`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application with no ground (`Negated`) versus the same application with only Nr. 1 present (`Holds`). Only `nachweis_nicht_beschaffbar` differs.
- `silent_with_ground_witness`: a ground present without an application gives `Silent`.
- `holds_requires_application_and_ground`: `Holds` forces the trigger and at least one ground.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same six core fields: `seats/klaeger.json` (Antragsteller, the party seeking the default judgment) and `seats/beklagter.json` (Gegenpartei, the party against whom it is sought). `tests/mirror_cases.json` holds nine cases: `Holds` with two grounds, `Negated` (no ground), `Silent` (no application, all false), `Silent` with a ground (the trigger flip of the Nr. 1 vector), and one isolated `Holds` case per ground Nr. 1 to 5. Flipping any one of these isolated `Holds` cases gives the same input as the `Negated` case, so it is listed once.

## Scope and limits

The verdict only states whether the conditions of § 335 Abs. 1 are met in the input facts. It does not model how the facts are established, whether a court decides on the application, the remedies available, or Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
