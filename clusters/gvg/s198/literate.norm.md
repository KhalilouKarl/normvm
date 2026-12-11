# GVG § 198 — Entschädigung wegen unangemessener Verfahrensdauer (Absatz 1)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(gvg, § 198, 243110, 246610, 6ed9ac0d8f2a9950ae97841504cb1f69a6cb503ff7118690a781d7a35f174e38) -->
```xml-slice
<Content><P>(1) Wer infolge unangemessener Dauer eines Gerichtsverfahrens als Verfahrensbeteiligter einen Nachteil erleidet, wird angemessen entschädigt. Die Angemessenheit der Verfahrensdauer richtet sich nach den Umständen des Einzelfalles, insbesondere nach der Schwierigkeit und Bedeutung des Verfahrens und nach dem Verhalten der Verfahrensbeteiligten und Dritter.</P><P>(2) Ein Nachteil, der nicht Vermögensnachteil ist, wird vermutet, wenn ein Gerichtsverfahren unangemessen lange gedauert hat. Hierfür kann Entschädigung nur beansprucht werden, soweit nicht nach den Umständen des Einzelfalles Wiedergutmachung auf andere Weise gemäß Absatz 4 ausreichend ist. Die Entschädigung gemäß Satz 2 beträgt 1 200 Euro für jedes Jahr der Verzögerung. Ist der Betrag gemäß Satz 3 nach den Umständen des Einzelfalles unbillig, kann das Gericht einen höheren oder niedrigeren Betrag festsetzen.</P><P>(3) Entschädigung erhält ein Verfahrensbeteiligter nur, wenn er bei dem mit der Sache befassten Gericht die Dauer des Verfahrens gerügt hat (Verzögerungsrüge). Die Verzögerungsrüge kann erst erhoben werden, wenn Anlass zur Besorgnis besteht, dass das Verfahren nicht in einer angemessenen Zeit abgeschlossen wird; eine Wiederholung der Verzögerungsrüge ist frühestens nach sechs Monaten möglich, außer wenn ausnahmsweise eine kürzere Frist geboten ist. Kommt es für die Verfahrensförderung auf Umstände an, die noch nicht in das Verfahren eingeführt worden sind, muss die Rüge hierauf hinweisen. Anderenfalls werden sie von dem Gericht, das über die Entschädigung zu entscheiden hat (Entschädigungsgericht), bei der Bestimmung der angemessenen Verfahrensdauer nicht berücksichtigt. Verzögert sich das Verfahren bei einem anderen Gericht weiter, bedarf es einer erneuten Verzögerungsrüge.</P><P>(4) Wiedergutmachung auf andere Weise ist insbesondere möglich durch die Feststellung des Entschädigungsgerichts, dass die Verfahrensdauer unangemessen war. Die Feststellung setzt keinen Antrag voraus. Sie kann in schwerwiegenden Fällen neben der Entschädigung ausgesprochen werden; ebenso kann sie ausgesprochen werden, wenn eine oder mehrere Voraussetzungen des Absatzes 3 nicht erfüllt sind.</P><P>(5) Eine Klage zur Durchsetzung eines Anspruchs nach Absatz 1 kann frühestens sechs Monate nach Erhebung der Verzögerungsrüge erhoben werden. Die Klage muss spätestens sechs Monate nach Eintritt der Rechtskraft der Entscheidung, die das Verfahren beendet, oder einer anderen Erledigung des Verfahrens erhoben werden. Bis zur rechtskräftigen Entscheidung über die Klage ist der Anspruch nicht übertragbar.</P><P>(6) Im Sinne dieser Vorschrift ist <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>ein Gerichtsverfahren jedes Verfahren von der Einleitung bis zum rechtskräftigen Abschluss einschließlich eines Verfahrens auf Gewährung vorläufigen Rechtsschutzes und zur Bewilligung von Prozess- oder Verfahrenskostenhilfe; ausgenommen ist das Insolvenzverfahren nach dessen Eröffnung; im eröffneten Insolvenzverfahren gilt die Herbeiführung einer Entscheidung als Gerichtsverfahren;</LA></DD><DT>2.</DT><DD Font="normal"><LA>ein Verfahrensbeteiligter jede Partei und jeder Beteiligte eines Gerichtsverfahrens mit Ausnahme der Verfassungsorgane, der Träger öffentlicher Verwaltung und sonstiger öffentlicher Stellen, soweit diese nicht in Wahrnehmung eines Selbstverwaltungsrechts an einem Verfahren beteiligt sind.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 198 Abs. 1 Satz 1** (Entschädigung wegen unangemessener Verfahrensdauer). The other subsections are out of scope: Abs. 2 (Vermutung, Betragshöhe), Abs. 3 (Verzögerungsrüge), Abs. 4 (Wiedergutmachung auf andere Weise), Abs. 5 (Klagefrist, Übertragbarkeit). Abs. 6 is used only to fix the meaning of the words in E1 and E2.

| Element | Slice words (verbatim) | Kind | Lean field |
|---|---|---|---|
| `court_proceeding` (E1, trigger) | `ein Gerichtsverfahren` (Abs. 6 Nr. 1) | BOOL | `courtProceeding` |
| `procedure_participant` (E2) | `als Verfahrensbeteiligter` (Abs. 1); `ein Verfahrensbeteiligter` (Abs. 6 Nr. 2) | BOOL | `procedureParticipant` |
| `unreasonable_duration` (E3) | `infolge unangemessener Dauer eines Gerichtsverfahrens` (Abs. 1) | BOOL | `unreasonableDuration` |
| `disadvantage_from_duration` (E4) | `einen Nachteil erleidet` (Abs. 1), with the causal link `infolge` | BOOL | `disadvantageFromDuration` |

The consequence `wird angemessen entschädigt` is not an input. `Holds` means that the consequence applies.

No element is numeric. Abs. 1 states no amount, period or count. The amount in Abs. 2 (`1 200 Euro`) and the periods in Abs. 3 and Abs. 5 are outside the modelled subsection, so no integer kind is used.

## Verdict rule

- **`Silent`:** E1 fails. No court proceeding is present, so § 198 Abs. 1 is not engaged.
- **`Holds`:** E1 to E4 all hold.
- **`Negated`:** E1 holds and at least one of E2 to E4 fails.

Lean: `NormVM.Clusters.GvgS198.Export.evalVerdict` takes the four Booleans in element order. `core.lean` defines `section198Verdict` on the `Section198Facts` structure.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 3 of 4 conditions (no disadvantage, `Negated`) versus 4 of 4 (`Holds`), with the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_proceeding` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and test cases

`seats/klaeger.json` (procedure participant) and `seats/beklagter.json` (opposing party, the state) map the same four core fields. The question for E1 covers each alternative of Abs. 6 Nr. 1 (proceeding from initiation to final conclusion, interim legal protection, legal aid for costs, the insolvency exclusion and its exception). The question for E2 covers both `Partei` and `Beteiligter`, and the exclusions for public bodies.

`tests/mirror_cases.json` holds seven cases: `Holds` (C1), `Silent` (C2, C6), `Negated` (C3, C4, C5, C7). Each single-element flip of the `Holds` vector is included: trigger flip (C6, Silent), E2 flip (C4), E3 flip (C5), E4 flip (C3).

## Scope and limits

- E3 (`unreasonable_duration`) is a Boolean input. The case-by-case test for an unangemessen duration is not decided here.
- E4 is a Boolean input. Whether a disadvantage is non-pecuniary (Abs. 2) is not decided here.
- Abs. 4 (other forms of reparation) and Abs. 3 (Verzögerungsrüge as a precondition) are not modelled.
- Quoted text is the verbatim slice above. No commentary from books or court decisions is included.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
