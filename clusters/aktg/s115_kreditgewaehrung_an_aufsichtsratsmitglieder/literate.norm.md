# AktG § 115 — Kreditgewährung an Aufsichtsratsmitglieder

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 115, 247310, 249593, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Gesellschaft darf ihren Aufsichtsratsmitgliedern Kredit nur mit Einwilligung des Aufsichtsrats gewähren. Eine herrschende Gesellschaft darf Kredite an Aufsichtsratsmitglieder eines abhängigen Unternehmens nur mit Einwilligung ihres Aufsichtsrats, eine abhängige Gesellschaft darf Kredite an Aufsichtsratsmitglieder des herrschenden Unternehmens nur mit Einwilligung des Aufsichtsrats des herrschenden Unternehmens gewähren. Die Einwilligung kann nur für bestimmte Kreditgeschäfte oder Arten von Kreditgeschäften und nicht für länger als drei Monate im voraus erteilt werden. Der Beschluß über die Einwilligung hat die Verzinsung und Rückzahlung des Kredits zu regeln. Betreibt das Aufsichtsratsmitglied ein Handelsgewerbe als Einzelkaufmann, so ist die Einwilligung nicht erforderlich, wenn der Kredit für die Bezahlung von Waren gewährt wird, welche die Gesellschaft seinem Handelsgeschäft liefert.</P><P>(2) Absatz 1 gilt auch für Kredite an den Ehegatten, Lebenspartner oder an ein minderjähriges Kind eines Aufsichtsratsmitglieds und für Kredite an einen Dritten, der für Rechnung dieser Personen oder für Rechnung eines Aufsichtsratsmitglieds handelt.</P><P>(3) Ist ein Aufsichtsratsmitglied zugleich gesetzlicher Vertreter einer anderen juristischen Person oder Gesellschafter einer Personenhandelsgesellschaft, so darf die Gesellschaft der juristischen Person oder der Personenhandelsgesellschaft Kredit nur mit Einwilligung des Aufsichtsrats gewähren; Absatz 1 Satz 3 und 4 gilt sinngemäß. Dies gilt nicht, wenn die juristische Person oder die Personenhandelsgesellschaft mit der Gesellschaft verbunden ist oder wenn der Kredit für die Bezahlung von Waren gewährt wird, welche die Gesellschaft der juristischen Person oder der Personenhandelsgesellschaft liefert.</P><P>(4) Wird entgegen den Absätzen 1 bis 3 Kredit gewährt, so ist der Kredit ohne Rücksicht auf entgegenstehende Vereinbarungen sofort zurückzugewähren, wenn nicht der Aufsichtsrat nachträglich zustimmt.</P><P>(5) Ist die Gesellschaft ein Kreditinstitut oder Finanzdienstleistungsinstitut, auf das § 15 des Gesetzes über das Kreditwesen anzuwenden ist, gelten anstelle der Absätze 1 bis 4 die Vorschriften des Gesetzes über das Kreditwesen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 115 Abs. 1** (Kreditgewährung an Aufsichtsratsmitglieder nur mit Einwilligung des Aufsichtsrats). The rule is read from Satz 1, with the consent conditions of Satz 3 and 4 and the exception of Satz 5. Satz 2 (Konzern case) is out of scope and is not modelled.

Out of scope: Abs. 1 Satz 2 (herrschende und abhängige Gesellschaft, consent of the other board); Abs. 2 (Kredite an Ehegatten, Lebenspartner, minderjähriges Kind, Dritte); Abs. 3 (gesetzlicher Vertreter einer anderen juristischen Person oder Gesellschafter einer Personenhandelsgesellschaft); Abs. 4 (sofortige Rückzahlung bei Verstoß, nachträgliche Zustimmung); Abs. 5 (Kreditinstitute und Finanzdienstleistungsinstitute, Gesetz über das Kreditwesen). The model covers only a direct credit granted by the company itself to its own board member.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `credit_to_board_member` (trigger) | BOOL | `Die Gesellschaft darf ihren Aufsichtsratsmitgliedern Kredit` (Satz 1) | `creditToBoardMember` |
| `supervisory_board_consent` | BOOL | `nur mit Einwilligung des Aufsichtsrats gewähren` (Satz 1) | `supervisoryBoardConsent` |
| `consent_specific_credit` | BOOL | `Die Einwilligung kann nur für bestimmte Kreditgeschäfte oder Arten von Kreditgeschäften` (Satz 3) | `consentSpecificCredit` |
| `consent_max_three_months_ahead` | BOOL | `und nicht für länger als drei Monate im voraus erteilt werden` (Satz 3) | `consentMaxThreeMonthsAhead` |
| `interest_repayment_resolved` | BOOL | `Der Beschluß über die Einwilligung hat die Verzinsung und Rückzahlung des Kredits zu regeln` (Satz 4) | `interestRepaymentResolved` |
| `einzelkaufmann_goods_exception` | BOOL | `Betreibt das Aufsichtsratsmitglied ein Handelsgewerbe als Einzelkaufmann` and `wenn der Kredit für die Bezahlung von Waren gewährt wird, welche die Gesellschaft seinem Handelsgeschäft liefert` (Satz 5, exception) | `einzelkaufmannGoodsException` |

No element is an integer: the slice states no amount and no period in days. The period of three months (Satz 3) is a BOOL element (`consent_max_three_months_ahead`), as the period is stated in months. The consequence (the credit may be granted, or the credit is to be repaid under Abs. 4) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

The consent conditions and the exception are read together: the consent conditions are needed unless the Satz 5 exception applies, in which case the consent is not required.

## Verdict rule

- **`Holds`:** `credit_to_board_member` holds, and either `einzelkaufmann_goods_exception` holds or all of `supervisory_board_consent`, `consent_specific_credit`, `consent_max_three_months_ahead` and `interest_repayment_resolved` hold (`holds` = `all` of the trigger and `any` of the exception and the four-part consent conjunction).
- **`Negated`:** the trigger holds, but neither the exception nor the full set of consent conditions holds. Example: `Negated` with the trigger alone (`factsNegated`).
- **`Silent`:** the trigger fails. No credit to a board member is granted, so Abs. 1 is not engaged. The exception alone does not engage the norm (`Silent` with the exception and no trigger).

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS115`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `holds_witness` uses the consent path; `factsExceptionHolds` shows the exception path (Holds without consent).
- `boundary_witness`: the same credit with the consent present, `Holds`, versus the same credit without the supervisory board consent, `Negated`. Only `supervisory_board_consent` differs.
- `holds_requires_trigger_and_condition`: `Holds` forces the trigger and either the exception or every consent condition.
- `silent_requires_no_credit`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same six core fields: `seats/gesellschaft.json` (Gesellschaft) and `seats/aktionaer.json` (Aktionär). `tests/mirror_cases.json` holds eleven cases: `Holds` through the consent path and through the exception, `Silent` (no credit, all false, and the exception without a credit), `Negated` (credit without consent), and one isolated flip per element from the consent-path `Holds` vector. The trigger flip gives `Silent`; the consent, specific-credit, three-months and interest-and-repayment flips give `Negated`. The exception flip gives `Holds`, because the exception alone is sufficient; it is recorded as such and not as `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1, 3, 4 and 5 are met in the input facts. It does not model how the facts are established, whether a consent resolution was validly adopted, the content of any agreement, or the consequences of a credit granted without consent under Abs. 4. The conditions of Abs. 2 and 3 (related persons and legal entities) and the Konzern case of Abs. 1 Satz 2 are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
