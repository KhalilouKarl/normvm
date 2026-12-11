# StBerG § 49 — Berufsausübungsgesellschaften

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 49, 180986, 182049, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Steuerberater und Steuerbevollmächtigte dürfen sich zu Berufsausübungsgesellschaften verbinden. Sie dürfen sich zur Ausübung ihres Berufs auch in Berufsausübungsgesellschaften organisieren, deren einziger Gesellschafter sie sind.</P><P>(2) Berufsausübungsgesellschaften zur gemeinschaftlichen Berufsausübung in der Bundesrepublik Deutschland können die folgenden Rechtsformen haben: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Gesellschaften nach deutschem Recht einschließlich der Handelsgesellschaften,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Europäische Gesellschaften und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Gesellschaften, die zulässig sind nach dem Recht <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">eines Mitgliedstaats der Europäischen Union oder</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">eines Vertragsstaats des Abkommens über den Europäischen Wirtschaftsraum.</LA></DD></DL></LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 49 Abs. 2** (Rechtsformen von Berufsausübungsgesellschaften zur gemeinschaftlichen Berufsausübung in der Bundesrepublik Deutschland). The sentence `Berufsausübungsgesellschaften zur gemeinschaftlichen Berufsausübung in der Bundesrepublik Deutschland können die folgenden Rechtsformen haben:` carries the scope and the listed forms; the three numbered items (Nr. 1 to Nr. 3) are modelled as alternatives.

Out of scope: Abs. 1 (the permission for Steuerberater and Steuerbevollmächtigte to form such companies, including single-member companies) and the content of the legal forms themselves (Nr. 1 to Nr. 3 are referenced only as Boolean conditions). The Abs. 2 sentence is read as a condition list: a company falls within the listed forms when at least one listed form applies.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `joint_practice_in_germany` (trigger) | BOOL | `Berufsausübungsgesellschaften zur gemeinschaftlichen Berufsausübung in der Bundesrepublik Deutschland` | `jointPracticeInGermany` |
| `form_german_law` | BOOL | `Gesellschaften nach deutschem Recht einschließlich der Handelsgesellschaften` (Nr. 1) | `formGermanLaw` |
| `form_european_company` | BOOL | `Europäische Gesellschaften` (Nr. 2) | `formEuropeanCompany` |
| `form_eu_eea_state_law` | BOOL | `Gesellschaften, die zulässig sind nach dem Recht eines Mitgliedstaats der Europäischen Union oder eines Vertragsstaats des Abkommens über den Europäischen Wirtschaftsraum` (Nr. 3 a and b, one fact) | `formEuEeaStateLaw` |

Nr. 3 a (EU Member State) and Nr. 3 b (EEA contracting state) are one condition (the law of an EU or EEA state permits the form) and are therefore one element. No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`können ... haben`) is not an input element. `Holds` means that the company is within the listed legal forms.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `form_german_law`, `form_european_company`, `form_eu_eea_state_law` holds (`holds` = `all` of the trigger and `any` of the three forms).
- **`Negated`:** the trigger holds but none of the listed forms applies.
- **`Silent`:** the trigger fails. The company is not a Berufsausübungsgesellschaft for joint practice in the Federal Republic of Germany, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS49`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same company with the Nr. 1 legal form present, `Holds`, versus without it, `Negated`. Only `form_german_law` differs.
- `holds_requires_trigger_and_form`: `Holds` forces the trigger and at least one listed form.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragstellende_gesellschaft.json` (Antragstellende Berufsausübungsgesellschaft) and `seats/steuerberaterkammer.json` (Steuerberaterkammer). Every listed alternative of the form element has its own question in both seats.

`tests/mirror_cases.json` holds eight cases: `Holds` for each single listed form (C1 to C3) and for all forms together (C4), `Negated` (C5, no listed form), and `Silent` (C6 to C8). C5 is the isolated flip of the sole listed form in C1, C2 and C3; because each of these base vectors has exactly one form, the three isolated flips yield the same vector and are stored once. C6 is the isolated trigger flip of C1.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model the establishment of a company, the commercial or professional-law requirements for its members, the rules of Abs. 1, or the registration of a company.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
