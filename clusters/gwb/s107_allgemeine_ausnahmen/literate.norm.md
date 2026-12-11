# GWB § 107 — Allgemeine Ausnahmen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(gwb, § 107, 455901, 459636, c197e700268b91dbe191816de80c48f706e419856015be92454aeae6f29fa4cb) -->
```xml-slice
<Content><P>(1) Dieser Teil ist nicht anzuwenden auf die Vergabe von öffentlichen Aufträgen und Konzessionen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">zu Schiedsgerichts- und Schlichtungsdienstleistungen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">für den Erwerb, die Miete oder die Pacht von Grundstücken, vorhandenen Gebäuden oder anderem unbeweglichem Vermögen sowie Rechten daran, ungeachtet ihrer Finanzierung,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">zu Arbeitsverträgen,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">zu Dienstleistungen des Katastrophenschutzes, des Zivilschutzes und der Gefahrenabwehr, die von gemeinnützigen Organisationen oder Vereinigungen erbracht werden und die unter die Referenznummern des Common Procurement Vocabulary 75250000-3, 75251000-0, 75251100-1, 75251110-4, 75251120-7, 75252000-7, 75222000-8, 98113100-9 und 85143000-3 mit Ausnahme des Einsatzes von Krankenwagen zur Patientenbeförderung fallen; gemeinnützige Organisationen oder Vereinigungen im Sinne dieser Nummer sind insbesondere die Hilfsorganisationen, die nach Bundes- oder Landesrecht als Zivil- und Katastrophenschutzorganisationen anerkannt sind.</LA></DD></DL></P><P>(2) Dieser Teil ist ferner nicht auf öffentliche Aufträge und Konzessionen anzuwenden, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei denen die Anwendung dieses Teils den Auftraggeber dazu zwingen würde, im Zusammenhang mit dem Vergabeverfahren oder der Auftragsausführung Auskünfte zu erteilen, deren Preisgabe seiner Ansicht nach wesentlichen Sicherheitsinteressen der Bundesrepublik Deutschland im Sinne des Artikels 346 Absatz 1 Buchstabe a des Vertrags über die Arbeitsweise der Europäischen Union widerspricht, oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die dem Anwendungsbereich des Artikels 346 Absatz 1 Buchstabe b des Vertrags über die Arbeitsweise der Europäischen Union unterliegen.</LA></DD></DL>Wesentliche Sicherheitsinteressen im Sinne des Artikels 346 Absatz 1 des Vertrags über die Arbeitsweise der Europäischen Union können insbesondere berührt sein, wenn der öffentliche Auftrag oder die Konzession verteidigungsindustrielle Schlüsseltechnologien betrifft. Ferner können im Fall des Satzes 1 Nummer 1 wesentliche Sicherheitsinteressen im Sinne des Artikels 346 Absatz 1 Buchstabe a des Vertrags über die Arbeitsweise der Europäischen Union insbesondere berührt sein, wenn der öffentliche Auftrag oder die Konzession <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">sicherheitsindustrielle Schlüsseltechnologien betreffen oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Leistungen betreffen, die <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">für den Grenzschutz, die Bekämpfung des Terrorismus oder der organisierten Kriminalität, für Zwecke nachrichtendienstlicher Tätigkeiten oder für verdeckte Tätigkeiten der Polizei, des Zolls oder der Sicherheitskräfte bestimmt sind,</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">Verschlüsselung betreffen,</LA></DD><DT>c)</DT><DD Font="normal"><LA Size="normal">die Schaffung militärisch nutzbarer Infrastruktur betreffen oder</LA></DD><DT>d)</DT><DD Font="normal"><LA Size="normal">Aspekte der Cybersicherheit oder digitalen Souveränität betreffen</LA></DD></DL>und soweit in den Fällen der Buchstaben a bis c ein besonders hohes Maß an Vertraulichkeit und in den Fällen des Buchstabens d ein besonders hohes Maß an Vertraulichkeit, Datenverfügbarkeit oder Integrität von Daten oder Systemen erforderlich ist.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 107 Abs. 1 Nr. 4** (Dienstleistungen des Katastrophenschutzes). The Abs. 1 lead-in (`Dieser Teil ist nicht anzuwenden auf die Vergabe von öffentlichen Aufträgen und Konzessionen`) is the trigger. Out of scope: Abs. 1 Nr. 1 to 3, all of Abs. 2 (Sicherheitsinteressen, Art. 346 AEUV) including its explanatory sentences. Each is a separate rule and is not modelled here.

| Element id | Kind | Statutory words in the slice | Role |
|---|---|---|---|
| `public_contract_or_concession` | BOOL | „Vergabe von öffentlichen Aufträgen und Konzessionen" (Abs. 1 Eingangssatz) | trigger (E1) |
| `civil_protection_service` | BOOL | „Dienstleistungen des Katastrophenschutzes, des Zivilschutzes und der Gefahrenabwehr" (Nr. 4) | condition (E2) |
| `nonprofit_provider` | BOOL | „die von gemeinnützigen Organisationen oder Vereinigungen erbracht werden" (Nr. 4) | condition (E3) |
| `cpv_listed` | BOOL | „die unter die Referenznummern des Common Procurement Vocabulary … fallen" (Nr. 4) | condition (E4) |
| `ambulance_patient_transport` | BOOL | „mit Ausnahme des Einsatzes von Krankenwagen zur Patientenbeförderung" (Nr. 4) | carve-out (E5) |

All five elements are qualitative. The slice states no number, period or amount for this item, so no integer element is declared.

## Verdict rule

- **`Silent`:** E1 fails. No public contract or concession is awarded, so Abs. 1 Nr. 4 is not engaged.
- **`Holds`:** E1 holds, E2, E3 and E4 hold, and E5 does not hold. The consequence in the slice (`ist nicht anzuwenden`) applies to the award.
- **`Negated`:** E1 holds, but E2 or E3 or E4 fails, or E5 holds.

Manifest form: `trigger = public_contract_or_concession`; `holds = all[public_contract_or_concession, civil_protection_service, nonprofit_provider, cpv_listed, not ambulance_patient_transport]`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no public contract (all five facts false).
- `holds_witness`: E1 to E4 true, E5 false.
- `negated_witness`: the same contract with E5 true (ambulance patient transport).
- `boundary_witness`: the two inputs differ only in E5 (`{ factsHolds with ambulancePatientTransport := true } = factsAmbulance`), and the verdict moves from `Holds` to `Negated`.
- `holds_requires_all_elements`: a general lemma that `Holds` forces E1 to E4 and the absence of E5.

`export.lean`: `evalVerdict` restated in manifest element order, with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/auftraggeber.json` (contracting authority) and `seats/bieter.json` (bidder) both map the five core fields one-to-one. Each question covers every alternative of its element: the three service types of E2 (Katastrophenschutz, Zivilschutz, Gefahrenabwehr), both non-profit forms of E3 (gemeinnützige Organisationen oder Vereinigungen), and both public-procurement objects of E1 (Aufträge und Konzessionen).

## Mirror cases and boundaries

`tests/mirror_cases.json` holds seven vectors. C1 is the Holds vector. C2 to C5 flip exactly one of E2 to E5 from it (E5 is flipped to true, the carve-out). C6 flips the trigger E1, giving Silent. C7 is a public contract with none of the Nr. 4 conditions, giving Negated.

## Scope and limits

- Not modelled: Abs. 1 Nr. 1 to 3, Abs. 2, and the CPV reference numbers themselves (only the fact that the service falls under the listed numbers is an input).
- The Nr. 4 text names the non-profit forms in a further sentence („gemeinnützige Organisationen oder Vereinigungen im Sinne dieser Nummer sind insbesondere die Hilfsorganisationen …"). That clarification is not an input.
- The slice lists the three service types with „und". The element treats them as one condition (the service belongs to the listed fields), and the seats ask about the three fields together. This reading is not checked against the commentary.
- The verdict answers only whether the Nr. 4 carve-out condition set is met. It does not decide whether any other part of GWB applies to the contract.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
