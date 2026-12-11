# BetrAVG § 3 — Abfindung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betravg, § 3, 23447, 25966, d9fb83aae0b3890ebf65389e93256b9632363e9ef0a57dfec8b838f6d3078df5) -->
```xml-slice
<Content><P>(1) Unverfallbare Anwartschaften im Falle der Beendigung des Arbeitsverhältnisses und laufende Leistungen dürfen nur unter den Voraussetzungen der folgenden Absätze abgefunden werden.</P><P>(2) Der Arbeitgeber kann eine Anwartschaft ohne Zustimmung des Arbeitnehmers abfinden, wenn der Monatsbetrag der aus der Anwartschaft resultierenden laufenden Leistung bei Erreichen der vorgesehenen Altersgrenze 1,5 vom Hundert, bei Kapitalleistungen 18 Zehntel der monatlichen Bezugsgröße nach § 18 des Vierten Buches Sozialgesetzbuch nicht übersteigen würde. Dies gilt entsprechend für die Abfindung einer laufenden Leistung. Die Abfindung einer Anwartschaft bedarf der Zustimmung des Arbeitnehmers, wenn dieser nach Beendigung des Arbeitsverhältnisses ein neues Arbeitsverhältnis in einem anderen Mitgliedstaat der Europäischen Union begründet und dies innerhalb von drei Monaten nach Beendigung des Arbeitsverhältnisses seinem ehemaligen Arbeitgeber mitteilt. Die Abfindung ist unzulässig, wenn der Arbeitnehmer von seinem Recht auf Übertragung der Anwartschaft Gebrauch macht.</P><P>(2a) Der Arbeitgeber kann eine Anwartschaft mit Zustimmung des Arbeitnehmers abfinden, wenn der Monatsbetrag der aus der Anwartschaft resultierenden laufenden Leistung bei Erreichen der vorgesehenen Altersgrenze 2 vom Hundert, bei Kapitalleistungen 24 Zehntel der monatlichen Bezugsgröße nach § 18 des Vierten Buches Sozialgesetzbuch nicht übersteigen würde und der Abfindungsbetrag vom Arbeitgeber unmittelbar zur Zahlung von Beiträgen zur gesetzlichen Rentenversicherung verwendet wird.</P><P>(3) Die Anwartschaft ist auf Verlangen des Arbeitnehmers abzufinden, wenn die Beiträge zur gesetzlichen Rentenversicherung erstattet worden sind.</P><P>(4) Der Teil der Anwartschaft, der während eines Insolvenzverfahrens erdient worden ist, kann ohne Zustimmung des Arbeitnehmers abgefunden werden, wenn die Betriebstätigkeit vollständig eingestellt und das Unternehmen liquidiert wird.</P><P>(5) Für die Berechnung des Abfindungsbetrages gilt § 4 Abs. 5 entsprechend.</P><P>(6) Die Abfindung ist gesondert auszuweisen und einmalig zu zahlen.</P><P>(7) Mit der Genehmigung des Beschlusses zur Auflösung einer Pensionskasse nach § 199 Absatz 2 Satz 1 des Versicherungsaufsichtsgesetzes und der Auszahlung des gebildeten Kapitals an den Versorgungsberechtigten gilt die Anwartschaft oder laufende Leistung in dem Umfang, wie sie von der Pensionskasse durchgeführt worden ist, als abgefunden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 3 Abs. 2a Satz 1** (Abfindung einer Anwartschaft mit Zustimmung des Arbeitnehmers). Its operative sentence is `Der Arbeitgeber kann eine Anwartschaft mit Zustimmung des Arbeitnehmers abfinden, wenn der Monatsbetrag ... nicht übersteigen würde und der Abfindungsbetrag vom Arbeitgeber unmittelbar zur Zahlung von Beiträgen zur gesetzlichen Rentenversicherung verwendet wird.`

Out of scope: Abs. 1, Abs. 2 (abfinden ohne Zustimmung, including its second sentence on the EU transfer and the Übertragungsrecht), Abs. 3, Abs. 4, Abs. 5 (cross-reference to § 4 Abs. 5), Abs. 6 and Abs. 7 (Pensionskasse).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `consent_given` (trigger) | BOOL | `mit Zustimmung des Arbeitnehmers` (Abs. 2a Satz 1) | `consentGiven` |
| `monthly_benefit_within_limit` | BOOL | `der Monatsbetrag der aus der Anwartschaft resultierenden laufenden Leistung bei Erreichen der vorgesehenen Altersgrenze 2 vom Hundert, bei Kapitalleistungen 24 Zehntel der monatlichen Bezugsgröße nach § 18 des Vierten Buches Sozialgesetzbuch nicht übersteigen würde` | `monthlyBenefitWithinLimit` |
| `proceeds_to_contributions` | BOOL | `der Abfindungsbetrag vom Arbeitgeber unmittelbar zur Zahlung von Beiträgen zur gesetzlichen Rentenversicherung verwendet wird` | `proceedsToContributions` |

Notes on the mapping:
- The consequence (`kann ... abfinden`) is not an input element. `Holds` means that the consequence applies.
- The subject (`der Arbeitgeber`) and the object of the settlement (`eine Anwartschaft`) are not elements.
- `monthly_benefit_within_limit` is one BOOL element covering both statutory alternatives: the 2 vom Hundert limit for the laufende Leistung and the 24 Zehntel der monatlichen Bezugsgröße limit for Kapitalleistungen. The slice gives neither the monthly amount nor the Bezugsgröße as a number, so no integer element is used.

## Verdict rule

- **`Holds`:** `consent_given` holds, `monthly_benefit_within_limit` holds and `proceeds_to_contributions` holds (`holds` = `all` of the three elements).
- **`Negated`:** `consent_given` holds but at least one of the two further conditions fails.
- **`Silent`:** `consent_given` fails. Abs. 2a is not engaged (the settlement is not made with consent).

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.BetravgS3`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same settlement with all conditions met, `Holds`, versus the same settlement with `monthly_benefit_within_limit` failing, `Negated`. Only that element differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_no_consent`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/arbeitgeber.json` (Arbeitgeber) and `seats/arbeitnehmer.json` (Arbeitnehmer). Both seats ask about both statutory alternatives of `monthly_benefit_within_limit`. `tests/mirror_cases.json` holds six cases: `Holds`; `Negated` with two failures; `Silent` (no consent, all false); `Silent` with the trigger alone flipped; and one isolated flip per further element from the `Holds` vector (`monthly_benefit_within_limit` false and `proceeds_to_contributions` false, both `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2a Satz 1 are met in the input facts. It does not compute the monthly amount, the Bezugsgröße or the settlement amount, and it does not model the Abs. 2 rules for settlement without consent, the Abs. 3 claim to settlement, or the Abs. 4 insolvency rule.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
