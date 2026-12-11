# ZPO § 241 — Unterbrechung durch Prozessunfähigkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 241, 376128, 376893, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Verliert eine Partei die Prozessfähigkeit oder stirbt der gesetzliche Vertreter einer Partei oder hört seine Vertretungsbefugnis auf, ohne dass die Partei prozessfähig geworden ist, so wird das Verfahren unterbrochen, bis der gesetzliche Vertreter oder der neue gesetzliche Vertreter von seiner Bestellung dem Gericht Anzeige macht oder der Gegner seine Absicht, das Verfahren fortzusetzen, dem Gericht angezeigt und das Gericht diese Anzeige von Amts wegen zugestellt hat.</P><P>(2) Die Anzeige des gesetzlichen Vertreters ist dem Gegner der durch ihn vertretenen Partei, die Anzeige des Gegners ist dem Vertreter zuzustellen.</P><P>(3) Diese Vorschriften sind entsprechend anzuwenden, wenn eine Nachlassverwaltung angeordnet wird.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 241 Abs. 1 Satz 1** (Unterbrechung des Verfahrens). The rule is that the proceedings are interrupted when one of the listed events occurs and the party has not become prozessfähig. The consequence (`so wird das Verfahren unterbrochen`) is not an input element; `Holds` means that the consequence applies.

Out of scope: Abs. 1 Satz 1 end clause (`bis ... Anzeige macht ...`, the rule on when the interruption ends), Abs. 2 (service of notices between representative and opposing party), and Abs. 3 (the rules applied to a Nachlassverwaltung), which appears only as a cross-reference.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `party_loses_capacity` (trigger, alternative 1) | BOOL | `Verliert eine Partei die Prozessfähigkeit` | `partyLosesCapacity` |
| `representative_dies_or_authority_ends` (trigger, alternative 2) | BOOL | `stirbt der gesetzliche Vertreter einer Partei oder hört seine Vertretungsbefugnis auf` | `representativeDiesOrAuthorityEnds` |
| `party_regained_capacity` | BOOL | `ohne dass die Partei prozessfähig geworden ist` | `partyRegainedCapacity` |

The two trigger alternatives are kept as separate elements because they concern different persons (the party itself, or its statutory representative). The statute gives no integer quantity for this subsection, so no integer element is used.

## Verdict rule

- **`Holds`:** at least one trigger alternative holds and `party_regained_capacity` does not hold (`holds` = `all` of `any[party_loses_capacity, representative_dies_or_authority_ends]` and `not party_regained_capacity`).
- **`Negated`:** a trigger alternative holds but the party became prozessfähig (`party_regained_capacity` = true).
- **`Silent`:** no trigger alternative holds. Abs. 1 Satz 1 is not engaged, whatever the value of `party_regained_capacity`.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS241`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: a party loses capacity and does not regain it (`Holds`), versus the same facts with `party_regained_capacity` true (`Negated`). Only `party_regained_capacity` differs.
- `holds_requires_all_elements`: `Holds` forces a trigger alternative and the absence of `party_regained_capacity`.
- `silent_requires_no_trigger`: `Silent` is reached only when neither trigger alternative holds.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds the eight distinct input vectors of the three Boolean elements. Each isolated flip from a `Holds` vector is included: flipping the trigger gives `Silent`, flipping `party_regained_capacity` gives `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, when the interruption ends, or the procedural consequences of an interruption under Abs. 2 or Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
