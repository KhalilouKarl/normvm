# HGB § 172 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(hgb, § 172, 214451, 216128, 244e928a89182f45c378dfa3daa4f808617f92262ca72b3aa37f60d36f6a7ed1) -->
```xml-slice
<Content><P>(1) Im Verhältnisse zu den Gläubigern der Gesellschaft wird nach der Eintragung in das Handelsregister die Haftsumme eines Kommanditisten durch den in der Eintragung angegebenen Betrag bestimmt.</P><P>(2) Auf eine nicht eingetragene Erhöhung der aus dem Handelsregister ersichtlichen Haftsumme können sich die Gläubiger nur berufen, wenn die Erhöhung in handelsüblicher Weise kundgemacht oder ihnen in anderer Weise von der Gesellschaft mitgeteilt worden ist.</P><P>(3) Eine Vereinbarung der Gesellschafter, durch die einem Kommanditisten die Einlage erlassen oder gestundet wird, ist den Gläubigern gegenüber unwirksam.</P><P>(4) Soweit die Einlage eines Kommanditisten zurückbezahlt wird, gilt sie den Gläubigern gegenüber als nicht geleistet. Das gleiche gilt, soweit ein Kommanditist Gewinnanteile entnimmt, während sein Kapitalanteil durch Verlust unter den Betrag der Haftsumme herabgemindert ist, oder soweit durch die Entnahme der Kapitalanteil unter den bezeichneten Betrag herabgemindert wird. Bei der Berechnung des Kapitalanteils nach Satz 2 sind Beträge im Sinne der §§ 253 Absatz 6 Satz 2 und 268 Absatz 8 nicht zu berücksichtigen.</P><P>(5) Gegenüber den Gläubigern einer Gesellschaft, bei der kein persönlich haftender Gesellschafter eine natürliche Person ist, gilt die Einlage eines Kommanditisten als nicht geleistet, soweit sie in Anteilen an den persönlich haftenden Gesellschaftern bewirkt ist. Dies gilt nicht, wenn zu den persönlich haftenden Gesellschaftern eine offene Handelsgesellschaft oder Kommanditgesellschaft gehört, bei der ein persönlich haftender Gesellschafter eine natürliche Person ist.</P></Content>
```

## Modelled subsection

This cluster models **Abs. 5 Satz 1 and Satz 2** only. Abs. 1 (Haftsumme im Verhältnis zu den Gläubigern), Abs. 2 (nicht eingetragene Erhöhung), Abs. 3 (Erlass oder Stundung der Einlage) and Abs. 4 (Rückzahlung und Gewinnentnahme) are out of scope and are not encoded in this cluster.

## Tatbestand → elements

The verdict asks whether the contribution of a Kommanditist is deemed not made toward the creditors of a company whose general partners include no natural person, to the extent the contribution is made in shares in the general partners. Three conditions are encoded as BOOL elements.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `partners_no_natural_person` | BOOL | "Gegenüber den Gläubigern einer Gesellschaft, bei der kein persönlich haftender Gesellschafter eine natürliche Person ist" | trigger |
| `contribution_via_general_partner_shares` | BOOL | "gilt die Einlage eines Kommanditisten als nicht geleistet, soweit sie in Anteilen an den persönlich haftenden Gesellschaftern bewirkt ist" | holds (required) |
| `general_partner_ohg_kg_with_natural_person` | BOOL | "Dies gilt nicht, wenn zu den persönlich haftenden Gesellschaftern eine offene Handelsgesellschaft oder Kommanditgesellschaft gehört, bei der ein persönlich haftender Gesellschafter eine natürliche Person ist." | holds (negated: exception) |

- `partners_no_natural_person` is the trigger. It is the condition under which the norm is engaged at all.
- `contribution_via_general_partner_shares` covers the word "soweit" (to the extent) and the phrase "in Anteilen an den persönlich haftenden Gesellschaftern bewirkt ist".
- `general_partner_ohg_kg_with_natural_person` covers both alternatives of the exception, "offene Handelsgesellschaft oder Kommanditgesellschaft". It enters the holds rule negated.
- The consequence "gilt ... als nicht geleistet" is not an element. A Holds verdict already means that the consequence applies.

## Verdict rule

- **Silent:** `partners_no_natural_person` is false. The norm is not engaged.
- **Holds:** `partners_no_natural_person` is true, `contribution_via_general_partner_shares` is true, and `general_partner_ohg_kg_with_natural_person` is false.
- **Negated:** `partners_no_natural_person` is true, and at least one of the two remaining conditions fails. This covers a contribution not made in general-partner shares, and the exception applying.

The rule is encoded as `holds = all [ partners_no_natural_person, contribution_via_general_partner_shares, not general_partner_ohg_kg_with_natural_person ]` with `trigger = partners_no_natural_person`. No integer elements are used, because the slice states no numbers for this subsection.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with the exception flipped from false to true turn Holds into Negated.
- `holds_requires_all_elements`: Holds forces the trigger, the contribution condition and the absence of the exception.
- `silent_requires_no_trigger`: Silent is reached only when the trigger is absent.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

Two seats map onto the same three core fields: `seats/glaeubiger.json` (creditor of the company) and `seats/kommanditist.json` (limited partner). The exception question in both seats names both alternatives, "offene Handelsgesellschaft" and "Kommanditgesellschaft".

## Scope limits

- Only Abs. 5 Satz 1 and Satz 2 are modelled. The words "Gegenüber den Gläubigern" are read as the scope of the rule and are not a separate element.
- The verdict does not decide whether a given contribution was in fact made in shares. That is an input.
- The seven fixtures in `tests/mirror_cases.json` cover Holds, Negated and Silent, one isolated flip per element from the Holds vector, and two further vectors.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
