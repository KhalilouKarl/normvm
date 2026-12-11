# AktG § 10 — Aktien und Zwischenscheine

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 10, 36609, 39072, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Aktien lauten auf Namen. Sie können auf den Inhaber lauten, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Gesellschaft börsennotiert ist oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Anspruch auf Einzelverbriefung ausgeschlossen ist und die Sammelurkunde bei einer der folgenden Stellen hinterlegt wird: <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">einer Wertpapiersammelbank im Sinne des § 1 Absatz 3 Satz 1 des Depotgesetzes,</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">einem zugelassenen Zentralverwahrer oder einem anerkannten Drittland-Zentralverwahrer gemäß der Verordnung (EU) Nr. 909/2014 des Europäischen Parlaments und des Rates vom 23. Juli 2014 zur Verbesserung der Wertpapierlieferungen und -abrechnungen in der Europäischen Union und über Zentralverwahrer sowie zur Änderung der Richtlinien 98/26/EG und 2014/65/EU und der Verordnung (EU) Nr. 236/2012 (ABl. L 257 vom 28.8.2014, S. 1) oder</LA></DD><DT>c)</DT><DD Font="normal"><LA Size="normal">einem sonstigen ausländischen Verwahrer, der die Voraussetzungen des § 5 Absatz 4 Satz 1 des Depotgesetzes erfüllt, oder</LA></DD></DL></LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Verbriefung ausgeschlossen ist und die Aktie in einem zentralen Wertpapierregister gemäß § 12 des Gesetzes über elektronische Wertpapiere eingetragen wird.</LA></DD></DL>Solange im Fall des Satzes 2 Nummer 2 die Sammelurkunde nicht hinterlegt ist, ist § 67 entsprechend anzuwenden.</P><P>(2) Die Aktien müssen auf Namen lauten, wenn sie vor der vollen Leistung des Ausgabebetrags ausgegeben werden. Der Betrag der Teilleistungen ist in der Aktie anzugeben.</P><P>(3) Zwischenscheine müssen auf Namen lauten.</P><P>(4) Zwischenscheine auf den Inhaber sind nichtig. Für den Schaden aus der Ausgabe sind die Ausgeber den Inhabern als Gesamtschuldner verantwortlich.</P><P>(5) In der Satzung kann der Anspruch des Aktionärs auf Verbriefung seines Anteils ausgeschlossen oder eingeschränkt werden.</P><P>(6) In der Satzung ist die Verbriefung für solche Aktien auszuschließen, die als elektronische Aktien in einem elektronischen Wertpapierregister eingetragen werden. Die Eintragung in ein Kryptowertpapierregister gemäß § 16 des Gesetzes über elektronische Wertpapiere ist nur zulässig, wenn dies in der Satzung ausdrücklich zugelassen ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 10 Abs. 1 Satz 2** (Aktien auf den Inhaber, Nummern 1 bis 3). The sentence `Sie können auf den Inhaber lauten, wenn` carries the conditions; the three numbered alternatives are modelled as the Boolean elements below.

Out of scope: Abs. 1 Satz 1 (`Die Aktien lauten auf Namen.` as default form), Abs. 1 Satz 3 (`Solange im Fall des Satzes 2 Nummer 2 die Sammelurkunde nicht hinterlegt ist, ist § 67 entsprechend anzuwenden.`, a legal consequence and cross-reference), and Abs. 2 to 6 (other rules on Namensaktien, Zwischenscheine and electronic shares).

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `bearer_form_chosen` (trigger) | BOOL | `Sie können auf den Inhaber lauten` (the bearer form is the subject of the rule) | trigger |
| `listed_company` | BOOL | `die Gesellschaft börsennotiert ist` (Nr. 1) | alternative 1 |
| `certificate_claim_excluded` | BOOL | `der Anspruch auf Einzelverbriefung ausgeschlossen ist` (Nr. 2, first part) | alternative 2, condition A |
| `collective_certificate_deposited` | BOOL | `die Sammelurkunde bei einer der folgenden Stellen hinterlegt wird` with `a)` to `c)` (Nr. 2, second part) | alternative 2, condition B |
| `securitisation_excluded` | BOOL | `die Verbriefung ausgeschlossen ist` (Nr. 3, first part) | alternative 3, condition A |
| `registered_in_central_register` | BOOL | `die Aktie in einem zentralen Wertpapierregister gemäß § 12 des Gesetzes über elektronische Wertpapiere eingetragen wird` (Nr. 3, second part) | alternative 3, condition B |

The alternatives a) to c) of Nr. 2 are kept together in `collective_certificate_deposited` as one fact (the Sammelurkunde is deposited with one of the listed places). The consequence `können auf den Inhaber lauten` is not an input element. `Holds` means that the bearer form is permitted under Satz 2.

No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** the trigger holds and at least one alternative is met: `listed_company`, or (`certificate_claim_excluded` and `collective_certificate_deposited`), or (`securitisation_excluded` and `registered_in_central_register`).
- **`Negated`:** the trigger holds but no alternative is fully met.
- **`Silent`:** the trigger fails. The bearer form is not chosen, so Satz 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS10`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Nr. 2 alternative with deposit present (`Holds`) versus the same facts without the deposit (`Negated`). Only `collective_certificate_deposited` differs.
- `holds_requires_alternative`: `Holds` forces the trigger and at least one complete alternative.
- `silent_requires_no_trigger`: `Silent` is reached only when the bearer form is not chosen.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same six core fields: `seats/ausgebende_gesellschaft.json` (issuing company) and `seats/aktionaer.json` (shareholder). Both seat questions for the deposit element list all three alternatives a) to c). `tests/mirror_cases.json` holds eleven cases: `Holds` for each of the three alternatives, `Silent` without the bearer form, `Negated` for partial alternatives, and one isolated flip per element from the Holds vector of the alternative it belongs to (trigger flip gives `Silent`, the others give `Negated`).

## Scope and limits

The verdict states only whether the conditions of § 10 Abs. 1 Satz 2 are met by the input facts. It does not model the issuing decision, the form of the certificate itself, the consequence under Satz 3 (§ 67), or the rules of Abs. 2 to 6.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
