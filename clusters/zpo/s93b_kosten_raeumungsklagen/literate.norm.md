# ZPO § 93b — Kosten bei Räumungsklagen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 93b, 219476, 221156, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Wird einer Klage auf Räumung von Wohnraum mit Rücksicht darauf stattgegeben, dass ein Verlangen des Beklagten auf Fortsetzung des Mietverhältnisses auf Grund der §§ 574 bis 574b des Bürgerlichen Gesetzbuchs wegen der berechtigten Interessen des Klägers nicht gerechtfertigt ist, so kann das Gericht die Kosten ganz oder teilweise dem Kläger auferlegen, wenn der Beklagte die Fortsetzung des Mietverhältnisses unter Angabe von Gründen verlangt hatte und der Kläger aus Gründen obsiegt, die erst nachträglich entstanden sind (§ 574 Abs. 3 des Bürgerlichen Gesetzbuchs). Dies gilt in einem Rechtsstreit wegen Fortsetzung des Mietverhältnisses bei Abweisung der Klage entsprechend.</P><P>(2) Wird eine Klage auf Räumung von Wohnraum mit Rücksicht darauf abgewiesen, dass auf Verlangen des Beklagten die Fortsetzung des Mietverhältnisses auf Grund der §§ 574 bis 574b des Bürgerlichen Gesetzbuchs bestimmt wird, so kann das Gericht die Kosten ganz oder teilweise dem Beklagten auferlegen, wenn er auf Verlangen des Klägers nicht unverzüglich über die Gründe des Widerspruchs Auskunft erteilt hat. Dies gilt in einem Rechtsstreit wegen Fortsetzung des Mietverhältnisses entsprechend, wenn der Klage stattgegeben wird.</P><P>(3) Erkennt der Beklagte den Anspruch auf Räumung von Wohnraum sofort an, wird ihm jedoch eine Räumungsfrist bewilligt, so kann das Gericht die Kosten ganz oder teilweise dem Kläger auferlegen, wenn der Beklagte bereits vor Erhebung der Klage unter Angabe von Gründen die Fortsetzung des Mietverhältnisses oder eine den Umständen nach angemessene Räumungsfrist vom Kläger vergeblich begehrt hatte.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 93b Abs. 1 Satz 1** (Kostenauferlegung auf den Kläger bei stattgegebener Räumungsklage über Wohnraum, wenn die Fortsetzung des Mietverhältnisses nach § 574 BGB verlangt und der Kläger aus nachträglich entstandenen Gründen obsiegt). The words `Dies gilt in einem Rechtsstreit wegen Fortsetzung des Mietverhältnisses bei Abweisung der Klage entsprechend.` (Satz 2) are a rule-extension sentence and are not modelled.

Out of scope: Abs. 2 (Kostenauferlegung auf den Beklagten bei unterlassener Auskunft), Abs. 3 (sofortiges Anerkenntnis mit Räumungsfrist), the content of §§ 574 bis 574b BGB and § 574 Abs. 3 BGB, which appear only as cross-references, and the Satz 2 extension to Fortsetzungsstreitigkeiten.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `eviction_claim_granted` (trigger) | BOOL | `Wird einer Klage auf Räumung von Wohnraum ... stattgegeben` | `evictionClaimGranted` |
| `continuation_unjustified` | BOOL | `mit Rücksicht darauf stattgegeben, dass ein Verlangen des Beklagten auf Fortsetzung des Mietverhältnisses ... wegen der berechtigten Interessen des Klägers nicht gerechtfertigt ist` | `continuationUnjustified` |
| `tenant_demanded_with_reasons` | BOOL | `wenn der Beklagte die Fortsetzung des Mietverhältnisses unter Angabe von Gründen verlangt hatte` | `tenantDemandedWithReasons` |
| `grounds_arisen_only_later` | BOOL | `der Kläger aus Gründen obsiegt, die erst nachträglich entstanden sind` | `groundsArisenOnlyLater` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`kann das Gericht die Kosten ganz oder teilweise dem Kläger auferlegen`) is not an input element. `Holds` means that the conditions of Satz 1 are met and the consequence applies.

## Verdict rule

- **`Holds`:** `eviction_claim_granted`, `continuation_unjustified`, `tenant_demanded_with_reasons` and `grounds_arisen_only_later` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the eviction claim is granted but at least one of the three further conditions fails. Example: `Negated` with `tenant_demanded_with_reasons` absent (`factsNoReasons`).
- **`Silent`:** the eviction claim is not granted. Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS93b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same granted claim with all conditions met, `Holds`, versus the same claim without a reasoned demand by the tenant, `Negated`. Only `tenant_demanded_with_reasons` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_no_grant`: `Silent` is reached only when the eviction claim is not granted.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/klaeger.json` (Kläger, Vermieter) and `seats/beklagter.json` (Beklagter, Mieter). Each element has a single statutory alternative, so each seat question maps one-to-one. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no grant, all false), the trigger flip from the `Holds` vector (`Silent`), and one isolated flip for each of the three further elements (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, whether the court exercises its discretion to impose costs (`kann`), the apportionment ganz oder teilweise, or the procedural consequences of a costs decision.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
