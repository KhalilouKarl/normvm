# ZPO § 566 — Sprungrevision

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 566, 672179, 675202, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Gegen die im ersten Rechtszug erlassenen Endurteile, die ohne Zulassung der Berufung unterliegen, findet auf Antrag unter Übergehung der Berufungsinstanz unmittelbar die Revision (Sprungrevision) statt, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Gegner in die Übergehung der Berufungsinstanz einwilligt und</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">das Revisionsgericht die Sprungrevision zulässt.</LA></DD> </DL>Der Antrag auf Zulassung der Sprungrevision sowie die Erklärung der Einwilligung gelten als Verzicht auf das Rechtsmittel der Berufung.</P><P>(2) Die Zulassung ist durch Einreichung eines Schriftsatzes (Zulassungsschrift) bei dem Revisionsgericht zu beantragen. Die §§ 548 bis 550 gelten entsprechend. In dem Antrag müssen die Voraussetzungen für die Zulassung der Sprungrevision (Absatz 4) dargelegt werden. Die schriftliche Erklärung der Einwilligung des Antragsgegners ist dem Zulassungsantrag beizufügen; sie kann auch von dem Prozessbevollmächtigten des ersten Rechtszuges oder, wenn der Rechtsstreit im ersten Rechtszug nicht als Anwaltsprozess zu führen gewesen ist, zu Protokoll der Geschäftsstelle abgegeben werden.</P><P>(3) Der Antrag auf Zulassung der Sprungrevision hemmt die Rechtskraft des Urteils. § 719 Abs. 2 und 3 ist entsprechend anzuwenden. Die Geschäftsstelle des Revisionsgerichts hat, nachdem der Antrag eingereicht ist, unverzüglich von der Geschäftsstelle des Gerichts des ersten Rechtszuges die Prozessakten einzufordern.</P><P>(4) Die Sprungrevision ist nur zuzulassen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Rechtssache grundsätzliche Bedeutung hat oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Fortbildung des Rechts oder die Sicherung einer einheitlichen Rechtsprechung eine Entscheidung des Revisionsgerichts erfordert.</LA></DD> </DL>Die Sprungrevision kann nicht auf einen Mangel des Verfahrens gestützt werden.</P><P>(5) Das Revisionsgericht entscheidet über den Antrag auf Zulassung der Sprungrevision durch Beschluss. Der Beschluss ist den Parteien zuzustellen.</P><P>(6) Wird der Antrag auf Zulassung der Revision abgelehnt, so wird das Urteil rechtskräftig.</P><P>(7) Wird die Revision zugelassen, so wird das Verfahren als Revisionsverfahren fortgesetzt. In diesem Fall gilt der form- und fristgerechte Antrag auf Zulassung als Einlegung der Revision. Mit der Zustellung der Entscheidung beginnt die Revisionsbegründungsfrist.</P><P>(8) Das weitere Verfahren bestimmt sich nach den für die Revision geltenden Bestimmungen. § 563 ist mit der Maßgabe anzuwenden, dass die Zurückverweisung an das erstinstanzliche Gericht erfolgt. Wird gegen die nachfolgende Entscheidung des erstinstanzlichen Gerichts Berufung eingelegt, so hat das Berufungsgericht die rechtliche Beurteilung, die der Aufhebung durch das Revisionsgericht zugrunde gelegt ist, auch seiner Entscheidung zugrunde zu legen.</P></Content>
```

## Tatbestand → elements

Modelled sentence: **§ 566 Abs. 1 Satz 1** (Sprungrevision unmittelbar gegen ein im ersten Rechtszug erlassenes Endurteil, das ohne Zulassung der Berufung unterliegt). The text of Abs. 1 is the only sentence modelled. The remaining subsections are out of scope: Abs. 2 (form of the Zulassungsschrift), Abs. 3 (Rechtskraft and Prozessakten), Abs. 4 (grounds for admission and the bar on procedural defects), Abs. 5 (decision by Beschluss), Abs. 6 and 7 (effects of refusal or admission), and Abs. 8 (further procedure).

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `first_instance_judgment_without_leave` | BOOL | `Gegen die im ersten Rechtszug erlassenen Endurteile, die ohne Zulassung der Berufung unterliegen` | trigger |
| `application_filed` | BOOL | `findet auf Antrag` | condition (Abs. 1 Satz 1) |
| `opponent_consents` | BOOL | `der Gegner in die Übergehung der Berufungsinstanz einwilligt` (Nr. 1) | condition (Abs. 1 Satz 1 Nr. 1) |
| `revision_court_admits` | BOOL | `das Revisionsgericht die Sprungrevision zulässt` (Nr. 2) | condition (Abs. 1 Satz 1 Nr. 2) |

The consequence (`findet ... unmittelbar die Revision (Sprungrevision) statt`) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met for the judgment. No element is an integer: the slice states no amount, period or count for this sentence.

The Abs. 1 Satz 1 text states the trigger as a description of the judgment type. The trigger is false when the judgment is one that requires leave of appeal (or is not a first-instance Endurteil), and then the norm is not engaged (`Silent`).

Abs. 1 Satz 2 (`Der Antrag auf Zulassung der Sprungrevision sowie die Erklärung der Einwilligung gelten als Verzicht auf das Rechtsmittel der Berufung.`) is a consequence sentence and is not modelled.

## Verdict rule

- **`Holds`:** the trigger holds and `application_filed`, `opponent_consents` and `revision_court_admits` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three conditions fails.
- **`Silent`:** the trigger fails. The judgment is not a first-instance Endurteil appealable without leave, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS566`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same judgment with all conditions met, `Holds`, versus the same judgment without the opponent's consent, `Negated`. Only `opponent_consents` differs.
- `holds_requires_all_elements`: `Holds` forces every element to hold.
- `silent_requires_no_judgment`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/revisionsklaeger.json` (Revisionskläger, the party seeking the direct revision) and `seats/revisionsbeklagter.json` (Revisionsbeklagter, the opposing party whose consent is required under Nr. 1). `tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (multiple failures), `Silent` (judgment absent, all false), one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the three conditions give `Negated`), and one further `Negated` case with two conditions failing.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model whether a judgment is in fact an Endurteil, whether a Zulassung of the Berufung exists, the admission criteria of Abs. 4, the form and time limits of Abs. 2, or the effects of Abs. 6 and 7.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
