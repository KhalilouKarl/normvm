# ZPO § 78b — Notanwalt

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 78b, 200722, 201248, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Insoweit eine Vertretung durch Anwälte geboten ist, hat das Prozessgericht einer Partei auf ihren Antrag durch Beschluss für den Rechtszug einen Rechtsanwalt zur Wahrnehmung ihrer Rechte beizuordnen, wenn sie einen zu ihrer Vertretung bereiten Rechtsanwalt nicht findet und die Rechtsverfolgung oder Rechtsverteidigung nicht mutwillig oder aussichtslos erscheint.</P><P>(2) Gegen den Beschluss, durch den die Beiordnung eines Rechtsanwalts abgelehnt wird, findet die sofortige Beschwerde statt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 78b Abs. 1 Satz 1** (Beiordnung eines Rechtsanwalts durch das Prozessgericht auf Antrag). The rule's conditions are the clauses `Insoweit eine Vertretung durch Anwälte geboten ist`, `auf ihren Antrag`, `wenn sie einen zu ihrer Vertretung bereiten Rechtsanwalt nicht findet` and `die Rechtsverfolgung oder Rechtsverteidigung nicht mutwillig oder aussichtslos erscheint`. The consequence (`hat ... einen Rechtsanwalt ... beizuordnen`) is not an input element.

Out of scope: Abs. 2 (sofortige Beschwerde against a refusal of assignment). The Rechtszug limitation (`für den Rechtszug`) is recorded as a scope note only and is not modelled as an element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `lawyer_representation_required` (trigger) | BOOL | `Insoweit eine Vertretung durch Anwälte geboten ist` | `lawyerRepresentationRequired` |
| `application_filed` | BOOL | `auf ihren Antrag` | `applicationFiled` |
| `no_willing_lawyer_found` | BOOL | `wenn sie einen zu ihrer Vertretung bereiten Rechtsanwalt nicht findet` | `noWillingLawyerFound` |
| `not_frivolous_or_hopeless` | BOOL | `die Rechtsverfolgung oder Rechtsverteidigung nicht mutwillig oder aussichtslos erscheint` | `notFrivolousOrHopeless` |

The slice states no amount, period or count for this subsection, so no integer element is used. The alternatives `mutwillig` and `aussichtslos` form one element and are not split. Both are named in the seat questions.

## Verdict rule

- **`Holds`:** the trigger holds and `application_filed`, `no_willing_lawyer_found` and `not_frivolous_or_hopeless` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three further conditions fails. Example: `Negated` with no application (`factsMultiFail`).
- **`Silent`:** the trigger fails. No lawyer representation is required, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS78b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same party with all conditions met, `Holds`, versus the same party without a filed application, `Negated`. Only `application_filed` differs.
- `holds_requires_all_elements`: `Holds` forces every condition of Abs. 1 Satz 1.
- `silent_requires_no_representation`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller.json` (Antragsteller auf Beiordnung) and `seats/gegenpartei.json` (Gegenpartei). `tests/mirror_cases.json` holds seven cases: `Holds`; `Negated` (several failures); `Silent` (no representation required, all false); `Silent` from the trigger flip of the `Holds` vector; and one isolated flip per remaining element from the `Holds` vector (each `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model whether a lawyer is in fact available, how the court assesses `mutwillig` or `aussichtslos`, the appointment order itself, or the appeal under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
