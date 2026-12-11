# ArbGG § 97 — Entscheidung über die Tariffähigkeit oder Tarifzuständigkeit einer Vereinigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(arbgg, § 97, 173225, 175131, 50e6cb2e74891b81469a2c2cb370d1ac5eda662313436f10939fba74425c21a8) -->
```xml-slice
<Content><P>(1) In den Fällen des § 2a Abs. 1 Nr. 4 wird das Verfahren auf Antrag einer räumlich und sachlich zuständigen Vereinigung von Arbeitnehmern oder von Arbeitgebern oder der obersten Arbeitsbehörde des Bundes oder der obersten Arbeitsbehörde eines Landes, auf dessen Gebiet sich die Tätigkeit der Vereinigung erstreckt, eingeleitet.</P><P>(2) Für Verfahren nach § 2a Absatz 1 Nummer 4 ist das Landesarbeitsgericht zuständig, in dessen Bezirk die Vereinigung, über deren Tariffähigkeit oder Tarifzuständigkeit zu entscheiden ist, ihren Sitz hat.</P><P>(2a) Für das Verfahren sind § 80 Absatz 1, 2 Satz 1 und Absatz 3, §§ 81, 83 Absatz 1 und 2 bis 4, §§ 83a, 84 Satz 1 und 2, § 91 Absatz 2 und §§ 92 bis 96 entsprechend anzuwenden. Für die Vertretung der Beteiligten gilt § 11 Absatz 4 und 5 entsprechend.</P><P>(3) Der rechtskräftige Beschluss über die Tariffähigkeit oder Tarifzuständigkeit einer Vereinigung wirkt für und gegen jedermann. Die Vorschrift des § 63 über die Übersendung von Urteilen gilt entsprechend für die rechtskräftigen Beschlüsse von Gerichten für Arbeitssachen im Verfahren nach § 2a Abs. 1 Nr. 4.</P><P>(4) In den Fällen des § 2a Abs. 1 Nr. 4 findet eine Wiederaufnahme des Verfahrens auch dann statt, wenn die Entscheidung über die Tariffähigkeit oder Tarifzuständigkeit darauf beruht, daß ein Beteiligter absichtlich unrichtige Angaben oder Aussagen gemacht hat. § 581 der Zivilprozeßordnung findet keine Anwendung.</P><P>(5) Hängt die Entscheidung eines Rechtsstreits davon ab, ob eine Vereinigung tariffähig oder ob die Tarifzuständigkeit der Vereinigung gegeben ist, so hat das Gericht das Verfahren bis zur Erledigung des Beschlußverfahrens nach § 2a Abs. 1 Nr. 4 auszusetzen. Im Falle des Satzes 1 sind die Parteien des Rechtsstreits auch im Beschlußverfahren nach § 2a Abs. 1 Nr. 4 antragsberechtigt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 97 Abs. 1** (Verfahren auf Antrag, Satz 1 Halbsatz des Absatzes: „In den Fällen des § 2a Abs. 1 Nr. 4 wird das Verfahren auf Antrag … eingeleitet“). Abs. 2, Abs. 2a, Abs. 3, Abs. 4 and Abs. 5 are out of scope and are not modelled.

| Element (id) | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `case_2a_1_nr4` (E1) | „In den Fällen des § 2a Abs. 1 Nr. 4“ | BOOL | trigger |
| `applicant_eligible` (E2) | „auf Antrag einer … Vereinigung von Arbeitnehmern oder von Arbeitgebern oder der obersten Arbeitsbehörde des Bundes oder der obersten Arbeitsbehörde eines Landes“ | BOOL | holds |
| `applicant_competent` (E3) | „räumlich und sachlich zuständigen Vereinigung“; „auf dessen Gebiet sich die Tätigkeit der Vereinigung erstreckt“ | BOOL | holds |
| `on_application` (E4) | „wird das Verfahren auf Antrag … eingeleitet“ | BOOL | holds |

The consequence words („wird das Verfahren … eingeleitet“) are not an element: `Holds` already means that the consequence applies. Only the conditions are inputs. No integer element is used, because Abs. 1 states no number.

## Verdict Rule

- `trigger` = `case_2a_1_nr4`. When it is false the verdict is `Silent`.
- `holds` = `all` of E1 to E4. When the trigger is true and all four conditions hold, the verdict is `Holds`.
- Otherwise (trigger true, at least one of E2 to E4 false) the verdict is `Negated`.

The Lean function `NormVM.Clusters.ArbggS97.Export.evalVerdict` takes the four elements in the order above.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no § 2a Abs. 1 Nr. 4 case, all inputs false.
- `negated_witness`: case engaged, applicant not an eligible party (E2 false).
- `holds_witness`: all four conditions hold.
- `boundary_witness`: the same case with E2 flipped, 3 of 4 conditions (`Negated`) versus 4 of 4 (`Holds`), with the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_case` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures: the Holds vector, one Silent base vector (all false), one Negated base vector (trigger only), the trigger flipped off (Silent), and each of E2, E3 and E4 flipped off from the Holds vector (Negated).

## Opposing Seats

Two seats map the same four core fields: `seats/antragsteller.json` (applicant, initiating party) and `seats/vereinigung.json` (association whose status is decided). Each seat covers every statutory alternative of E2 (Vereinigung von Arbeitnehmern, Vereinigung von Arbeitgebern, oberste Arbeitsbehörde des Bundes, oberste Arbeitsbehörde eines Landes) and of E3 (räumlich und sachlich zuständig; Erstreckung der Tätigkeit auf das Landesgebiet).

## Scope and Limits

- Only Abs. 1 is modelled. Abs. 2 (Landesarbeitsgericht zuständig), Abs. 2a (entsprechende Anwendung), Abs. 3 (Wirkung für und gegen jedermann), Abs. 4 (Wiederaufnahme) and Abs. 5 (Aussetzung) are out of scope.
- The verdict says whether the Abs. 1 conditions are met as entered. It does not decide whether a particular association is tariffähig or tarifzuständig, and it does not decide any question of Zuständigkeit or Begriff of Vereinigung.
- Rechtsfolgen such as the Beschlussverfahren's binding effect (Abs. 3) and the Aussetzung of other proceedings (Abs. 5) are not inputs.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
