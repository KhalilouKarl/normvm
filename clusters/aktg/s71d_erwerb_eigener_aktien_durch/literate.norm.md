# AktG § 71d — Erwerb eigener Aktien durch Dritte

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 71d, 144590, 145591, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>Ein im eigenen Namen, jedoch für Rechnung der Gesellschaft handelnder Dritter darf Aktien der Gesellschaft nur erwerben oder besitzen, soweit dies der Gesellschaft nach § 71 Abs. 1 Nr. 1 bis 5, 7 und 8 und Abs. 2 gestattet wäre. Gleiches gilt für den Erwerb oder den Besitz von Aktien der Gesellschaft durch ein abhängiges oder ein im Mehrheitsbesitz der Gesellschaft stehendes Unternehmen sowie für den Erwerb oder den Besitz durch einen Dritten, der im eigenen Namen, jedoch für Rechnung eines abhängigen oder eines im Mehrheitsbesitz der Gesellschaft stehenden Unternehmens handelt. Bei der Berechnung des Anteils am Grundkapital nach § 71 Abs. 2 Satz 1 und § 71c Abs. 2 gelten diese Aktien als Aktien der Gesellschaft. Im übrigen gelten § 71 Abs. 3 und 4, §§ 71a bis 71c sinngemäß. Der Dritte oder das Unternehmen hat der Gesellschaft auf ihr Verlangen das Eigentum an den Aktien zu verschaffen. Die Gesellschaft hat den Gegenwert der Aktien zu erstatten.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 71d Satz 1** (Erwerb oder Besitz von Aktien durch einen im eigenen Namen, jedoch für Rechnung der Gesellschaft handelnden Dritten). The scaffolded slice is a single unnumbered paragraph; Satz 1 is the first sentence (`Ein im eigenen Namen, jedoch für Rechnung der Gesellschaft handelnder Dritter darf Aktien der Gesellschaft nur erwerben oder besitzen, soweit dies der Gesellschaft nach § 71 Abs. 1 Nr. 1 bis 5, 7 und 8 und Abs. 2 gestattet wäre.`).

Out of scope: Satz 2 (acquisition or holding by a dependent or majority-owned undertaking, and by a third party acting for its account), Satz 3 (computation of the share of the capital under § 71 Abs. 2 Satz 1 and § 71c Abs. 2), Satz 4 (the cross-reference to § 71 Abs. 3 und 4 and §§ 71a bis 71c), Satz 5 (the duty to transfer ownership on demand) and Satz 6 (the duty to reimburse the value). The consequences in Satz 5 and Satz 6 are not input elements.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `acquires_or_possesses_shares` (trigger) | BOOL | `Aktien der Gesellschaft nur erwerben oder besitzen` | `acquiresOrPossesses` |
| `acts_in_own_name_for_company_account` | BOOL | `im eigenen Namen, jedoch für Rechnung der Gesellschaft handelnder Dritter` | `actsForCompanyAccount` |
| `permitted_under_71` | BOOL | `soweit dies der Gesellschaft nach § 71 Abs. 1 Nr. 1 bis 5, 7 und 8 und Abs. 2 gestattet wäre` | `permittedUnder71` |

No element is an integer: Satz 1 states no amount, period or count. The numbers in `§ 71 Abs. 1 Nr. 1 bis 5, 7 und 8` are cross-references to permitted grounds, not thresholds, and are carried as the single Boolean `permitted_under_71`.

The legal consequence (`darf ... nur`, i.e. the acquisition is restricted to the permitted scope) is not an input element. `Holds` means that the conditions of Satz 1 are met for the acquisition or holding in the input facts.

## Verdict rule

- **`Holds`:** the trigger holds, the third party acts in its own name for the company's account, and the acquisition or holding would be permitted to the company under § 71 Abs. 1 Nr. 1 bis 5, 7 und 8 und Abs. 2. `holds` = `all` of the three elements.
- **`Negated`:** the trigger holds but the third party does not act for the company's account, or the permission under § 71 is not given. Example: `Negated` with both failures (`factsMultiFail`).
- **`Silent`:** the trigger fails. No acquisition or holding is present, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS71d`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same acquisition for the company's account, `Holds`, versus the same acquisition without permission under § 71, `Negated`. Only `permitted_under_71` differs.
- `holds_requires_all_elements`: `Holds` forces every condition of Satz 1.
- `silent_requires_no_acquisition`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/gesellschaft.json` (Gesellschaft) and `seats/dritter.json` (Dritter). The permission element's seat questions list every statutory alternative: § 71 Abs. 1 Nr. 1, 2, 3, 4, 5, 7 and 8 and § 71 Abs. 2.

`tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (two failures), `Negated` (one failure, two variants), `Silent` (no acquisition, two variants), and the isolated flips from the `Holds` vector (trigger flip gives `Silent`, the other two flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Satz 1 are met in the input facts. It does not model the holdings of dependent or majority-owned undertakings (Satz 2), the calculation of the capital share (Satz 3), the cross-referenced rules (Satz 4), or the duties to transfer ownership and to reimburse value (Satz 5 and 6).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
