# AktG § 89 — Kreditgewährung an Vorstandsmitglieder

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 89, 178690, 181799, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Gesellschaft darf ihren Vorstandsmitgliedern Kredit nur auf Grund eines Beschlusses des Aufsichtsrats gewähren. Der Beschluß kann nur für bestimmte Kreditgeschäfte oder Arten von Kreditgeschäften und nicht für länger als drei Monate im voraus gefaßt werden. Er hat die Verzinsung und Rückzahlung des Kredits zu regeln. Der Gewährung eines Kredits steht die Gestattung einer Entnahme gleich, die über die dem Vorstandsmitglied zustehenden Bezüge hinausgeht, namentlich auch die Gestattung der Entnahme von Vorschüssen auf Bezüge. Dies gilt nicht für Kredite, die ein Monatsgehalt nicht übersteigen.</P><P>(2) Die Gesellschaft darf ihren Prokuristen und zum gesamten Geschäftsbetrieb ermächtigten Handlungsbevollmächtigten Kredit nur mit Einwilligung des Aufsichtsrats gewähren. Eine herrschende Gesellschaft darf Kredite an gesetzliche Vertreter, Prokuristen oder zum gesamten Geschäftsbetrieb ermächtigte Handlungsbevollmächtigte eines abhängigen Unternehmens nur mit Einwilligung ihres Aufsichtsrats, eine abhängige Gesellschaft darf Kredite an gesetzliche Vertreter, Prokuristen oder zum gesamten Geschäftsbetrieb ermächtigte Handlungsbevollmächtigte des herrschenden Unternehmens nur mit Einwilligung des Aufsichtsrats des herrschenden Unternehmens gewähren. Absatz 1 Satz 2 bis 5 gilt sinngemäß.</P><P>(3) Absatz 2 gilt auch für Kredite an den Ehegatten, Lebenspartner oder an ein minderjähriges Kind eines Vorstandsmitglieds, eines anderen gesetzlichen Vertreters, eines Prokuristen oder eines zum gesamten Geschäftsbetrieb ermächtigten Handlungsbevollmächtigten. Er gilt ferner für Kredite an einen Dritten, der für Rechnung dieser Personen oder für Rechnung eines Vorstandsmitglieds, eines anderen gesetzlichen Vertreters, eines Prokuristen oder eines zum gesamten Geschäftsbetrieb ermächtigten Handlungsbevollmächtigten handelt.</P><P>(4) Ist ein Vorstandsmitglied, ein Prokurist oder ein zum gesamten Geschäftsbetrieb ermächtigter Handlungsbevollmächtigter zugleich gesetzlicher Vertreter oder Mitglied des Aufsichtsrats einer anderen juristischen Person oder Gesellschafter einer Personenhandelsgesellschaft, so darf die Gesellschaft der juristischen Person oder der Personenhandelsgesellschaft Kredit nur mit Einwilligung des Aufsichtsrats gewähren; Absatz 1 Satz 2 und 3 gilt sinngemäß. Dies gilt nicht, wenn die juristische Person oder die Personenhandelsgesellschaft mit der Gesellschaft verbunden ist oder wenn der Kredit für die Bezahlung von Waren gewährt wird, welche die Gesellschaft der juristischen Person oder der Personenhandelsgesellschaft liefert.</P><P>(5) Wird entgegen den Absätzen 1 bis 4 Kredit gewährt, so ist der Kredit ohne Rücksicht auf entgegenstehende Vereinbarungen sofort zurückzugewähren, wenn nicht der Aufsichtsrat nachträglich zustimmt.</P><P>(6) Ist die Gesellschaft ein Kreditinstitut oder Finanzdienstleistungsinstitut, auf das § 15 des Gesetzes über das Kreditwesen anzuwenden ist, gelten anstelle der Absätze 1 bis 5 die Vorschriften des Gesetzes über das Kreditwesen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 89 Abs. 1** (Kredite an Vorstandsmitglieder nur auf Grund eines Beschlusses des Aufsichtsrats). Sentence 1 is the rule. Sentence 2 (`Der Beschluß kann nur für bestimmte Kreditgeschäfte oder Arten von Kreditgeschäften und nicht für länger als drei Monate im voraus gefaßt werden.`) and sentence 3 (`Er hat die Verzinsung und Rückzahlung des Kredits zu regeln.`) add the conditions on the resolution. Sentence 4 (equivalence of an Entnahme with a Kredit) and the exception in sentence 5 (`Dies gilt nicht für Kredite, die ein Monatsgehalt nicht übersteigen.`) are part of Abs. 1 and are modelled through the trigger (see below).

