# VwGO § 21 — Ausschluss vom Amt des ehrenamtlichen Richters

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 21, 25029, 25889, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Vom Amt des ehrenamtlichen Richters sind ausgeschlossen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Personen, die infolge Richterspruchs die Fähigkeit zur Bekleidung öffentlicher Ämter nicht besitzen oder wegen einer vorsätzlichen Tat zu einer Freiheitsstrafe von mehr als sechs Monaten verurteilt worden sind,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Personen, gegen die Anklage wegen einer Tat erhoben ist, die den Verlust der Fähigkeit zur Bekleidung öffentlicher Ämter zur Folge haben kann,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Personen, die nicht das Wahlrecht zu den gesetzgebenden Körperschaften des Landes besitzen.</LA></DD></DL></P><P>(2) Personen, die in Vermögensverfall geraten sind, sollen nicht zu ehrenamtlichen Richtern berufen werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 21 Abs. 1** (Ausschlussgründe für das Amt des ehrenamtlichen Richters, Nummern 1 bis 3). The exclusion rule of Abs. 1 Satz 1 carries the conditions. Its consequence (`ausgeschlossen`) is not an input element. Out of scope: **Abs. 2** (`Vermögensverfall`, formulated as a soll-Vorschrift, not as an exclusion), and the content of the Abs. 1 Nr. 1 and Nr. 2 terms that the slice does not define (for example `Richterspruch`, `Verlust der Fähigkeit`).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `candidate_for_honorary_judge` (trigger) | BOOL | `Vom Amt des ehrenamtlichen Richters` | `candidateForHonoraryJudge` |
| `lacks_capacity_by_judgment` | BOOL | `Personen, die infolge Richterspruchs die Fähigkeit zur Bekleidung öffentlicher Ämter nicht besitzen` (Nr. 1, first alternative) | `lacksCapacityByJudgment` |
| `intentional_sentence_over_six_months` | BOOL | `wegen einer vorsätzlichen Tat zu einer Freiheitsstrafe von mehr als sechs Monaten verurteilt worden sind` (Nr. 1, second alternative) | `intentionalSentenceOverSixMonths` |
| `indicted_for_office_loss_offence` | BOOL | `Personen, gegen die Anklage wegen einer Tat erhoben ist, die den Verlust der Fähigkeit zur Bekleidung öffentlicher Ämter zur Folge haben kann` (Nr. 2) | `indictedForOfficeLossOffence` |
| `lacks_state_voting_right` | BOOL | `Personen, die nicht das Wahlrecht zu den gesetzgebenden Körperschaften des Landes besitzen` (Nr. 3) | `lacksStateVotingRight` |

Kind decisions:

- The six-month threshold of Nr. 1 is stated in months. Under the project rule for periods in months, it is modelled as the BOOL element `intentional_sentence_over_six_months` (the condition "mehr als sechs Monate Freiheitsstrafe, wegen einer vorsätzlichen Tat"), not as an integer. No integer element is used, so no number is invented.
- Nr. 1 has two alternatives joined by `oder`. They are modelled as two separate BOOL elements, one per alternative, because each alternative is a distinct statutory fact.
- No element is an integer: the slice states no amount, day count or rate.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of the four exclusion grounds holds (`holds` = `all` of the trigger and `any` of the four grounds). The consequence, exclusion from the office, applies.
- **`Negated`:** the trigger holds but none of the four grounds holds. The exclusion of Abs. 1 is not established on these facts.
- **`Silent`:** the trigger fails. The person is not to be considered for the office, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS21`):

- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same person with only the first alternative of Nr. 1 present, `Holds`, versus the same person with no ground present, `Negated`. Only `lacksCapacityByJudgment` differs.
- `holds_requires_trigger_and_ground`: `Holds` forces the trigger and at least one of the four grounds.
- `silent_requires_no_candidate`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/vorschlagende_stelle.json` (vorschlagende Stelle) and `seats/kandidat.json` (Kandidatin oder Kandidat). Every statutory alternative (Nr. 1 first and second alternative, Nr. 2, Nr. 3) has its own seat question.

`tests/mirror_cases.json` holds eight cases: one `Holds` case per exclusion ground (each with only that ground present), a `Holds` case with all grounds present, a `Negated` case with the trigger and no ground, two `Silent` cases (no trigger, and the trigger flipped from a `Holds` vector). The four single-ground `Holds` vectors each flip to the same `Negated` vector when their ground is removed, so that one isolated-flip case covers all four grounds; it is emitted once so that no input vector repeats under two ids.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, whether a conviction or an indictment is final or pending, how the Nr. 1 terms `Richterspruch` and `Verlust der Fähigkeit` are construed, or the procedure for appointing or excluding honorary judges.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
