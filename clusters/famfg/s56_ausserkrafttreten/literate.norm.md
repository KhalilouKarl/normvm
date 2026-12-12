# FamFG § 56 — Außerkrafttreten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 56, 185187, 186340, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Die einstweilige Anordnung tritt, sofern nicht das Gericht einen früheren Zeitpunkt bestimmt hat, bei Wirksamwerden einer anderweitigen Regelung außer Kraft. Ist dies eine Endentscheidung in einer Familienstreitsache, ist deren Rechtskraft maßgebend, soweit nicht die Wirksamkeit zu einem späteren Zeitpunkt eintritt.</P><P>(2) Die einstweilige Anordnung tritt in Verfahren, die nur auf Antrag eingeleitet werden, auch dann außer Kraft, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>der Antrag in der Hauptsache zurückgenommen wird,</LA></DD><DT>2.</DT><DD Font="normal"><LA>der Antrag in der Hauptsache rechtskräftig abgewiesen ist,</LA></DD><DT>3.</DT><DD Font="normal"><LA>die Hauptsache übereinstimmend für erledigt erklärt wird oder</LA></DD><DT>4.</DT><DD Font="normal"><LA>die Erledigung der Hauptsache anderweitig eingetreten ist.</LA></DD></DL></P><P>(3) Auf Antrag hat das Gericht, das in der einstweiligen Anordnungssache im ersten Rechtszug zuletzt entschieden hat, die in den Absätzen 1 und 2 genannte Wirkung durch Beschluss auszusprechen. Gegen den Beschluss findet die Beschwerde statt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 56 Abs. 2 Satz 1** (Außerkrafttreten der einstweiligen Anordnung in Verfahren, die nur auf Antrag eingeleitet werden). The rule is the sentence `Die einstweilige Anordnung tritt in Verfahren, die nur auf Antrag eingeleitet werden, auch dann außer Kraft, wenn` followed by the four alternatives Nr. 1 to Nr. 4.

Out of scope: Abs. 1 (automatic end on a different regulation, including the court's earlier date and the Rechtskraft rule for Endentscheidungen in Familienstreitsachen), Abs. 3 (the application-based decision by the court that declares the effect and the Beschwerde against it). The Abs. 1 exception `sofern nicht das Gericht einen früheren Zeitpunkt bestimmt hat` and the timing rules concern when the effect occurs, not whether it occurs, and are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `application_based_proceedings` (trigger) | BOOL | `in Verfahren, die nur auf Antrag eingeleitet werden` | `applicationBasedProceedings` |
| `application_withdrawn` | BOOL | `der Antrag in der Hauptsache zurückgenommen wird` (Nr. 1) | `applicationWithdrawn` |
| `application_final_dismissal` | BOOL | `der Antrag in der Hauptsache rechtskräftig abgewiesen ist` (Nr. 2) | `applicationFinalDismissal` |
| `main_matter_jointly_settled` | BOOL | `die Hauptsache übereinstimmend für erledigt erklärt wird` (Nr. 3) | `mainMatterJointlySettled` |
| `main_matter_settled_otherwise` | BOOL | `die Erledigung der Hauptsache anderweitig eingetreten ist` (Nr. 4) | `mainMatterSettledOtherwise` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`tritt ... außer Kraft`) is not an input element. The four alternatives are modelled as separate elements because the text lists them as separate facts joined by `oder` in Nr. 3 and as a list in Nr. 1 to Nr. 4; the rule requires at least one of them.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `application_withdrawn`, `application_final_dismissal`, `main_matter_jointly_settled`, `main_matter_settled_otherwise` holds (`holds` = `all` of the trigger and `any` of the four alternatives).
- **`Negated`:** the trigger holds but none of the four alternatives holds.
- **`Silent`:** the trigger fails. The proceedings are not initiated only upon application, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS56`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: application-based proceedings with no alternative, `Negated`, versus the same proceedings with the application withdrawn (Nr. 1), `Holds`. Only `application_withdrawn` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). Each seat asks about the trigger and about each of the four alternatives. `tests/mirror_cases.json` holds eight cases: four single-alternative `Holds` vectors (one per alternative, which are the isolated flips of the `Negated` vector for each alternative), a `Holds` vector with all alternatives, a `Negated` vector with no alternative, a `Silent` vector with nothing set, and the trigger flip of one `Holds` vector (`Silent`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts. It does not model whether a proceeding is in fact application-based, how a settlement or withdrawal is established, the timing of the effect under Abs. 1 or the court decision under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
