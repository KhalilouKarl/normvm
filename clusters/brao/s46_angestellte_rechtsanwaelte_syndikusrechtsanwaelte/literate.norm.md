# BRAO § 46 — Angestellte Rechtsanwälte und Syndikusrechtsanwälte

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(brao, § 46, 122983, 126438, 4ca7a0c28059d4293ca26492e2d5a30c53a4c683e7cd63cfff00144826796cf1) -->
```xml-slice
<Content><P>(1) Rechtsanwälte dürfen ihren Beruf als Angestellte solcher Arbeitgeber ausüben, die als Rechtsanwälte, Patentanwälte oder rechts- oder patentanwaltliche Berufsausübungsgesellschaften tätig sind.</P><P>(2) Angestellte anderer als der in Absatz 1 genannten Personen oder Gesellschaften üben ihren Beruf als Rechtsanwalt aus, sofern sie im Rahmen ihres Arbeitsverhältnisses für ihren Arbeitgeber anwaltlich tätig sind (Syndikusrechtsanwälte). Der Syndikusrechtsanwalt bedarf zur Ausübung seiner Tätigkeit nach Satz 1 der Zulassung zur Rechtsanwaltschaft nach § 46a.</P><P>(3) Eine anwaltliche Tätigkeit im Sinne des Absatzes 2 Satz 1 liegt vor, wenn das Arbeitsverhältnis durch folgende fachlich unabhängig und eigenverantwortlich auszuübende Tätigkeiten sowie durch folgende Merkmale geprägt ist: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Prüfung von Rechtsfragen, einschließlich der Aufklärung des Sachverhalts, sowie das Erarbeiten und Bewerten von Lösungsmöglichkeiten,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Erteilung von Rechtsrat,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Ausrichtung der Tätigkeit auf die Gestaltung von Rechtsverhältnissen, insbesondere durch das selbständige Führen von Verhandlungen, oder auf die Verwirklichung von Rechten und</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die Befugnis, nach außen verantwortlich aufzutreten.</LA></DD></DL></P><P>(4) Eine fachlich unabhängige Tätigkeit im Sinne des Absatzes 3 übt nicht aus, wer sich an Weisungen zu halten hat, die eine eigenständige Analyse der Rechtslage und eine einzelfallorientierte Rechtsberatung ausschließen. Die fachliche Unabhängigkeit der Berufsausübung des Syndikusrechtsanwalts ist vertraglich und tatsächlich zu gewährleisten.</P><P>(5) Die Befugnis des Syndikusrechtsanwalts zur Beratung und Vertretung beschränkt sich auf die Rechtsangelegenheiten des Arbeitgebers. Diese umfassen auch <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Rechtsangelegenheiten innerhalb verbundener Unternehmen im Sinne des § 15 des Aktiengesetzes,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">erlaubte Rechtsdienstleistungen des Arbeitgebers gegenüber seinen Mitgliedern, sofern es sich bei dem Arbeitgeber um eine Vereinigung oder Gewerkschaft nach § 7 des Rechtsdienstleistungsgesetzes oder nach § 8 Absatz 1 Nummer 2 des Rechtsdienstleistungsgesetzes handelt, und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">erlaubte Rechtsdienstleistungen des Arbeitgebers gegenüber Dritten, sofern es sich bei dem Arbeitgeber um einen Angehörigen der in § 59c Absatz 1 Satz 1 Nummer 1 bis 3 genannten sozietätsfähigen Berufe oder um eine Berufsausübungsgesellschaft solcher Berufe handelt.</LA></DD></DL></P><P>(6) Ist ein Arbeitgeber, der nicht den in § 59c Absatz 1 Satz 1 Nummer 1 bis 3 genannten Berufen angehört, zur Erbringung von Rechtsdienstleistungen berechtigt, können diese auch durch den Syndikusrechtsanwalt erbracht werden. Der Syndikusrechtsanwalt muss in diesen Fällen darauf hinweisen, dass er keine anwaltliche Beratung im Sinne des § 3 erbringt und ihm kein Zeugnisverweigerungsrecht nach § 53 der Strafprozessordnung zukommt. Die Erbringung von Rechtsdienstleistungen nach Satz 1 ist keine anwaltliche Tätigkeit im Sinne des Absatzes 2 Satz 1.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 46 Abs. 3 Satz 1** (the statement when an *anwaltliche Tätigkeit im Sinne des Absatzes 2 Satz 1* is present). Abs. 1, Abs. 2 Satz 2, Abs. 4 Satz 2, Abs. 5 and Abs. 6 are out of scope for this cluster. Abs. 2 Satz 1 and Abs. 4 Satz 1 enter only as referents of elements E1 and E6.

| Element id | Kind | Statutory words (slice) | Abs./Nr. |
|---|---|---|---|
| `im_arbeitsverhaeltnis` (trigger) | BOOL | „im Rahmen ihres Arbeitsverhältnisses für ihren Arbeitgeber anwaltlich tätig" | Abs. 2 Satz 1 |
| `pruefung_rechtsfragen` | BOOL | „die Prüfung von Rechtsfragen, einschließlich der Aufklärung des Sachverhalts, sowie das Erarbeiten und Bewerten von Lösungsmöglichkeiten" | Abs. 3 Nr. 1 |
| `erteilung_rechtsrat` | BOOL | „die Erteilung von Rechtsrat" | Abs. 3 Nr. 2 |
| `gestaltung_oder_rechtsverwirklichung` | BOOL | „die Ausrichtung der Tätigkeit auf die Gestaltung von Rechtsverhältnissen, insbesondere durch das selbständige Führen von Verhandlungen, oder auf die Verwirklichung von Rechten" | Abs. 3 Nr. 3 |
| `befugnis_nach_aussen` | BOOL | „die Befugnis, nach außen verantwortlich aufzutreten" | Abs. 3 Nr. 4 |
| `fachlich_unabhaengig` | BOOL | „fachlich unabhängig und eigenverantwortlich auszuübende Tätigkeiten"; negative condition: Weisungen, „die eine eigenständige Analyse der Rechtslage und eine einzelfallorientierte Rechtsberatung ausschließen" | Abs. 3 Satz 1 and Abs. 4 Satz 1 |

No element uses an integer kind. The slice states no number, day count, amount or rate, so no threshold is modelled.

## Verdict rule

- **`Silent`:** `im_arbeitsverhaeltnis` is false (trigger). The norm is not engaged.
- **`Holds`:** `im_arbeitsverhaeltnis` is true and all six elements are true (`holds.all`).
- **`Negated`:** `im_arbeitsverhaeltnis` is true and at least one of E2 to E6 is false.

Reading of the slice: the list items in Abs. 3 Nr. 1 to 4 are read cumulatively, following the `sowie` before Nr. 1 and the `und` before Nr. 4. The alternative „oder" in Nr. 3 is kept inside one element, so the element covers both the shaping of legal relationships and the enforcement of rights.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: 6 of 6 conditions (`Holds`) versus 5 of 6 with the independence condition removed (`Negated`), the count falling by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_employment` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

- `seats/arbeitgeber.json` (employer view) and `seats/syndikusrechtsanwalt.json` (employee view) map the same six core fields. Each seat question covers every statutory alternative of its element, including „oder" in Nr. 3.

## Scope and limits

- Only the Abs. 3 Satz 1 conditions are modelled. Whether the employer is a permitted Arbeitgeber under Abs. 1 or Abs. 2 Satz 2 is not an input.
- The Zulassung requirement of § 46a and the Abs. 4 Satz 2 contractual and factual guarantee are not inputs.
- The consequence sentence of Abs. 3 is not modelled as an element. `Holds` means that the condition set of Abs. 3 Satz 1 is met.

## Contested doctrine (*Streitstand*)

No split was recorded for this subsection. `registers/forks.json` is outside this cluster's target directory and was not edited.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
