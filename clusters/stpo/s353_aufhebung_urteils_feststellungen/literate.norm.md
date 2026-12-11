# StPO § 353 — Aufhebung des Urteils und der Feststellungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stpo, § 353, 754361, 754668, c2ee21be59fb0cabc9570e8f5577fa1a105acce6b59e7689a4bb5e324ea393f9) -->
```xml-slice
<Content><P>(1) Soweit die Revision für begründet erachtet wird, ist das angefochtene Urteil aufzuheben.</P><P>(2) Gleichzeitig sind die dem Urteil zugrunde liegenden Feststellungen aufzuheben, sofern sie durch die Gesetzesverletzung betroffen werden, wegen deren das Urteil aufgehoben wird.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **Abs. 2** (Aufhebung der dem Urteil zugrunde liegenden Feststellungen). Abs. 1 (Aufhebung des angefochtenen Urteils bei begründeter Revision) is out of scope for this cluster. Its only condition is the Revision being considered well-founded, which yields too few distinct conditions to model here. The consequence words in Abs. 2 (`sind ... aufzuheben`) are not elements; `Holds` means that the consequence applies.

| Element id | Statutory words (Abs. 2 slice) | Kind | Role |
|---|---|---|---|
| `underlying_findings` | "die dem Urteil zugrunde liegenden Feststellungen" | BOOL | trigger |
| `findings_affected_by_violation` | "sofern sie durch die Gesetzesverletzung betroffen werden" | BOOL | condition |
| `violation_grounds_reversal` | "Gesetzesverletzung, wegen deren das Urteil aufgehoben wird" | BOOL | condition |

Abs. 2 contains no numeric thresholds, so all elements are BOOL.

## Verdict rule

- **`Holds`:** `underlying_findings` and `findings_affected_by_violation` and `violation_grounds_reversal` all hold.
- **`Negated`:** `underlying_findings` holds, but `findings_affected_by_violation` or `violation_grounds_reversal` fails.
- **`Silent`:** `underlying_findings` fails. No underlying findings exist, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the two inputs differ only in `findings_affected_by_violation` (true gives `Holds`, false gives `Negated`).
- `holds_requires_all_elements` (structural) and `silent_requires_no_findings`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds six cases: the base Holds vector, one isolated flip per element (Negated for the two conditions, Silent for the trigger), and two further distinct vectors for Silent and Negated.

## Seats

`seats/angeklagter.json` (Revisionsführer) and `seats/staatsanwaltschaft.json` (Revisionsgegnerin) both map the three core fields. Each statutory alternative in the slice is covered by one question; the slice has no "oder" alternatives within these elements.

## Scope limits

- Only Abs. 2 is modelled. Abs. 1 is not modelled.
- The Abs. 2 consequence (the findings are set aside) is not an input and is not computed.
- Whether a violation is "wegen deren" the judgment is set aside is taken as a Boolean input and is not decided here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
