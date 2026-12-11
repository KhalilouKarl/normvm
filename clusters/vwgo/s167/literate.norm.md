# VwGO § 167 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 167, 220050, 220725, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Soweit sich aus diesem Gesetz nichts anderes ergibt, gilt für die Vollstreckung das Achte Buch der Zivilprozeßordnung entsprechend. Vollstreckungsgericht ist das Gericht des ersten Rechtszugs.</P><P>(2) Urteile auf Anfechtungs- und Verpflichtungsklagen können nur wegen der Kosten für vorläufig vollstreckbar erklärt werden.</P><P>(3) Die §§ 752a und 753a der Zivilprozessordnung sind mit der Maßgabe anzuwenden, dass an die Stelle der in § 79 Absatz 2 Satz 1 und 2 Nummer 3 und 4 der Zivilprozessordnung Genannten die in § 67 Absatz 2 Satz 1 genannten Rechtsanwälte und die in § 67 Absatz 2 Satz 2 Nummer 3 und 3a Genannten treten.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 167 Abs. 2**, verbatim: „Urteile auf Anfechtungs- und Verpflichtungsklagen können nur wegen der Kosten für vorläufig vollstreckbar erklärt werden.“

Out of scope: § 167 Abs. 1 (Vollstreckung nach dem Achten Buch der Zivilprozeßordnung und Vollstreckungsgericht) and § 167 Abs. 3 (Anwendung der §§ 752a und 753a ZPO mit Maßgabe).

| Element id | Kind | Statutory words (Abs. 2) |
|---|---|---|
| `judgment_on_anfechtungs_or_verpflichtungsklage` | BOOL | „Urteile auf Anfechtungs- und Verpflichtungsklagen“ |
| `merits_enforceability_declared` | BOOL | „nur wegen der Kosten für vorläufig vollstreckbar erklärt“ (true when the declaration of provisional enforceability reaches more than the costs) |

Only BOOL elements are used. The slice states no numeric threshold for Abs. 2, so no integer element is declared.

## Verdict rule

- `trigger`: `judgment_on_anfechtungs_or_verpflichtungsklage`. False gives **Silent** (Abs. 2 not engaged).
- `holds`: `all[ judgment_on_anfechtungs_or_verpflichtungsklage, not merits_enforceability_declared ]`. True gives **Holds**: the judgment is on an Anfechtungs- or Verpflichtungsklage and the declaration is limited to costs.
- Otherwise **Negated**: the judgment is on an Anfechtungs- or Verpflichtungsklage and the declaration reaches the merits.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no Anfechtungs- or Verpflichtungsklage judgment.
- `holds_witness`: costs-only declaration on such a judgment.
- `negated_witness`: merits declaration on such a judgment.
- `boundary_witness`: the two inputs differ only in `merits_enforceability_declared` and yield Holds and Negated.
- `holds_requires_elements` and `silent_requires_no_judgment` as structural lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter) map the same two core fields. `tests/mirror_cases.json` holds six fixtures covering Holds, Negated and Silent, including the merits boundary and the trigger boundary.

## Scope and open points

- The modelled element `merits_enforceability_declared` is a reading of „nur wegen der Kosten“ as a boolean for a declaration reaching the merits. Whether a declaration can cover anything beyond costs is a matter the model takes as an input and does not decide.
- The phrase „Anfechtungs- und Verpflichtungsklagen“ is modelled as one boolean (the judgment is on such a claim), not as two separate elements.
- The consequence of the rule is not an input element. Holds already means the costs-only restriction is met.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
