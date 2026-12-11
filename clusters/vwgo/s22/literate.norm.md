# VwGO § 22 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 22, 26090, 26951, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>Zu ehrenamtlichen Richtern können nicht berufen werden <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Mitglieder des Bundestages, des Europäischen Parlaments, der gesetzgebenden Körperschaften eines Landes, der Bundesregierung oder einer Landesregierung,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Richter,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Beamte und Angestellte im öffentlichen Dienst, soweit sie nicht ehrenamtlich tätig sind,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Berufssoldaten und Soldaten auf Zeit,</LA></DD><DT>4a.</DT><DD Font="normal"><LA Size="normal">(weggefallen)</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Rechtsanwälte, Notare und Personen, die fremde Rechtsangelegenheiten geschäftsmäßig besorgen.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled sentence: the single operative sentence of § 22 (`Zu ehrenamtlichen Richtern können nicht berufen werden` with the list Nr. 1 to 5). The list is the only operative content of the section; it is modelled as one rule of exclusion. Nr. 4a (`(weggefallen)`) carries no text and is not modelled.

Element by element (element id → words of the slice):

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `appointment_intended` (trigger) | BOOL | `Zu ehrenamtlichen Richtern … berufen werden` | trigger: the rule applies only where an appointment is intended |
| `legislative_or_government_member` | BOOL | `Mitglieder des Bundestages, des Europäischen Parlaments, der gesetzgebenden Körperschaften eines Landes, der Bundesregierung oder einer Landesregierung` (Nr. 1) | exclusion category |
| `judge` | BOOL | `Richter` (Nr. 2) | exclusion category |
| `public_service_employee_not_honorary` | BOOL | `Beamte und Angestellte im öffentlichen Dienst, soweit sie nicht ehrenamtlich tätig sind` (Nr. 3) | exclusion category (qualifier `soweit sie nicht ehrenamtlich tätig sind` is part of this one category) |
| `armed_forces_professional_or_temporary_soldier` | BOOL | `Berufssoldaten und Soldaten auf Zeit` (Nr. 4) | exclusion category |
| `legal_services_provider` | BOOL | `Rechtsanwälte, Notare und Personen, die fremde Rechtsangelegenheiten geschäftsmäßig besorgen` (Nr. 5) | exclusion category |

No element is an integer: the slice states no amount, period or count. The consequence (`können nicht berufen werden`) is not an input element. `Holds` means that the appointment is excluded under the list.

The five categories are alternatives: one category suffices. The `holds` expression is `all` of the trigger and `any` of the five categories.

## Verdict rule

- **`Silent`:** the trigger fails (`appointment_intended` is false). § 22 is not engaged.
- **`Holds`:** the trigger holds and at least one exclusion category holds (`holds` = `all` of the trigger and `any` of the five categories).
- **`Negated`:** the trigger holds and no exclusion category holds. The exclusion of § 22 does not apply to the facts given.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS22`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same appointment with the judge category present (`Holds`) versus absent (`Negated`). Only `judge` differs.
- `holds_requires_trigger_and_category`: `Holds` forces the trigger and at least one of the five categories.
- `silent_requires_no_appointment`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same six core fields: `seats/behoerde.json` (berufende Behörde) and `seats/vorgeschlagene_person.json` (vorgeschlagene Person). Each seat question covers every alternative of the category it maps to (for example, Nr. 1 names the Bundestag, the Europäisches Parlament, a Landesparlament, the Bundesregierung and a Landesregierung).

`tests/mirror_cases.json` holds twelve cases: base cases with each category alone (`Holds`), the trigger-absent case (`Silent`), the judge-absent case (`Negated`), and one isolated flip per element from the judge `Holds` vector. The trigger flip gives `Silent`. The judge flip gives `Negated`. The flips of the other four categories give `Holds`, because the categories are alternatives and the judge category still holds in those vectors.

## Scope and limits

Out of scope: the appointment procedure and any other provision on who may be appointed. The verdict only states whether the exclusion categories listed in the pinned § 22 text apply to the facts given. It does not model how the facts are established, or how the term `ehrenamtlich tätig` is to be read beyond the statutory qualifier in Nr. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
