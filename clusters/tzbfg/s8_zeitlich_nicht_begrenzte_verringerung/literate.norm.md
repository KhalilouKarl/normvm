# TzBfG § 8 — Zeitlich nicht begrenzte Verringerung der Arbeitszeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tzbfg, § 8, 10402, 13460, 3bea4321d31330fba7a0dea7ee4d70c85c7ce8b70d881c22fa0def8461b35800) -->
```xml-slice
<Content><P>(1) Ein Arbeitnehmer, dessen Arbeitsverhältnis länger als sechs Monate bestanden hat, kann verlangen, dass seine vertraglich vereinbarte Arbeitszeit verringert wird.</P><P>(2) Der Arbeitnehmer muss die Verringerung seiner Arbeitszeit und den Umfang der Verringerung spätestens drei Monate vor deren Beginn in Textform geltend machen. Er soll dabei die gewünschte Verteilung der Arbeitszeit angeben.</P><P>(3) Der Arbeitgeber hat mit dem Arbeitnehmer die gewünschte Verringerung der Arbeitszeit mit dem Ziel zu erörtern, zu einer Vereinbarung zu gelangen. Er hat mit dem Arbeitnehmer Einvernehmen über die von ihm festzulegende Verteilung der Arbeitszeit zu erzielen.</P><P>(4) Der Arbeitgeber hat der Verringerung der Arbeitszeit zuzustimmen und ihre Verteilung entsprechend den Wünschen des Arbeitnehmers festzulegen, soweit betriebliche Gründe nicht entgegenstehen. Ein betrieblicher Grund liegt insbesondere vor, wenn die Verringerung der Arbeitszeit die Organisation, den Arbeitsablauf oder die Sicherheit im Betrieb wesentlich beeinträchtigt oder unverhältnismäßige Kosten verursacht. Die Ablehnungsgründe können durch Tarifvertrag festgelegt werden. Im Geltungsbereich eines solchen Tarifvertrages können nicht tarifgebundene Arbeitgeber und Arbeitnehmer die Anwendung der tariflichen Regelungen über die Ablehnungsgründe vereinbaren.</P><P>(5) Die Entscheidung über die Verringerung der Arbeitszeit und ihre Verteilung hat der Arbeitgeber dem Arbeitnehmer spätestens einen Monat vor dem gewünschten Beginn der Verringerung in Textform mitzuteilen. Haben sich Arbeitgeber und Arbeitnehmer nicht nach Absatz 3 Satz 1 über die Verringerung der Arbeitszeit geeinigt und hat der Arbeitgeber die Arbeitszeitverringerung nicht spätestens einen Monat vor deren gewünschtem Beginn in Textform abgelehnt, verringert sich die Arbeitszeit in dem vom Arbeitnehmer gewünschten Umfang. Haben Arbeitgeber und Arbeitnehmer über die Verteilung der Arbeitszeit kein Einvernehmen nach Absatz 3 Satz 2 erzielt und hat der Arbeitgeber nicht spätestens einen Monat vor dem gewünschten Beginn der Arbeitszeitverringerung die gewünschte Verteilung der Arbeitszeit in Textform abgelehnt, gilt die Verteilung der Arbeitszeit entsprechend den Wünschen des Arbeitnehmers als festgelegt. Der Arbeitgeber kann die nach Satz 3 oder Absatz 3 Satz 2 festgelegte Verteilung der Arbeitszeit wieder ändern, wenn das betriebliche Interesse daran das Interesse des Arbeitnehmers an der Beibehaltung erheblich überwiegt und der Arbeitgeber die Änderung spätestens einen Monat vorher angekündigt hat.</P><P>(6) Der Arbeitnehmer kann eine erneute Verringerung der Arbeitszeit frühestens nach Ablauf von zwei Jahren verlangen, nachdem der Arbeitgeber einer Verringerung zugestimmt oder sie berechtigt abgelehnt hat.</P><P>(7) Für den Anspruch auf Verringerung der Arbeitszeit gilt die Voraussetzung, dass der Arbeitgeber, unabhängig von der Anzahl der Personen in Berufsbildung, in der Regel mehr als 15 Arbeitnehmer beschäftigt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 8 Abs. 4 Satz 1 und 2 TzBfG** (Zustimmungspflicht des Arbeitgebers, soweit betriebliche Gründe nicht entgegenstehen, und Beispiele für betriebliche Gründe). Abs. 1, 2, 3, 5, 6 und 7 sowie Abs. 4 Satz 3 und 4 (Tarifvertrag) sind außerhalb dieses Clusters.

| Element id | Kind | Statutory words (Abs. 4) | Role |
|---|---|---|---|
| `wunsch_verringerung` | BOOL | „entsprechend den Wünschen des Arbeitnehmers“ und „der Verringerung der Arbeitszeit“ (Satz 1) | trigger |
| `beeintraechtigung_betrieb` | BOOL | „die Verringerung der Arbeitszeit die Organisation, den Arbeitsablauf oder die Sicherheit im Betrieb wesentlich beeinträchtigt“ (Satz 2, erste Alternative) | betrieblicher Grund (a) |
| `unverhaeltnismaessige_kosten` | BOOL | „unverhältnismäßige Kosten verursacht“ (Satz 2, zweite Alternative) | betrieblicher Grund (b) |

Each element is a condition only. The legal consequence ("hat ... zuzustimmen") is not an input; it is the `Holds` verdict.

The statutory list in Satz 2 is introduced by „insbesondere“. The two elements above model the listed alternatives only. Further operational grounds that are not in the list are not modelled.

No integer element is used: the modelled subsection states no number.

## Verdict rule

- **Trigger:** `wunsch_verringerung`. If it is false, the verdict is **Silent** (Abs. 4 is not engaged).
- **Holds:** `wunsch_verringerung` and not (`beeintraechtigung_betrieb` or `unverhaeltnismaessige_kosten`). The employer consent applies.
- **Negated:** trigger true and at least one operational ground (`beeintraechtigung_betrieb` or `unverhaeltnismaessige_kosten`) is true.

In `manifest.json` the holds expression is `all[wunsch_verringerung, not(any[beeintraechtigung_betrieb, unverhaeltnismaessige_kosten])]`.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: Holds (`wunsch` true, no ground) versus Negated (`beeintraechtigung_betrieb` flipped to true), differing in that one element.
- `boundary_witness_costs`: Holds versus Negated by flipping `unverhaeltnismaessige_kosten` only.
- `holds_requires_all_elements` and `silent_requires_no_request` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six fixtures: Holds, two Negated boundary cases (one per operational ground), Silent by flipping the trigger from Holds, a Negated case with both grounds, and a Silent case with grounds present but no request.

## Opposing Seats

`seats/arbeitnehmer.json` (employee, requests the reduction) and `seats/arbeitgeber.json` (employer, decides on consent). Both map the three core fields, and the operational-ground questions cover every statutory alternative (Organisation, Arbeitsablauf, Sicherheit im Betrieb, unverhältnismäßige Kosten).

## Scope and Context

- Abs. 1 (entitlement, employment longer than six months), Abs. 2 (Textform three months before), Abs. 3 (Erörterung), Abs. 5 (one-month deadlines), Abs. 6 (two-year repeat period) and Abs. 7 (more than 15 employees) are not modelled. The entitlement in Abs. 1 is used only through the words of Abs. 4 Satz 1.
- Abs. 4 Satz 3 and 4 (Tarifvertrag and agreed refusal grounds) are not modelled.
- Abs. 4 Satz 2 uses „insbesondere“. The cluster does not decide whether other operational grounds exist.

## Contested Doctrine (*Streitstand*)

The reading of „betrieblicher Grund“ in Abs. 4 Satz 2 (in particular the scope of „insbesondere“) is not decided here. No fork is recorded in `registers/forks.json` because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
