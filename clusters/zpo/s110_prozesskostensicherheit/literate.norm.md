# ZPO § 110 — Prozesskostensicherheit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 110, 237022, 238124, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Kläger, die ihren gewöhnlichen Aufenthalt nicht in einem Mitgliedstaat der Europäischen Union oder einem Vertragsstaat des Abkommens über den Europäischen Wirtschaftsraum haben, leisten auf Verlangen des Beklagten wegen der Prozesskosten Sicherheit.</P><P>(2) Diese Verpflichtung tritt nicht ein: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn auf Grund völkerrechtlicher Verträge keine Sicherheit verlangt werden kann;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">wenn die Entscheidung über die Erstattung der Prozesskosten an den Beklagten auf Grund völkerrechtlicher Verträge vollstreckt würde;</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">wenn der Kläger im Inland ein zur Deckung der Prozesskosten hinreichendes Grundvermögen oder dinglich gesicherte Forderungen besitzt;</LA></DD> <DT>4.</DT><DD Font="normal"><LA Size="normal">bei Widerklagen;</LA></DD> <DT>5.</DT><DD Font="normal"><LA Size="normal">bei Klagen, die auf Grund einer öffentlichen Aufforderung erhoben werden.</LA></DD> </DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 110 Abs. 1** (Sicherheitsleistung der Kläger auf Verlangen des Beklagten), together with the exemption test of **Abs. 2** (`Diese Verpflichtung tritt nicht ein:`), since Abs. 2 defines when the obligation of Abs. 1 does not arise. The obligation itself (`leisten … Sicherheit`) is the consequence and is not an input. Abs. 2 Nr. 1 to 5 are combined into one Boolean exemption element. The statute states no amount, period or count, so no integer element is used.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `demand_by_defendant` (trigger) | BOOL | `auf Verlangen des Beklagten wegen der Prozesskosten` | `demandByDefendant` |
| `residence_outside_eu_ewr` | BOOL | `Kläger, die ihren gewöhnlichen Aufenthalt nicht in einem Mitgliedstaat der Europäischen Union oder einem Vertragsstaat des Abkommens über den Europäischen Wirtschaftsraum haben` | `residenceOutsideEuEwr` |
| `exemption_abs2_applies` | BOOL | `Diese Verpflichtung tritt nicht ein:` with Nr. 1 to 5 (völkerrechtliche Verträge, Vollstreckung, Grundvermögen im Inland, Widerklagen, öffentliche Aufforderung) | `exemptionAbs2Applies` |

Out of scope: the content of the exemptions beyond the Boolean test (for example, whether the domestic land is "hinreichend" is left to the fact input), and the procedural consequences of an order for security.

## Verdict rule

- **`Holds`:** `demand_by_defendant` and `residence_outside_eu_ewr` hold, and `exemption_abs2_applies` does not hold (`holds` = `all` of the two positive elements and `not` of the exemption).
- **`Negated`:** the trigger holds but the residence is inside the EU/EWR, or an Abs. 2 exemption applies (or both).
- **`Silent`:** the defendant does not demand security. § 110 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS110`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with all conditions met (`Holds`) versus the same case with an Abs. 2 exemption present (`Negated`). Only `exemption_abs2_applies` differs.
- `holds_requires_all_elements`: `Holds` forces the demand, the residence outside the EU/EWR, and the absence of any exemption.
- `silent_requires_no_demand`: `Silent` is reached only when the defendant does not demand security.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Each seat asks about every statutory alternative of the exemption element (Abs. 2 Nr. 1 to 5). `tests/mirror_cases.json` holds six cases: `Holds`, two `Negated` cases (residence inside the EU/EWR; exemption applies), one `Silent` case without demand, and isolated flips from the `Holds` vector (trigger flip gives `Silent`, the other two flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met and whether an Abs. 2 exemption is absent in the input facts. It does not decide whether a given treaty, domestic property or public call satisfies the exemption, and it does not model the amount of security, the procedure for ordering it, or the consequences of non-compliance.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
