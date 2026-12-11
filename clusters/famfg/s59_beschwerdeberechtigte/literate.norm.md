# FamFG § 59 — Beschwerdeberechtigte

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 59, 189036, 189453, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Die Beschwerde steht demjenigen zu, der durch den Beschluss in seinen Rechten beeinträchtigt ist.</P><P>(2) Wenn ein Beschluss nur auf Antrag erlassen werden kann und der Antrag zurückgewiesen worden ist, steht die Beschwerde nur dem Antragsteller zu.</P><P>(3) Die Beschwerdeberechtigung von Behörden bestimmt sich nach den besonderen Vorschriften dieses oder eines anderen Gesetzes.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 59 Abs. 2** (Beschwerdeberechtigung, wenn ein Beschluss nur auf Antrag erlassen werden kann und der Antrag zurückgewiesen worden ist). Sentence 1 of Abs. 1 (general entitlement of the person impaired in their rights) and Abs. 3 (Behörden, referred to other statutes) are out of scope and not modelled. Abs. 2 is modelled because it has the clearest conditions and consequence; the consequence (`steht ... die Beschwerde nur dem Antragsteller zu`) is not an input element. `Holds` means that the complaint right belongs to the party in the input facts.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `decision_only_on_application` (trigger) | BOOL | `Wenn ein Beschluss nur auf Antrag erlassen werden kann` | `decisionOnlyOnApplication` |
| `application_rejected` (trigger) | BOOL | `der Antrag zurückgewiesen worden ist` | `applicationRejected` |
| `party_is_applicant` | BOOL | `nur dem Antragsteller` (the party the right is restricted to) | `partyIsApplicant` |

No element is an integer: the slice states no period, amount or count. The two trigger elements together form the condition of Abs. 2 (`trigger` = `all` of both); `party_is_applicant` is the condition that the complaint right is restricted to the applicant.

## Verdict rule

- **`Silent`:** the trigger fails, i.e. not both `decision_only_on_application` and `application_rejected` hold. Abs. 2 is not engaged.
- **`Holds`:** the trigger holds and `party_is_applicant` holds.
- **`Negated`:** the trigger holds and `party_is_applicant` does not hold.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS59`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application-rejection case with the complainant as applicant, `Holds`, versus the complainant not being the applicant, `Negated`. Only `party_is_applicant` differs.
- `holds_requires_all_elements`: `Holds` forces all three conditions.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/nicht_antragsteller.json` (Beteiligter, der nicht Antragsteller ist). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (the isolated flip of `party_is_applicant`), `Silent` cases for the flip of each trigger element, and further `Silent` vectors with the trigger absent.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not decide who is impaired in their rights under Abs. 1, the rules for Behörden under Abs. 3, the time limits or form of the complaint, or the procedural consequences of a decision.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
