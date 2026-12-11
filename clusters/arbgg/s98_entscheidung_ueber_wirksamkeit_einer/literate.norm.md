# ArbGG § 98 — Entscheidung über die Wirksamkeit einer Allgemeinverbindlicherklärung oder einer Rechtsverordnung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(arbgg, § 98, 175460, 179448, 50e6cb2e74891b81469a2c2cb370d1ac5eda662313436f10939fba74425c21a8) -->
```xml-slice
<Content><P>(1) In den Fällen des § 2a Absatz 1 Nummer 5 wird das Verfahren eingeleitet auf Antrag <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">jeder natürlichen oder juristischen Person oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">einer Gewerkschaft oder einer Vereinigung von Arbeitgebern,</LA></DD></DL>die nach Bekanntmachung der Allgemeinverbindlicherklärung oder der Rechtsverordnung geltend macht, durch die Allgemeinverbindlicherklärung oder die Rechtsverordnung oder deren Anwendung in ihren Rechten verletzt zu sein oder in absehbarer Zeit verletzt zu werden.</P><P>(2) Für Verfahren nach § 2a Absatz 1 Nummer 5 ist das Landesarbeitsgericht zuständig, in dessen Bezirk die Behörde ihren Sitz hat, die den Tarifvertrag für allgemeinverbindlich erklärt hat oder die Rechtsverordnung erlassen hat.</P><P>(3) Für das Verfahren sind § 80 Absatz 1, 2 Satz 1 und Absatz 3, §§ 81, 83 Absatz 1 und 2 bis 4, §§ 83a, 84 Satz 1 und 2, § 91 Absatz 2 und §§ 92 bis 96 entsprechend anzuwenden. Für die Vertretung der Beteiligten gilt § 11 Absatz 4 und 5 entsprechend. In dem Verfahren ist die Behörde, die den Tarifvertrag für allgemeinverbindlich erklärt hat oder die Rechtsverordnung erlassen hat, Beteiligte.</P><P>(4) Der rechtskräftige Beschluss über die Wirksamkeit einer Allgemeinverbindlicherklärung oder einer Rechtsverordnung wirkt für und gegen jedermann. Rechtskräftige Beschlüsse von Gerichten für Arbeitssachen im Verfahren nach § 2a Absatz 1 Nummer 5 sind alsbald der obersten Arbeitsbehörde des Bundes in vollständiger Form abschriftlich zu übersenden oder elektronisch zu übermitteln. Soweit eine Allgemeinverbindlicherklärung oder eine Rechtsverordnung rechtskräftig als wirksam oder unwirksam festgestellt wird, ist die Entscheidungsformel durch die oberste Arbeitsbehörde des Bundes im Bundesanzeiger bekannt zu machen.</P><P>(5) In den Fällen des § 2a Absatz 1 Nummer 5 findet eine Wiederaufnahme des Verfahrens auch dann statt, wenn die Entscheidung über die Wirksamkeit einer Allgemeinverbindlicherklärung oder einer Rechtsverordnung darauf beruht, dass ein Beteiligter absichtlich unrichtige Angaben oder Aussagen gemacht hat. § 581 der Zivilprozessordnung findet keine Anwendung.</P><P>(6) Hängt die Entscheidung eines Rechtsstreits davon ab, ob eine Allgemeinverbindlicherklärung oder eine Rechtsverordnung wirksam ist und hat das Gericht ernsthafte Zweifel nichtverfassungsrechtlicher Art an der Wirksamkeit der Allgemeinverbindlicherklärung oder der Rechtsverordnung, so hat das Gericht das Verfahren bis zur Erledigung des Beschlussverfahrens nach § 2a Absatz 1 Nummer 5 auszusetzen. Setzt ein Gericht für Arbeitssachen nach Satz 1 einen Rechtsstreit über den Leistungsanspruch einer gemeinsamen Einrichtung aus, hat das Gericht auf deren Antrag den Beklagten zur vorläufigen Leistung zu verpflichten. Die Anordnung unterbleibt, wenn das Gericht die Allgemeinverbindlicherklärung oder die Rechtsverordnung nach dem bisherigen Sach- und Streitstand für offensichtlich unwirksam hält oder der Beklagte glaubhaft macht, dass die vorläufige Leistungspflicht ihm einen nicht zu ersetzenden Nachteil bringen würde. Auf die Entscheidung über die vorläufige Leistungspflicht finden die Vorschriften über die Aussetzung entsprechend Anwendung; die Entscheidung ist ein Vollstreckungstitel gemäß § 794 Absatz 1 Nummer 3 der Zivilprozessordnung. Auch außerhalb eines Beschwerdeverfahrens können die Parteien die Änderung oder Aufhebung der Entscheidung über die vorläufige Leistungspflicht wegen veränderter oder im ursprünglichen Verfahren ohne Verschulden nicht geltend gemachter Umstände beantragen. Ergeht nach Aufnahme des Verfahrens eine Entscheidung, gilt § 717 der Zivilprozessordnung entsprechend. Im Falle des Satzes 1 sind die Parteien des Rechtsstreits auch im Beschlussverfahren nach § 2a Absatz 1 Nummer 5 antragsberechtigt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 98 Abs. 1** (Verfahrenseinleitung auf Antrag). Abs. 2 (Zuständigkeit des Landesarbeitsgerichts), Abs. 3 (entsprechende Verfahrensvorschriften und Beteiligte), Abs. 4 (Wirkung und Bekanntmachung), Abs. 5 (Wiederaufnahme) and Abs. 6 (Aussetzung und vorläufige Leistungspflicht) are out of scope and are not modelled.

| Element id | Kind | Slice words (Abs. 1) |
|---|---|---|
| `in_scope_2a1_nr5` (E1, trigger) | BOOL | "In den Fällen des § 2a Absatz 1 Nummer 5 wird das Verfahren eingeleitet auf Antrag" |
| `applicant_eligible` (E2) | BOOL | "jeder natürlichen oder juristischen Person oder" (Nummer 1) / "einer Gewerkschaft oder einer Vereinigung von Arbeitgebern," (Nummer 2) |
| `claims_rights_violated_or_imminent` (E3) | BOOL | "die ... geltend macht, durch die Allgemeinverbindlicherklärung oder die Rechtsverordnung oder deren Anwendung in ihren Rechten verletzt zu sein" / "oder in absehbarer Zeit verletzt zu werden" |
| `claim_after_publication` (E4) | BOOL | "die nach Bekanntmachung der Allgemeinverbindlicherklärung oder der Rechtsverordnung geltend macht" |

No integer element is used: Abs. 1 states no amount, period or count.

## Verdict rule

- **trigger:** `in_scope_2a1_nr5`. When it is false the verdict is `Silent`.
- **holds:** `all` of E1 to E4. When E1 is true and all four elements hold, the verdict is `Holds`.
- **Negated:** E1 is true and at least one of E2 to E4 is false.

`core.lean` defines `section98Verdict` with this rule. `export.lean` restates it as `evalVerdict` in element order.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: outside § 2a Absatz 1 Nummer 5, all elements false, verdict `Silent`.
- `negated_witness`: in scope, applicant not eligible, verdict `Negated`.
- `holds_witness`: in scope, all four elements true, verdict `Holds`.
- `boundary_witness`: 3 of 4 elements (applicant not eligible, `Negated`) versus 4 of 4 elements (eligible applicant, `Holds`); the count rises by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures: the Holds vector, one isolated flip per element (three `Negated` cases for E2 to E4 and one `Silent` case for E1), one all-false `Silent` vector and one trigger-only `Negated` vector.

## Opposing seats

`seats/antragsteller.json` (applicant) and `seats/behoerde.json` (authority as opposing side in the proceeding) project onto the same four core fields. Each seat question covers both alternatives of E2 (Nummer 1 and Nummer 2) and both alternatives of E3 (verletzt zu sein and in absehbarer Zeit verletzt zu werden).

## Scope limits

- Only Abs. 1 is modelled. The Landesarbeitsgericht competence (Abs. 2), the procedural references (Abs. 3), the binding effect and publication duty (Abs. 4), the resumption rule (Abs. 5) and the suspension rule (Abs. 6) are not inputs.
- The verdict says only whether the Abs. 1 conditions are met. It does not decide whether the claim is well founded, and it does not decide the outcome of any proceeding.
- The element "claim" is a Boolean input supplied by the seat. The kernel does not check any factual record.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
