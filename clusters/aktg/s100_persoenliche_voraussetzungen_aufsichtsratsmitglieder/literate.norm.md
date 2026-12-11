# AktG § 100 — Persönliche Voraussetzungen für Aufsichtsratsmitglieder

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 100, 206575, 209457, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Mitglied des Aufsichtsrats kann nur eine natürliche, unbeschränkt geschäftsfähige Person sein. Ein Betreuter, der bei der Besorgung seiner Vermögensangelegenheiten ganz oder teilweise einem Einwilligungsvorbehalt (§ 1825 des Bürgerlichen Gesetzbuchs) unterliegt, kann nicht Mitglied des Aufsichtsrats sein.</P><P>(2) Mitglied des Aufsichtsrats kann nicht sein, wer <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bereits in zehn Handelsgesellschaften, die gesetzlich einen Aufsichtsrat zu bilden haben, Aufsichtsratsmitglied ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">gesetzlicher Vertreter eines von der Gesellschaft abhängigen Unternehmens ist,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">gesetzlicher Vertreter einer anderen Kapitalgesellschaft ist, deren Aufsichtsrat ein Vorstandsmitglied der Gesellschaft angehört, oder</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">in den letzten zwei Jahren Vorstandsmitglied derselben börsennotierten Gesellschaft war, es sei denn, seine Wahl erfolgt auf Vorschlag von Aktionären, die mehr als 25 Prozent der Stimmrechte an der Gesellschaft halten.</LA></DD></DL>Auf die Höchstzahl nach Satz 1 Nr. 1 sind bis zu fünf Aufsichtsratssitze nicht anzurechnen, die ein gesetzlicher Vertreter (beim Einzelkaufmann der Inhaber) des herrschenden Unternehmens eines Konzerns in zum Konzern gehörenden Handelsgesellschaften, die gesetzlich einen Aufsichtsrat zu bilden haben, inne hat. Auf die Höchstzahl nach Satz 1 Nr. 1 sind Aufsichtsratsämter im Sinne der Nummer 1 doppelt anzurechnen, für die das Mitglied zum Vorsitzenden gewählt worden ist.</P><P>(3) Die anderen persönlichen Voraussetzungen der Aufsichtsratsmitglieder der Arbeitnehmer sowie der weiteren Mitglieder bestimmen sich nach dem Mitbestimmungsgesetz, dem Montan-Mitbestimmungsgesetz, dem Mitbestimmungsergänzungsgesetz, dem Drittelbeteiligungsgesetz, dem Gesetz über die Mitbestimmung der Arbeitnehmer bei einer grenzüberschreitenden Verschmelzung und dem Gesetz über die Mitbestimmung der Arbeitnehmer bei grenzüberschreitendem Formwechsel und grenzüberschreitender Spaltung.</P><P>(4) Die Satzung kann persönliche Voraussetzungen nur für Aufsichtsratsmitglieder fordern, die von der Hauptversammlung ohne Bindung an Wahlvorschläge gewählt oder auf Grund der Satzung in den Aufsichtsrat entsandt werden.</P><P>(5) Bei Gesellschaften, die Unternehmen von öffentlichem Interesse nach § 316a Satz 2 des Handelsgesetzbuchs sind, muss mindestens ein Mitglied des Aufsichtsrats über Sachverstand auf dem Gebiet Rechnungslegung und mindestens ein weiteres Mitglied des Aufsichtsrats über Sachverstand auf dem Gebiet Abschlussprüfung verfügen; die Mitglieder müssen in ihrer Gesamtheit mit dem Sektor, in dem die Gesellschaft tätig ist, vertraut sein.</P></Content>
```

## Tatbestand → elements

## Tatbestand → elements

Modelled subsection: **§ 100 Abs. 2 Satz 1** (Ausschlussgründe für die Bestellung zum Aufsichtsratsmitglied). Its Nr. 1 to Nr. 4 form the rule (`Mitglied des Aufsichtsrats kann nicht sein, wer` ...). Nr. 4 contains the exception `es sei denn, seine Wahl erfolgt auf Vorschlag von Aktionären, die mehr als 25 Prozent der Stimmrechte an der Gesellschaft halten`. The Satz 2 rules on counting seats (`bis zu fünf Aufsichtsratssitze nicht anzurechnen`, `doppelt anzurechnen`) modify the count of Nr. 1 and are out of scope.

Out of scope: Abs. 1 (natürliche, unbeschränkt geschäftsfähige Person; Einwilligungsvorbehalt), Abs. 3 (other personal requirements under the co-determination acts), Abs. 4 (Satzung), Abs. 5 (Sachverstand for public-interest entities). The counting rules of Satz 2 are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `aufsichtsrat_candidate` (trigger) | BOOL | `Mitglied des Aufsichtsrats` (the person is to be appointed; presupposed by Abs. 2) | `candidate` |
| `ten_supervisory_boards` | BOOL | `bereits in zehn Handelsgesellschaften, die gesetzlich einen Aufsichtsrat zu bilden haben, Aufsichtsratsmitglied ist` (Nr. 1) | `tenBoards` |
| `dependent_company_legal_representative` | BOOL | `gesetzlicher Vertreter eines von der Gesellschaft abhängigen Unternehmens ist` (Nr. 2) | `depRep` |
| `capital_company_rep_with_management_on_board` | BOOL | `gesetzlicher Vertreter einer anderen Kapitalgesellschaft ist, deren Aufsichtsrat ein Vorstandsmitglied der Gesellschaft angehört` (Nr. 3) | `capRep` |
| `former_management_listed_company_two_years` | BOOL | `in den letzten zwei Jahren Vorstandsmitglied derselben börsennotierten Gesellschaft war` (Nr. 4) | `formerListed` |
| `elected_on_proposal_over_25_percent` | BOOL | `es sei denn, seine Wahl erfolgt auf Vorschlag von Aktionären, die mehr als 25 Prozent der Stimmrechte an der Gesellschaft halten` (exception in Nr. 4) | `electedOnProposal` |

The numeric threshold `zehn` in Nr. 1 is not an integer element: the schema offers no count kind (only EUR_CENTS, BPS, DAYS, ISO_DATE, ENUM), so the threshold is recorded as the Boolean `ten_supervisory_boards` (the person has reached the ten-company condition as written). The consequence (`kann nicht sein`) is not an input element. `Holds` means that the disqualification of Abs. 2 Satz 1 applies.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of the disqualifications applies: `ten_supervisory_boards`, or `dependent_company_legal_representative`, or `capital_company_rep_with_management_on_board`, or `former_management_listed_company_two_years` together with the absence of `elected_on_proposal_over_25_percent`. (`holds` = `all` of the trigger and `any` of the four alternatives, with `not` on the exception inside the fourth.)
- **`Negated`:** the trigger holds but no disqualification applies, or only the Nr. 4 condition applies and the exception is present.
- **`Silent`:** the trigger fails. The person is not to be appointed to the Aufsichtsrat, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS100`):
- `silent_witness`, `negated_witness`, `holds_witness`, `multi_holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same appointment with only the Nr. 4 condition, `Holds`, versus the same appointment with the Nr. 4 exception present, `Negated`. Only `elected_on_proposal_over_25_percent` differs.
- `holds_requires_disqualifier`: `Holds` forces the trigger and at least one disqualification (Nr. 4 counted only without the exception).
- `silent_requires_no_candidate`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same six core fields: `seats/bewerber.json` (Bewerberin / Bewerber) and `seats/gesellschaft.json` (die Gesellschaft). `tests/mirror_cases.json` holds eight cases: four `Holds` cases (one per disqualification alternative), `Negated` without any disqualification, `Negated` with the Nr. 4 exception, and two `Silent` cases. Isolated flips: the trigger flip from the Nr. 1 case gives `Silent` (C7); the exception flip from the Nr. 4 case gives `Negated` (C6); the removal of the single disqualification from the Nr. 1, Nr. 2, Nr. 3 and Nr. 4 cases gives the same all-false `Negated` vector (C5), which is therefore not repeated under another id.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts. It does not model how the facts are established, the counting rules of Satz 2, the other requirements of Abs. 1, Abs. 3 and Abs. 5, or the effects of a disqualification on an appointment.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

