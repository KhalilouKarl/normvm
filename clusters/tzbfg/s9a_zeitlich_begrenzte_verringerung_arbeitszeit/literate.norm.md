# TzBfG § 9a — Zeitlich begrenzte Verringerung der Arbeitszeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tzbfg, § 9a, 15172, 18782, 3bea4321d31330fba7a0dea7ee4d70c85c7ce8b70d881c22fa0def8461b35800) -->
```xml-slice
<Content><P>(1) Ein Arbeitnehmer, dessen Arbeitsverhältnis länger als sechs Monate bestanden hat, kann verlangen, dass seine vertraglich vereinbarte Arbeitszeit für einen im Voraus zu bestimmenden Zeitraum verringert wird. Der begehrte Zeitraum muss mindestens ein Jahr und darf höchstens fünf Jahre betragen. Der Arbeitnehmer hat nur dann einen Anspruch auf zeitlich begrenzte Verringerung der Arbeitszeit, wenn der Arbeitgeber in der Regel mehr als 45 Arbeitnehmer beschäftigt.</P><P>(2) Der Arbeitgeber kann das Verlangen des Arbeitnehmers nach Verringerung der Arbeitszeit ablehnen, soweit betriebliche Gründe entgegenstehen; § 8 Absatz 4 gilt entsprechend. Ein Arbeitgeber, der in der Regel mehr als 45, aber nicht mehr als 200 Arbeitnehmer beschäftigt, kann das Verlangen eines Arbeitnehmers auch ablehnen, wenn zum Zeitpunkt des begehrten Beginns der verringerten Arbeitszeit bei einer Arbeitnehmerzahl von in der Regel <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>mehr als 45 bis 60 bereits mindestens vier,</LA></DD><DT>2.</DT><DD Font="normal"><LA>mehr als 60 bis 75 bereits mindestens fünf,</LA></DD><DT>3.</DT><DD Font="normal"><LA>mehr als 75 bis 90 bereits mindestens sechs,</LA></DD><DT>4.</DT><DD Font="normal"><LA>mehr als 90 bis 105 bereits mindestens sieben,</LA></DD><DT>5.</DT><DD Font="normal"><LA>mehr als 105 bis 120 bereits mindestens acht,</LA></DD><DT>6.</DT><DD Font="normal"><LA>mehr als 120 bis 135 bereits mindestens neun,</LA></DD><DT>7.</DT><DD Font="normal"><LA>mehr als 135 bis 150 bereits mindestens zehn,</LA></DD><DT>8.</DT><DD Font="normal"><LA>mehr als 150 bis 165 bereits mindestens elf,</LA></DD><DT>9.</DT><DD Font="normal"><LA>mehr als 165 bis 180 bereits mindestens zwölf,</LA></DD><DT>10.</DT><DD Font="normal"><LA>mehr als 180 bis 195 bereits mindestens 13,</LA></DD><DT>11.</DT><DD Font="normal"><LA>mehr als 195 bis 200 bereits mindestens 14</LA></DD></DL>andere Arbeitnehmer ihre Arbeitszeit nach Absatz 1 verringert haben.</P><P>(3) Im Übrigen gilt für den Umfang der Verringerung der Arbeitszeit und für die gewünschte Verteilung der Arbeitszeit § 8 Absatz 2 bis 5. Für den begehrten Zeitraum der Verringerung der Arbeitszeit sind § 8 Absatz 2 Satz 1, Absatz 3 Satz 1, Absatz 4 sowie Absatz 5 Satz 1 und 2 entsprechend anzuwenden.</P><P>(4) Während der Dauer der zeitlich begrenzten Verringerung der Arbeitszeit kann der Arbeitnehmer keine weitere Verringerung und keine Verlängerung seiner Arbeitszeit nach diesem Gesetz verlangen; § 9 findet keine Anwendung.</P><P>(5) Ein Arbeitnehmer, der nach einer zeitlich begrenzten Verringerung der Arbeitszeit nach Absatz 1 zu seiner ursprünglichen vertraglich vereinbarten Arbeitszeit zurückgekehrt ist, kann eine erneute Verringerung der Arbeitszeit nach diesem Gesetz frühestens ein Jahr nach der Rückkehr zur ursprünglichen Arbeitszeit verlangen. Für einen erneuten Antrag auf Verringerung der Arbeitszeit nach berechtigter Ablehnung auf Grund entgegenstehender betrieblicher Gründe nach Absatz 2 Satz 1 gilt § 8 Absatz 6 entsprechend. Nach berechtigter Ablehnung auf Grund der Zumutbarkeitsregelung nach Absatz 2 Satz 2 kann der Arbeitnehmer frühestens nach Ablauf von einem Jahr nach der Ablehnung erneut eine Verringerung der Arbeitszeit verlangen.</P><P>(6) Durch Tarifvertrag kann der Rahmen für den Zeitraum der Arbeitszeitverringerung abweichend von Absatz 1 Satz 2 auch zuungunsten des Arbeitnehmers festgelegt werden.</P><P>(7) Bei der Anzahl der Arbeitnehmer nach Absatz 1 Satz 3 und Absatz 2 sind Personen in Berufsbildung nicht zu berücksichtigen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 9a Abs. 1 Satz 1 bis 3** (Verlangen des Arbeitnehmers auf zeitlich begrenzte Verringerung der Arbeitszeit, Mindestdauer des Verlangens, Beschäftigungsdauer und Betriebsgröße als Voraussetzungen des Anspruchs). Out of scope: Abs. 2 (Ablehnung wegen betrieblicher Gründe und Zumutbarkeitsregelung mit der gestuften Arbeitnehmerzahl), Abs. 3 (Umfang und Verteilung), Abs. 4 (Sperre während der Verringerung), Abs. 5 (Wiederholungsantrag), Abs. 6 (Tarifvertrag) and Abs. 7 (Berufsbildung). The legal consequence of Abs. 1 (der Arbeitnehmer hat einen Anspruch auf Verringerung) is not an element; `Holds` means that the consequence applies. The phrase „in der Regel“ is not modelled; the element counts the employees the employer generally employs as one integer.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `verlangen_gestellt` | „Ein Arbeitnehmer … kann verlangen, dass seine vertraglich vereinbarte Arbeitszeit … verringert wird“ | BOOL | `trigger` |
| `arbeitsverhaeltnis_laenger_sechs_monate` | „dessen Arbeitsverhältnis länger als sechs Monate bestanden hat“ | BOOL | condition in `holds` |
| `zeitraum_ein_bis_fuenf_jahre` | „Der begehrte Zeitraum muss mindestens ein Jahr und darf höchstens fünf Jahre betragen“ | BOOL | condition in `holds` |
| `arbeitnehmerzahl_ueber_45` | „wenn der Arbeitgeber in der Regel mehr als 45 Arbeitnehmer beschäftigt“ | ENUM (integer, 0 to 1000) | condition in `holds`: `gt(arbeitnehmerzahl_ueber_45, 45)` |

The period in Abs. 1 Satz 2 is stated in years, so it is a BOOL element and not an integer. The integer element uses the threshold 45 written in Abs. 1 Satz 3. The schema has no count kind; ENUM is used as the integer carrier for this headcount, because the other integer kinds (EUR_CENTS, BPS, DAYS, ISO_DATE) do not fit a number of persons.

## Verdict rule

- **`Silent`:** `verlangen_gestellt` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `arbeitsverhaeltnis_laenger_sechs_monate` and `zeitraum_ein_bis_fuenf_jahre` are true, and `arbeitnehmerzahl_ueber_45` is greater than 45.
- **`Negated`:** the trigger is true, but at least one of the three conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds eight cases: one Holds, three Negated from single-condition flips, one Silent from the trigger flip, the integer boundary at 45 (Negated) and 46 (Holds), and one Silent case with every input false.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case with the employee count at 45 (Negated) and at 46 (Holds).
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/arbeitnehmer.json` (Arbeitnehmer) and `seats/arbeitgeber.json` (Arbeitgeber) map the same four core fields. The period seat question names both bounds („mindestens ein Jahr“ and „höchstens fünf Jahre“). The employee count seat question asks for the number generally employed, which is the input for the threshold 45.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
