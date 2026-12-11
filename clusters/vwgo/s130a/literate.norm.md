# VwGO § 130a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 130a, 182018, 182311, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>Das Oberverwaltungsgericht kann über die Berufung durch Beschluß entscheiden, wenn es sie einstimmig für begründet oder einstimmig für unbegründet hält und eine mündliche Verhandlung nicht für erforderlich hält. § 125 Abs. 2 Satz 3 bis 5 gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 130a, Satz 1** (Entscheidung über die Berufung durch Beschluss durch das Oberverwaltungsgericht). The slice has a single operative sentence; its conditions are modelled here. The second sentence (`§ 125 Abs. 2 Satz 3 bis 5 gilt entsprechend.`) is a cross-reference and is not modelled.

Out of scope: the content of § 125 Abs. 2 Satz 3 bis 5, which appears only as a cross-reference, and the procedural consequences of a decision by Beschluss.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `appeal_before_ovg` (trigger) | BOOL | `über die Berufung` (the appeal is the subject of the decision) | `appealBeforeOvg` |
| `unanimous_merits_view` | BOOL | `wenn es sie einstimmig für begründet oder einstimmig für unbegründet hält` (one element with two alternatives: unanimous view that the appeal is well-founded, or unanimous view that it is unfounded) | `unanimousMeritsView` |
| `oral_hearing_not_required` | BOOL | `eine mündliche Verhandlung nicht für erforderlich hält` | `oralHearingNotRequired` |

No element is an integer: the slice states no amount, period or count. The consequence (`entscheiden` by `Beschluß`) is not an input element. `Holds` means that the conditions of Satz 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `unanimous_merits_view` holds and `oral_hearing_not_required` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the unanimity condition or the no-oral-hearing condition fails.
- **`Silent`:** the trigger fails. No appeal is to be decided by the Oberverwaltungsgericht, so § 130a is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS130a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same appeal with the unanimity condition met and no oral hearing required, `Holds`, versus the same appeal with an oral hearing still required, `Negated`. Only `oral_hearing_not_required` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_no_appeal`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/berufungsklaeger.json` (Berufungskläger) and `seats/berufungsbeklagter.json` (Berufungsbeklagter). Each seat question covers both alternatives of `unanimous_merits_view` (well-founded and unfounded). `tests/mirror_cases.json` holds six cases: `Holds`, `Silent` (trigger flipped from the `Holds` vector), `Negated` (unanimity flipped), `Negated` (oral hearing flipped), `Silent` (all false) and `Negated` (trigger present, both conditions false).

## Scope and limits

The verdict only states whether the conditions of Satz 1 are met in the input facts. It does not model how the facts are established, the reasons given in a decision, or the procedural consequences of a decision by Beschluss, including the cross-referenced § 125 Abs. 2 Satz 3 bis 5.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
