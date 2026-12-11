# ArbGG § 8 — Gang des Verfahrens

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(arbgg, § 8, 19360, 20115, 50e6cb2e74891b81469a2c2cb370d1ac5eda662313436f10939fba74425c21a8) -->
```xml-slice
<Content><P>(1) Im ersten Rechtszug sind die Arbeitsgerichte zuständig, soweit durch Gesetz nichts anderes bestimmt ist.</P><P>(2) Gegen die Urteile der Arbeitsgerichte findet die Berufung an die Landesarbeitsgerichte nach Maßgabe des § 64 Abs. 1 statt.</P><P>(3) Gegen die Urteile der Landesarbeitsgerichte findet die Revision an das Bundesarbeitsgericht nach Maßgabe des § 72 Abs. 1 statt.</P><P>(4) Gegen die Beschlüsse der Arbeitsgerichte und ihrer Vorsitzenden im Beschlußverfahren findet die Beschwerde an das Landesarbeitsgericht nach Maßgabe des § 87 statt.</P><P>(5) Gegen die Beschlüsse der Landesarbeitsgerichte im Beschlußverfahren findet die Rechtsbeschwerde an das Bundesarbeitsgericht nach Maßgabe des § 92 statt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 8 Abs. 4** (Beschwerde gegen Beschlüsse im Beschlußverfahren). Abs. 1, 2, 3 and 5 are out of scope of this cluster. Abs. 1 is a competence rule, Abs. 2 and 3 concern Urteile and Abs. 5 concerns Rechtsbeschwerde against Landesarbeitsgerichte.

| Element id | Statutory words (Abs. 4) | Kind |
|---|---|---|
| `decision_is_beschluss` (E1, trigger) | „Gegen die Beschlüsse" | BOOL |
| `issued_by_arbeitsgericht_or_chair` (E2) | „der Arbeitsgerichte und ihrer Vorsitzenden" | BOOL |
| `in_beschlussverfahren` (E3) | „im Beschlußverfahren" | BOOL |

The consequence words „findet die Beschwerde an das Landesarbeitsgericht nach Maßgabe des § 87 statt" are not an element. `holds` already encodes that the consequence applies.

Verdict rule: `trigger` (E1) false gives **Silent** (the ruling is not a Beschluss, so Abs. 4 is not engaged). `holds` (E1 and E2 and E3) gives **Holds**. Otherwise **Negated**.

Witnesses in `core.lean`: `silent_witness` (Urteil-type ruling), `negated_witness` (wrong issuer), `holds_witness`, `boundary_witness` (E3 flipped from Holds to Negated), `holds_requires_all_elements`, `silent_requires_no_beschluss`.

Scope limits: the cluster takes the three Boolean conditions as given. It does not decide whether a particular decision is a Beschluss or in which proceeding type it was issued. The Landesarbeitsgericht and § 87 are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
