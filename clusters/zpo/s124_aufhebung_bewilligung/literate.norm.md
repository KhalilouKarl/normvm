# ZPO § 124 — Aufhebung der Bewilligung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 124, 260498, 262315, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Das Gericht soll die Bewilligung der Prozesskostenhilfe aufheben, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Partei durch unrichtige Darstellung des Streitverhältnisses die für die Bewilligung der Prozesskostenhilfe maßgebenden Voraussetzungen vorgetäuscht hat;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Partei absichtlich oder aus grober Nachlässigkeit unrichtige Angaben über die persönlichen oder wirtschaftlichen Verhältnisse gemacht oder eine Erklärung nach § 120a Absatz 1 Satz 3 nicht oder ungenügend abgegeben hat;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die persönlichen oder wirtschaftlichen Voraussetzungen für die Prozesskostenhilfe nicht vorgelegen haben; in diesem Fall ist die Aufhebung ausgeschlossen, wenn seit der rechtskräftigen Entscheidung oder sonstigen Beendigung des Verfahrens vier Jahre vergangen sind;</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die Partei entgegen § 120a Absatz 2 Satz 1 bis 3 dem Gericht wesentliche Verbesserungen ihrer Einkommens- und Vermögensverhältnisse oder Änderungen ihrer Anschrift absichtlich oder aus grober Nachlässigkeit unrichtig oder nicht unverzüglich mitgeteilt hat;</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">die Partei länger als drei Monate mit der Zahlung einer Monatsrate oder mit der Zahlung eines sonstigen Betrages im Rückstand ist.</LA></DD></DL></P><P>(2) Das Gericht kann die Bewilligung der Prozesskostenhilfe aufheben, soweit die von der Partei beantragte Beweiserhebung auf Grund von Umständen, die im Zeitpunkt der Bewilligung der Prozesskostenhilfe noch nicht berücksichtigt werden konnten, keine hinreichende Aussicht auf Erfolg bietet oder der Beweisantritt mutwillig erscheint.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 124 Abs. 2** (Aufhebung der Bewilligung, soweit die von der Partei beantragte Beweiserhebung betroffen ist). The conditions are the words `soweit die von der Partei beantragte Beweiserhebung auf Grund von Umständen, … keine hinreichende Aussicht auf Erfolg bietet oder der Beweisantritt mutwillig erscheint`.

Out of scope: Abs. 1 (the five grounds Nr. 1 to 5 of the mandatory revocation, with their own exclusion and period rules), because a single Boolean element for the five alternatives would restate the rule rather than model separate conditions. Abs. 2 is modelled as one trigger and two condition elements. The consequence (`kann … aufheben`) is not an input element, and the discretion it grants is not modelled. `Holds` means that the conditions of Abs. 2 are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `evidence_requested_by_party` (trigger) | BOOL | `die von der Partei beantragte Beweiserhebung` | `evidenceRequestedByParty` |
| `based_on_unconsidered_circumstances` | BOOL | `auf Grund von Umständen, die im Zeitpunkt der Bewilligung der Prozesskostenhilfe noch nicht berücksichtigt werden konnten` | `basedOnUnconsideredCircumstances` |
| `no_prospect_or_frivolous` | BOOL | `keine hinreichende Aussicht auf Erfolg bietet oder der Beweisantritt mutwillig erscheint` (two alternatives joined by `oder`, one element) | `noProspectOrFrivolous` |

No element is an integer: the slice states no amount, day count or rate for this subsection.

## Verdict rule

- **`Holds`:** the trigger holds, `based_on_unconsidered_circumstances` holds, and `no_prospect_or_frivolous` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two conditions fails.
- **`Silent`:** the trigger fails. The party has not requested the taking of evidence, so Abs. 2 is not engaged.

The `oder` alternatives in `no_prospect_or_frivolous` are kept in one element. The seats in `seats/partei.json` and `seats/staatskasse.json` each ask about both alternatives.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS124`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same request with all conditions met, `Holds`, versus the same request without a sufficient prospect or frivolity, `Negated`. Only `no_prospect_or_frivolous` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_request`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/partei.json` (Partei, grantee of aid) and `seats/staatskasse.json` (Staatskasse). `tests/mirror_cases.json` holds six cases with distinct input vectors: `Holds`, `Silent` (trigger flipped, and all false), and `Negated` (single failed condition, both conditions failed, and the isolated flip of the trigger is covered by the Silent case).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, whether the court exercises its discretion under `kann`, or the procedural effects of a revocation. Abs. 1 and the remaining sentences of § 124 are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
