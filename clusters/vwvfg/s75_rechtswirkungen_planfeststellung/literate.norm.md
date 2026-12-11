# VwVfG § 75 — Rechtswirkungen der Planfeststellung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 75, 189078, 192277, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Durch die Planfeststellung wird die Zulässigkeit des Vorhabens einschließlich der notwendigen Folgemaßnahmen an anderen Anlagen im Hinblick auf alle von ihm berührten öffentlichen Belange festgestellt. Neben der Planfeststellung sind andere behördliche Entscheidungen, insbesondere öffentlich-rechtliche Genehmigungen, Verleihungen, Erlaubnisse, Bewilligungen, Zustimmungen und Planfeststellungen, nicht erforderlich. Durch die Planfeststellung werden alle öffentlich-rechtlichen Beziehungen zwischen dem Träger des Vorhabens und den durch den Plan Betroffenen rechtsgestaltend geregelt.</P><P>(2) Mängel bei der Abwägung der von dem Vorhaben berührten öffentlichen und privaten Belange sind nur erheblich, wenn sie offensichtlich und auf das Abwägungsergebnis von Einfluss gewesen sind. Erhebliche Mängel bei der Abwägung oder eine Verletzung von Verfahrens- oder Formvorschriften führen nur dann zur Aufhebung des Planfeststellungsbeschlusses oder der Plangenehmigung, wenn sie nicht durch Planergänzung oder durch ein ergänzendes Verfahren behoben werden können. Die §§ 45 und 46 bleiben unberührt.</P><P>(3) Wird eine Planergänzung oder ein ergänzendes Verfahren nach Absatz 2 erforderlich und unverzüglich betrieben, bleibt die Durchführung des Vorhabens zulässig, soweit es von der Planergänzung oder dem Ergebnis des ergänzenden Verfahrens offensichtlich nicht berührt ist.</P><P>(4) Ist der Planfeststellungsbeschluss unanfechtbar geworden, so sind Ansprüche auf Unterlassung des Vorhabens, auf Beseitigung oder Änderung der Anlagen oder auf Unterlassung ihrer Benutzung ausgeschlossen. Treten nicht voraussehbare Wirkungen des Vorhabens oder der dem festgestellten Plan entsprechenden Anlagen auf das Recht eines anderen erst nach Unanfechtbarkeit des Plans auf, so kann der Betroffene Vorkehrungen oder die Errichtung und Unterhaltung von Anlagen verlangen, welche die nachteiligen Wirkungen ausschließen. Sie sind dem Träger des Vorhabens durch Beschluss der Planfeststellungsbehörde aufzuerlegen. Sind solche Vorkehrungen oder Anlagen untunlich oder mit dem Vorhaben unvereinbar, so richtet sich der Anspruch auf angemessene Entschädigung in Geld. Werden Vorkehrungen oder Anlagen im Sinne des Satzes 2 notwendig, weil nach Abschluss des Planfeststellungsverfahrens auf einem benachbarten Grundstück Veränderungen eingetreten sind, so hat die hierdurch entstehenden Kosten der Eigentümer des benachbarten Grundstücks zu tragen, es sei denn, dass die Veränderungen durch natürliche Ereignisse oder höhere Gewalt verursacht worden sind; Satz 4 ist nicht anzuwenden.</P><P>(5) Anträge, mit denen Ansprüche auf Herstellung von Einrichtungen oder auf angemessene Entschädigung nach Absatz 4 Satz 2 und 4 geltend gemacht werden, sind an die Planfeststellungsbehörde zu richten; sie sind nur innerhalb von drei Jahren nach dem Zeitpunkt zulässig, zu dem der Betroffene von den nachteiligen Wirkungen des dem unanfechtbar festgestellten Plan entsprechenden Vorhabens oder der Anlage Kenntnis erhalten hat. Sie sind ausgeschlossen, wenn nach Herstellung des dem Plan entsprechenden Zustands 30 Jahre verstrichen sind.</P></Content>
```

## Modelled subsection

This cluster models **§ 75 Abs. 5 Satz 1 und 2** only. Abs. 5 sets the admissibility conditions for applications under Abs. 4 Satz 2 and 4 (claims for facilities or compensation). Abs. 1 to 4 are out of scope and are not modelled.

## Tatbestand → elements

| Element | Kind | Role | Statutory words (verbatim slice) |
|---|---|---|---|
| `claim_filed` | BOOL | trigger (E1) | "Anträge, mit denen Ansprüche auf Herstellung von Einrichtungen oder auf angemessene Entschädigung nach Absatz 4 Satz 2 und 4 geltend gemacht werden" |
| `addressed_to_authority` | BOOL | required (E2) | "sind an die Planfeststellungsbehörde zu richten" |
| `within_three_years` | BOOL | required (E3) | "sie sind nur innerhalb von drei Jahren nach dem Zeitpunkt zulässig, zu dem der Betroffene von den nachteiligen Wirkungen ... Kenntnis erhalten hat" |
| `thirty_years_elapsed` | BOOL | excluding (E4, used as `not`) | "Sie sind ausgeschlossen, wenn nach Herstellung des dem Plan entsprechenden Zustands 30 Jahre verstrichen sind." |

No element is an integer. The periods in Satz 1 and Satz 2 are stated in years, so each is a BOOL condition ("innerhalb der Frist", "Zeitraum über 30 Jahre"). `claim_filed` is the trigger; without it the norm is not engaged.

## Verdict rule

- **`Silent`:** E1 (`claim_filed`) fails. The norm is not engaged.
- **`Holds`:** E1, E2 and E3 hold and E4 does not hold. The verdict label `Holds` means that the conditions of Abs. 5 Satz 1 and 2 are met for the application.
- **`Negated`:** E1 holds but E2 or E3 fails, or E4 holds.

Holds expression: `all(claim_filed, addressed_to_authority, within_three_years, not(thirty_years_elapsed))`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness`: one non-empty vector per verdict, decided by kernel evaluation.
- `boundary_witness`: the three-year condition alone flips the verdict from `Holds` to `Negated`.
- `boundary_thirty_witness`: the thirty-year condition alone flips the verdict from `Holds` to `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_claim` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

Two seats project onto the same four core fields: `seats/antragsteller.json` (affected person, applicant) and `seats/planfeststellungsbehoerde.json` (planning approval authority). The claim question in both seats names both alternatives of E1 ("Herstellung von Einrichtungen" and "angemessene Entschädigung").

`tests/mirror_cases.json` holds seven fixtures: one Holds, one Silent for each trigger state, and one Negated per flipped element (E2, E3, E4), plus an all-failing Negated vector and an all-false Silent vector.

## Scope and limits

- Only Abs. 5 is modelled. The consequences in Abs. 4 (exclusion of claims under Abs. 4 Satz 1, the entitlement under Satz 2) and the rules in Abs. 1 to 3 are not verdict inputs here.
- Whether an application is filed within the period is a factual input. The date of knowledge (Kenntnis) is not computed by this cluster.
- Whether an application is an Antrag in the sense of a formal filing is taken as a Boolean input and is not decided here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
