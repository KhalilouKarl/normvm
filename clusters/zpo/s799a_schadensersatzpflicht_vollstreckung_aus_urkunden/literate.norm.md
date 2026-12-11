# ZPO § 799a — Schadensersatzpflicht bei der Vollstreckung aus Urkunden durch andere Gläubiger

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 799a, 873576, 874432, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Hat sich der Eigentümer eines Grundstücks in Ansehung einer Hypothek oder Grundschuld in einer Urkunde nach § 794 Abs. 1 Nr. 5 der sofortigen Zwangsvollstreckung in das Grundstück unterworfen und betreibt ein anderer als der in der Urkunde bezeichnete Gläubiger die Vollstreckung, so ist dieser, soweit die Vollstreckung aus der Urkunde für unzulässig erklärt wird, dem Schuldner zum Ersatz des Schadens verpflichtet, der diesem durch die Vollstreckung aus der Urkunde oder durch eine zur Abwendung der Vollstreckung erbrachte Leistung entsteht. Satz 1 gilt entsprechend, wenn sich der Schuldner wegen der Forderungen, zu deren Sicherung das Grundpfandrecht bestellt worden ist, oder wegen der Forderung aus einem demselben Zweck dienenden Schuldanerkenntnis der sofortigen Vollstreckung in sein Vermögen unterworfen hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 799a Abs. 1 Satz 1** (Schadensersatzpflicht des Gläubigers, der aus einer Grundpfandrechts-Unterwerfungsurkunde vollstreckt, obwohl er nicht der in der Urkunde bezeichnete Gläubiger ist). Satz 1 of the slice (`Hat sich der Eigentümer eines Grundstücks ... unterworfen und betreibt ein anderer als der in der Urkunde bezeichnete Gläubiger die Vollstreckung, so ist dieser, soweit die Vollstreckung aus der Urkunde für unzulässig erklärt wird, ... verpflichtet.`) carries the conditions. Satz 2 (`Satz 1 gilt entsprechend, wenn sich der Schuldner ... der sofortigen Vollstreckung in sein Vermögen unterworfen hat.`) extends the rule to a personal submission by the debtor and is out of scope. The damage (`Ersatz des Schadens`) and its causation (`durch die Vollstreckung ... oder durch eine zur Abwendung der Vollstreckung erbrachte Leistung`) are consequence terms and are not modelled. The cross-reference `§ 794 Abs. 1 Nr. 5` enters only as the description of the deed type in `owner_submission_in_deed`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `other_creditor_enforces` (trigger) | BOOL | `ein anderer als der in der Urkunde bezeichnete Gläubiger die Vollstreckung` | `otherCreditorEnforces` |
| `owner_submission_in_deed` | BOOL | `der Eigentümer eines Grundstücks in Ansehung einer Hypothek oder Grundschuld in einer Urkunde nach § 794 Abs. 1 Nr. 5 der sofortigen Zwangsvollstreckung in das Grundstück unterworfen` | `ownerSubmissionInDeed` |
| `enforcement_declared_inadmissible` | BOOL | `soweit die Vollstreckung aus der Urkunde für unzulässig erklärt wird` | `enforcementDeclaredInadmissible` |

No element is an integer: the slice states no amount, period or count. The consequence (`ist dieser ... verpflichtet`, `Ersatz des Schadens`) is not an input element. `Holds` means that the conditions of Satz 1 are met.

The phrase `soweit` in the slice limits the liability to the extent of the declared inadmissibility. The model is Boolean and records only whether the enforcement is declared inadmissible; it does not model a partial extent.

## Verdict rule

- **`Holds`:** `other_creditor_enforces`, `owner_submission_in_deed` and `enforcement_declared_inadmissible` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the owner's submission or the declaration of inadmissibility is absent.
- **`Silent`:** the trigger fails. No other creditor enforces, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS799a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same enforcement with all conditions met, `Holds`, versus the same enforcement with no declaration of inadmissibility, `Negated`. Only `enforcement_declared_inadmissible` differs.
- `holds_requires_all_elements`: `Holds` forces all three conditions.
- `silent_requires_no_enforcement`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/schuldner.json` (Schuldner, owner of the land) and `seats/betreibender_glaeubiger.json` (enforcing creditor). Both seats ask about the owner's submission in the deed by naming both alternatives of the element, `Hypothek` and `Grundschuld`. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no other creditor enforces), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two flips give `Negated`). The seventh case is a further `Silent` vector with the declaration present.

## Scope and limits

The verdict only states whether the conditions of Satz 1 are met in the input facts. It does not model the amount of damage, causation, the procedural route to a declaration of inadmissibility, or the rule of Satz 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
