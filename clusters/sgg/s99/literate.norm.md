# SGG § 99 — Änderung der Klage

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 99, 136756, 137904, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Eine Änderung der Klage ist nur zulässig, wenn die übrigen Beteiligten einwilligen oder das Gericht die Änderung für sachdienlich hält.</P><P>(2) Die Einwilligung der Beteiligten in die Änderung der Klage ist anzunehmen, wenn sie sich, ohne der Änderung zu widersprechen, in einem Schriftsatz oder in einer mündlichen Verhandlung auf die abgeänderte Klage eingelassen haben.</P><P>(3) Als eine Änderung der Klage ist es nicht anzusehen, wenn ohne Änderung des Klagegrunds <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die tatsächlichen oder rechtlichen Ausführungen ergänzt oder berichtigt werden,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">der Klageantrag in der Hauptsache oder in bezug auf Nebenforderungen erweitert oder beschränkt wird,</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">statt der ursprünglich geforderten Leistung wegen einer später eingetretenen Veränderung eine andere Leistung verlangt wird.</LA></DD> </DL> </P><P>(4) Die Entscheidung, daß eine Änderung der Klage nicht vorliege oder zuzulassen sei, ist unanfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 99 Abs. 1** (Zulässigkeit einer Änderung der Klage, wenn die übrigen Beteiligten einwilligen oder das Gericht die Änderung für sachdienlich hält). Out of scope: Abs. 2 (Fiktion der Einwilligung durch Einlassung auf die abgeänderte Klage), Abs. 3 (Ausnahmen, die keine Änderung der Klage darstellen; used here only as the exclusion named in the trigger question) and Abs. 4 (Unanfechtbarkeit der Entscheidung über das Vorliegen einer Änderung).

The legal consequence (die Änderung ist zulässig) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `klageaenderung_vorliegt` | „Eine Änderung der Klage“ | BOOL | `trigger` |
| `einwilligung_der_beteiligten` | „wenn die übrigen Beteiligten einwilligen“ | BOOL | alternative in `holds` |
| `sachdienlichkeit_bejaht` | „oder das Gericht die Änderung für sachdienlich hält“ | BOOL | alternative in `holds` |

The slice states no number in Abs. 1, so no integer element is used.

The consent element models only the explicit Einwilligung named in Abs. 1. The presumption of Abs. 2 is not modelled, so a case in which consent is deemed under Abs. 2 has to be mapped to `einwilligung_der_beteiligten = true` outside this cluster.

## Verdict rule

- **`Silent`:** `klageaenderung_vorliegt` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and at least one of `einwilligung_der_beteiligten` or `sachdienlichkeit_bejaht` is true.
- **`Negated`:** the trigger is true, and both alternatives are false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six distinct vectors: three Holds (both alternatives, consent only, expedience only), one Silent without a change, one Silent from a Holds vector by flipping only the trigger, and one Negated vector.

Note on the isolated flips: the two alternatives are disjunctive, so flipping one alternative alone from a Holds vector gives Negated only when that alternative is the sole true one. The consent flip is taken from `SGG99-C2` and the expedience flip from `SGG99-C3`. Both give the same Negated vector, `SGG99-C6`, which is therefore not duplicated under a second id.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.SggS99`, imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: consent given and the court does not hold the change expedient gives Holds; with only the consent element set to false the verdict is Negated.
- `holds_requires_trigger_and_alternative` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (Kläger, the party changing the action) and `seats/beklagter.json` (Beklagter, as one of the übrigen Beteiligten) map the same three core fields. The trigger question on each seat names the exclusions of Abs. 3. The consent question covers the explicit Einwilligung alternative. The expedience question covers the Gericht's assessment alternative.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
