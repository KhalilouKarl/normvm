# ZPO § 331 — Versäumnisurteil gegen den Beklagten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 331, 481034, 482302, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Beantragt der Kläger gegen den im Termin zur mündlichen Verhandlung nicht erschienenen Beklagten das Versäumnisurteil, so ist das tatsächliche mündliche Vorbringen des Klägers als zugestanden anzunehmen. Dies gilt nicht für Vorbringen zur Zuständigkeit des Gerichts nach § 29 Abs. 2, § 38 sowie für Vorbringen zur Sprache des Gerichts nach § 184a Absatz 3 des Gerichtsverfassungsgesetzes.</P><P>(2) Soweit es den Klageantrag rechtfertigt, ist nach dem Antrag zu erkennen; soweit dies nicht der Fall, ist die Klage abzuweisen.</P><P>(3) Hat der Beklagte entgegen § 276 Abs. 1 Satz 1, Abs. 2 nicht rechtzeitig angezeigt, dass er sich gegen die Klage verteidigen wolle, so trifft auf Antrag des Klägers das Gericht die Entscheidung ohne mündliche Verhandlung; dies gilt nicht, wenn die Erklärung des Beklagten noch eingeht, bevor das von den Richtern unterschriebene Urteil der Geschäftsstelle übermittelt ist. Der Antrag kann schon in der Klageschrift gestellt werden. Eine Entscheidung ohne mündliche Verhandlung ist auch insoweit zulässig, als das Vorbringen des Klägers den Klageantrag in einer Nebenforderung nicht rechtfertigt, sofern der Kläger vor der Entscheidung auf diese Möglichkeit hingewiesen worden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 331 Abs. 1 Satz 1** (Versäumnisurteil gegen den nicht erschienenen Beklagten: das tatsächliche mündliche Vorbringen des Klägers gilt als zugestanden). Satz 2 (`Dies gilt nicht für Vorbringen zur Zuständigkeit ...`) is modelled as the Boolean exception `excluded_submission_topic`. The other subsections are out of scope: Abs. 2 (Entscheidung nach dem Klageantrag oder Klageabweisung), and Abs. 3 (Entscheidung ohne mündliche Verhandlung nach Antrag des Klägers bei nicht rechtzeitiger Verteidigungsanzeige nach § 276).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `application_for_default_judgment` (trigger) | BOOL | `Beantragt der Kläger gegen den ... Beklagten das Versäumnisurteil` | `applicationForDefaultJudgment` |
| `defendant_absent_from_hearing` | BOOL | `im Termin zur mündlichen Verhandlung nicht erschienenen Beklagten` | `defendantAbsentFromHearing` |
| `excluded_submission_topic` | BOOL | `Dies gilt nicht für Vorbringen zur Zuständigkeit des Gerichts nach § 29 Abs. 2, § 38 sowie für Vorbringen zur Sprache des Gerichts nach § 184a Absatz 3 des Gerichtsverfassungsgesetzes` (Satz 2, exception) | `excludedSubmissionTopic` |

The consequence (`ist das tatsächliche mündliche Vorbringen des Klägers als zugestanden anzunehmen`) is not an input element. `Holds` means that the consequence applies. No element is an integer: the modelled sentence states no amount, period or count.

## Verdict rule

- **`Holds`:** the trigger holds, `defendant_absent_from_hearing` holds, and `excluded_submission_topic` does not hold (`holds` = `all` of the trigger and the absence, and `not` of the exception).
- **`Negated`:** the trigger holds but the defendant appeared, or the Satz 2 exception applies.
- **`Silent`:** the trigger fails. No Versäumnisurteil is applied for, so § 331 Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS331`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application with the defendant absent and no exception, `Holds`, versus the same application with the Satz 2 exception present, `Negated`. Only `excluded_submission_topic` differs.
- `holds_requires_all_elements`: `Holds` forces the application, the absence of the defendant and the absence of the exception.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Both seats ask about the jurisdiction and language alternatives of the exception. `tests/mirror_cases.json` holds six cases with distinct input vectors: `Holds`, `Silent` with all inputs false, `Silent` with only the trigger absent, `Negated` with the defendant appearing, `Negated` with the exception, and `Negated` with both failures. Each element has one isolated flip from the `Holds` vector (trigger flip gives `Silent`; the absence and exception flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 331 Abs. 1 Satz 1 and 2 are met in the input facts. It does not model how the facts are established, which submissions were made, the content of the referenced provisions (§ 29 Abs. 2, § 38 ZPO; § 184a Abs. 3 GVG), or the procedural consequences of a Versäumnisurteil.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
