# TierSchG § 13 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tierschg, § 13, 95352, 97274, 97f1c4bf8cf136d3e5646dfa27a911e8d8df0e7dce8729f48e4642db90b93c1c) -->
```xml-slice
<Content><P>(1) Es ist verboten, zum Fangen, Fernhalten oder Verscheuchen von Wirbeltieren Vorrichtungen oder Stoffe anzuwenden, wenn damit die Gefahr vermeidbarer Schmerzen, Leiden oder Schäden für Wirbeltiere verbunden ist; dies gilt nicht für die Anwendung von Vorrichtungen oder Stoffen, die auf Grund anderer Rechtsvorschriften zugelassen sind. Vorschriften des Jagdrechts, des Naturschutzrechts, des Pflanzenschutzrechts und des Seuchenrechts bleiben unberührt.</P><P>(2) Das Bundesministerium wird ermächtigt, durch Rechtsverordnung mit Zustimmung des Bundesrates zum Schutz des Wildes Maßnahmen anzuordnen, die das Wild vor vermeidbaren Schmerzen oder Schäden durch land- oder forstwirtschaftliche Arbeiten schützen.</P><P>(3) Das Bundesministerium wird ermächtigt, im Einvernehmen mit dem Bundesministerium für Wirtschaft und Energie und dem Bundesministerium für Umwelt, Naturschutz und nukleare Sicherheit durch Rechtsverordnung mit Zustimmung des Bundesrates, soweit es zum Schutz der Tiere erforderlich ist, das Halten von Tieren wildlebender Arten, den Handel mit solchen Tieren sowie ihre Einfuhr oder ihre Ausfuhr aus dem Inland in einen Staat, der der Europäischen Union nicht angehört (Ausfuhr), zu verbieten, zu beschränken oder von einer Genehmigung abhängig zu machen. Als Genehmigungsvoraussetzung kann insbesondere gefordert werden, dass der Antragsteller die für die jeweilige Tätigkeit erforderliche Zuverlässigkeit und die erforderlichen fachlichen Kenntnisse und Fähigkeiten besitzt und nachweist sowie dass eine den Anforderungen des § 2 entsprechende Ernährung, Pflege und Unterbringung der Tiere sichergestellt ist. In der Rechtsverordnung können ferner Anforderungen an den Nachweis der erforderlichen Zuverlässigkeit und der erforderlichen fachlichen Kenntnisse und Fähigkeiten nach Satz 2 festgelegt sowie das Verfahren des Nachweises geregelt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 13 Abs. 1 Satz 1** (Verbot der Anwendung von Vorrichtungen oder Stoffen zum Fangen, Fernhalten oder Verscheuchen von Wirbeltieren bei Gefahr vermeidbarer Schmerzen, Leiden oder Schäden). The prohibition sentence carries the conditions of the rule. The exception clause (`dies gilt nicht für ...`) is modelled as the Boolean `authorized_by_other_law`. The savings sentence (`Vorschriften des Jagdrechts ... bleiben unberührt`) is a priority clause and is not modelled as an input.

Out of scope: Abs. 2 (Verordnungsermächtigung zum Schutz des Wildes) and Abs. 3 (Verordnungsermächtigung zu Halten, Handel und Ein- und Ausfuhr wildlebender Tiere). The content of the other legal provisions that authorize devices or substances is not modelled; only the Boolean fact that such an authorization exists enters the verdict.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `device_or_substance_applied` (trigger) | BOOL | `Es ist verboten, zum Fangen, Fernhalten oder Verscheuchen von Wirbeltieren Vorrichtungen oder Stoffe anzuwenden` | `deviceOrSubstanceApplied` |
| `avoidable_harm_risk` | BOOL | `wenn damit die Gefahr vermeidbarer Schmerzen, Leiden oder Schäden für Wirbeltiere verbunden ist` | `avoidableHarmRisk` |
| `authorized_by_other_law` | BOOL | `dies gilt nicht für die Anwendung von Vorrichtungen oder Stoffen, die auf Grund anderer Rechtsvorschriften zugelassen sind` (exception) | `authorizedByOtherLaw` |

No element is an integer: the slice states no amount, period, count or rate for this subsection. The consequence (`verboten`) is not an input element. `Holds` means that the conditions of the prohibition are met and the prohibition applies.

## Verdict rule

- **`Holds`:** the trigger holds, `avoidable_harm_risk` holds and `authorized_by_other_law` does not hold (`holds` = `all` of the trigger, the harm risk and `not` of the exception).
- **`Negated`:** the trigger holds but the harm risk is absent or the other-law authorization applies. Example: `Negated` with the authorization present (`factsAuthorized`).
- **`Silent`:** the trigger fails. No device or substance is applied for the listed purposes, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.TierschgS13`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application with the harm risk present, `Holds`, versus the same application with the other-law authorization present, `Negated`. Only `authorized_by_other_law` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the harm risk and the absence of the authorization.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/tierschutzbehoerde.json` (Tierschutzbehörde) and `seats/anwender.json` (Anwender). Each seat question enumerates every alternative of its element: the three purposes `Fangen`, `Fernhalten` and `Verscheuchen`, and the three kinds of harm `Schmerzen`, `Leiden` and `Schäden`. `tests/mirror_cases.json` holds eight cases with pairwise distinct input vectors: `Holds`, three `Negated` cases (including the authorization flip and the harm-risk flip), three `Silent` cases, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, whether a harm is avoidable in a given case, which other legal provisions authorize a device or substance, or any enforcement consequence.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