Out of scope: Abs. 2 (Prokuristen, Handlungsbevollmächtigte, Konzernfälle), Abs. 3 (Ehegatten, Lebenspartner, Kinder, Dritte), Abs. 4 (Doppelmandate), Abs. 5 (sofortige Rückzahlung bei Verstoß) and Abs. 6 (Kreditinstitute). Abs. 1 Satz 4 (Gleichstellung der Entnahme) is not a separate element: the modelled trigger is the Kredit itself.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `credit_granted` | BOOL | `Die Gesellschaft darf ihren Vorstandsmitgliedern Kredit … gewähren` | trigger (part) |
| `loan_exceeds_monthly_salary` | BOOL | `Dies gilt nicht für Kredite, die ein Monatsgehalt nicht übersteigen.` (negated) | trigger (part) |
| `supervisory_board_resolution` | BOOL | `nur auf Grund eines Beschlusses des Aufsichtsrats` | holds |
| `resolution_covers_specific_loans` | BOOL | `Der Beschluß kann nur für bestimmte Kreditgeschäfte oder Arten von Kreditgeschäften` | holds |
| `resolution_within_three_months` | BOOL | `nicht für länger als drei Monate im voraus gefaßt werden` | holds |
| `resolution_regulates_interest_and_repayment` | BOOL | `Er hat die Verzinsung und Rückzahlung des Kredits zu regeln.` | holds |

No element is an integer. The statute states the period of the resolution in months (`drei Monate`), which is modelled as the BOOL `resolution_within_three_months` (`innerhalb der Frist`). The salary exception refers to `ein Monatsgehalt` without a euro amount, so it is also a BOOL. The consequence of Abs. 1 (the prohibition of the grant without resolution, and the rule that the loan is to be repaid immediately under Abs. 5) is not an input element.

## Verdict rule

- **`Silent`:** the trigger fails, that is, no Kredit is granted to a board member, or the Kredit does not exceed one monthly salary. Abs. 1 is not engaged.
- **`Holds`:** the trigger holds and `supervisory_board_resolution`, `resolution_covers_specific_loans`, `resolution_within_three_months` and `resolution_regulates_interest_and_repayment` all hold.
- **`Negated`:** the trigger holds and at least one of the four resolution conditions fails.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS89`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same loan with a resolution made within three months, `Holds`, versus the same loan with a resolution made more than three months in advance, `Negated`. Only `resolution_within_three_months` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and all four resolution conditions.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same six core fields: `seats/aufsichtsrat.json` (Aufsichtsrat, who decides on the resolution) and `seats/vorstandsmitglied.json` (Vorstandsmitglied, the recipient of the loan). `tests/mirror_cases.json` holds ten cases: `Holds`, `Negated` (several failures and single failures), `Silent` (no loan, and a loan not exceeding one monthly salary), and one isolated flip per element from the `Holds` vector (the two trigger flips give `Silent`, the four resolution flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 to 3 are met in the input facts. It does not model how a resolution is passed, the content of the Aufsichtsrat's deliberations, the amount of a monthly salary, the calculation of the three-month period, or the consequences of a grant that does not meet the conditions under Abs. 5.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
