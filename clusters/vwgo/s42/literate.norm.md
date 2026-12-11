# VwGO § 42 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 42, 41697, 42141, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Durch Klage kann die Aufhebung eines Verwaltungsakts (Anfechtungsklage) sowie die Verurteilung zum Erlaß eines abgelehnten oder unterlassenen Verwaltungsakts (Verpflichtungsklage) begehrt werden.</P><P>(2) Soweit gesetzlich nichts anderes bestimmt ist, ist die Klage nur zulässig, wenn der Kläger geltend macht, durch den Verwaltungsakt oder seine Ablehnung oder Unterlassung in seinen Rechten verletzt zu sein.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **Abs. 2** only. Abs. 1 is used only to describe the kind of action (the Anfechtungs- and Verpflichtungsklage named in its first clause) for the trigger. All other Zulässigkeitsvoraussetzungen, Klagearten and Fristen are out of scope.

| Element id | Kind | Statutory words in the slice | Role |
|---|---|---|---|
| `concerns_administrative_act` | BOOL | "Klage", "Verwaltungsakts", "Ablehnung oder Unterlassung" (Abs. 1 and Abs. 2) | trigger |
| `other_statutory_rule_applies` | BOOL | "Soweit gesetzlich nichts anderes bestimmt ist" | gate (alternative 1) |
| `asserts_rights_violation` | BOOL | "der Kläger geltend macht", "in seinen Rechten verletzt zu sein" | gate (alternative 2) |

No integer elements: the slice states no numeric threshold.

## Verdict rule

- **Silent:** `concerns_administrative_act` is false. The action is not a Klage against a Verwaltungsakt or its Ablehnung or Unterlassung, so Abs. 2 is not engaged.
- **Holds:** `concerns_administrative_act` is true and at least one of `other_statutory_rule_applies` or `asserts_rights_violation` is true. The gate of Abs. 2 is passed.
- **Negated:** `concerns_administrative_act` is true, and neither `other_statutory_rule_applies` nor `asserts_rights_violation` is true. The Abs. 2 gate is not passed.

Manifest: `trigger = concerns_administrative_act`; `holds = all[concerns_administrative_act, any[other_statutory_rule_applies, asserts_rights_violation]]`.

## Witnesses

`core.lean` proves non-empty `silent_witness`, `negated_witness` and `holds_witness`, plus `boundary_witness` (flipping `asserts_rights_violation` from false to true, and separately flipping `other_statutory_rule_applies`, turns Negated into Holds). The structural theorem `holds_requires_engagement_and_gate` states that Holds forces the trigger and the gate; `silent_requires_no_act` states that Silent forces the trigger to be false.

`export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope limits

- Only Abs. 2 is formalized. The reading of "Verwaltungsakt" itself is taken from the statute cross-reference in § 35 VwVfG and is not modelled here.
- The model takes the three inputs as given. It does not decide whether a plaintiff's asserted violation is in fact true, nor whether a statutory exception exists in the broader legal order; it records only the inputs supplied.
- The `Holds` verdict means the Abs. 2 gate is passed. It does not state that the action is admissible overall.

## Opposing seats

`seats/party_a.json` (Kläger) and `seats/party_b.json` (beklagte Behörde) map the same three element ids under distinct wording.

## Contested doctrine (Streitstand)

No recognized split is recorded here. The reading of "Rechte" in Abs. 2 (subjective public rights versus the Schutznormtheorie) is a doctrinal discussion that this cluster does not decide; the element takes the plaintiff's assertion as its input.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
