# BEEG § 16 — Inanspruchnahme der Elternzeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(beeg, § 16, 72762, 76451, 4b4f14b75f9b03433133aa4fc348f1ae753aeb5f92c3fbc44a8b8c857f2bad55) -->
```xml-slice
<Content><P>(1) Wer Elternzeit beanspruchen will, muss sie <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">für den Zeitraum bis zum vollendeten dritten Lebensjahr des Kindes spätestens sieben Wochen und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">für den Zeitraum zwischen dem dritten Geburtstag und dem vollendeten achten Lebensjahr des Kindes spätestens 13 Wochen</LA></DD></DL>vor Beginn der Elternzeit in Textform vom Arbeitgeber verlangen. Verlangt die Arbeitnehmerin oder der Arbeitnehmer Elternzeit nach Satz 1 Nummer 1, muss sie oder er gleichzeitig erklären, für welche Zeiten innerhalb von zwei Jahren Elternzeit genommen werden soll. Bei dringenden Gründen ist ausnahmsweise eine angemessene kürzere Frist möglich. Nimmt die Mutter die Elternzeit im Anschluss an die Mutterschutzfrist, wird die Zeit der Mutterschutzfrist nach § 3 Absatz 2 und 3 des Mutterschutzgesetzes auf den Zeitraum nach Satz 2 angerechnet. Nimmt die Mutter die Elternzeit im Anschluss an einen auf die Mutterschutzfrist folgenden Erholungsurlaub, werden die Zeit der Mutterschutzfrist nach § 3 Absatz 2 und 3 des Mutterschutzgesetzes und die Zeit des Erholungsurlaubs auf den Zweijahreszeitraum nach Satz 2 angerechnet. Jeder Elternteil kann seine Elternzeit auf drei Zeitabschnitte verteilen; eine Verteilung auf weitere Zeitabschnitte ist nur mit der Zustimmung des Arbeitgebers möglich. Der Arbeitgeber kann die Inanspruchnahme eines dritten Abschnitts einer Elternzeit innerhalb von acht Wochen nach Zugang des Antrags aus dringenden betrieblichen Gründen ablehnen, wenn dieser Abschnitt im Zeitraum zwischen dem dritten Geburtstag und dem vollendeten achten Lebensjahr des Kindes liegen soll. Der Arbeitgeber hat dem Arbeitnehmer oder der Arbeitnehmerin die Elternzeit zu bescheinigen. Bei einem Arbeitgeberwechsel ist bei der Anmeldung der Elternzeit auf Verlangen des neuen Arbeitgebers eine Bescheinigung des früheren Arbeitgebers über bereits genommene Elternzeit durch die Arbeitnehmerin oder den Arbeitnehmer vorzulegen.</P><P>(2) Können Arbeitnehmerinnen aus einem von ihnen nicht zu vertretenden Grund eine sich unmittelbar an die Mutterschutzfrist des § 3 Absatz 2 und 3 des Mutterschutzgesetzes anschließende Elternzeit nicht rechtzeitig verlangen, können sie dies innerhalb einer Woche nach Wegfall des Grundes nachholen.</P><P>(3) Die Elternzeit kann vorzeitig beendet oder im Rahmen des § 15 Absatz 2 verlängert werden, wenn der Arbeitgeber zustimmt. Die vorzeitige Beendigung wegen der Geburt eines weiteren Kindes oder in Fällen besonderer Härte, insbesondere bei Eintritt einer schweren Krankheit, Schwerbehinderung oder Tod eines Elternteils oder eines Kindes der berechtigten Person oder bei erheblich gefährdeter wirtschaftlicher Existenz der Eltern nach Inanspruchnahme der Elternzeit, kann der Arbeitgeber unbeschadet von Satz 3 nur innerhalb von vier Wochen aus dringenden betrieblichen Gründen schriftlich ablehnen. Die Elternzeit kann zur Inanspruchnahme der Schutzfristen des § 3 des Mutterschutzgesetzes auch ohne Zustimmung des Arbeitgebers vorzeitig beendet werden; in diesen Fällen soll die Arbeitnehmerin dem Arbeitgeber die Beendigung der Elternzeit rechtzeitig mitteilen. Eine Verlängerung der Elternzeit kann verlangt werden, wenn ein vorgesehener Wechsel der Anspruchsberechtigten aus einem wichtigen Grund nicht erfolgen kann.</P><P>(4) Stirbt das Kind während der Elternzeit, endet diese spätestens drei Wochen nach dem Tod des Kindes.</P><P>(5) Eine Änderung in der Anspruchsberechtigung hat der Arbeitnehmer oder die Arbeitnehmerin dem Arbeitgeber unverzüglich mitzuteilen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 16 Abs. 1 Satz 1** (Verlangen der Elternzeit vom Arbeitgeber in Textform vor Beginn der Elternzeit). The other sentences of Abs. 1 (Satz 2 two-year allocation, Satz 4 Mutterschutz crediting, Satz 6 three-section distribution, Satz 7 employer refusal of a third section) and Abs. 2 to Abs. 5 are out of scope. The exception for "dringende Gründe" (shorter period, Satz 3) is out of scope and is not modelled. The words "Wer Elternzeit beanspruchen will" are the subject of the sentence and are not an element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `request_to_employer` (trigger) | BOOL | `vom Arbeitgeber verlangen` | `requestToEmployer` |
| `request_in_textform` | BOOL | `in Textform` | `requestInTextform` |
| `request_in_time` | BOOL | `spätestens sieben Wochen und` / `spätestens 13 Wochen`, `vor Beginn der Elternzeit` (Satz 1 Nummer 1 or Nummer 2) | `requestInTime` |

No element is an integer. The slice states the periods in weeks (7 and 13), but a period in weeks is modelled as a BOOL ("fristgerecht") because the two alternatives apply to two different child-age periods and no day count is given in the text. The consequence (`muss ... verlangen`) is not an input element. `Holds` means that the demand meets the conditions of Satz 1.

## Verdict rule

- **`Holds`:** the trigger holds, `request_in_textform` holds and `request_in_time` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the demand is not in text form or not in time.
- **`Silent`:** the trigger fails. No demand for Elternzeit is made to the employer, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.BeegS16`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same demand in text form, once in time (`Holds`) and once late (`Negated`). Only `request_in_time` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_demand`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/arbeitnehmer.json` (Arbeitnehmerin oder Arbeitnehmer) and `seats/arbeitgeber.json` (Arbeitgeber). The timeliness question covers both statutory alternatives (Nummer 1: seven weeks for the period up to the completed third year of life; Nummer 2: 13 weeks for the period between the third birthday and the completed eighth year). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (one failure, and two failures), `Silent` (with and without the other conditions), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the others give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Satz 1 are met in the input facts. It does not decide which Nummer applies to a given period, whether the Textform requirement is satisfied under other provisions, whether a shorter period for urgent reasons applies, or the employer's consequences under other paragraphs.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
