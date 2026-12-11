# ArbGG § 72a — Nichtzulassungsbeschwerde

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(arbgg, § 72a, 132198, 135134, 50e6cb2e74891b81469a2c2cb370d1ac5eda662313436f10939fba74425c21a8) -->
```xml-slice
<Content><P>(1) Die Nichtzulassung der Revision durch das Landesarbeitsgericht kann selbständig durch Beschwerde angefochten werden.</P><P>(2) Die Beschwerde ist bei dem Bundesarbeitsgericht innerhalb einer Notfrist von einem Monat nach Zustellung des in vollständiger Form abgefaßten Urteils schriftlich einzulegen. Der Beschwerdeschrift soll eine Ausfertigung oder beglaubigte Abschrift des Urteils beigefügt werden, gegen das die Revision eingelegt werden soll.</P><P>(3) Die Beschwerde ist innerhalb einer Notfrist von zwei Monaten nach Zustellung des in vollständiger Form abgefaßten Urteils zu begründen. Die Begründung muss enthalten: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Darlegung der grundsätzlichen Bedeutung einer Rechtsfrage und deren Entscheidungserheblichkeit,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Bezeichnung der Entscheidung, von der das Urteil des Landesarbeitsgerichts abweicht, oder</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">die Darlegung eines absoluten Revisionsgrundes nach § 547 Nr. 1 bis 5 der Zivilprozessordnung oder der Verletzung des Anspruchs auf rechtliches Gehör und der Entscheidungserheblichkeit der Verletzung.</LA></DD> </DL> </P><P>(4) Die Einlegung der Beschwerde hat aufschiebende Wirkung. Die Vorschriften des § 719 Abs. 2 und 3 der Zivilprozeßordnung sind entsprechend anzuwenden.</P><P>(5) Das Landesarbeitsgericht ist zu einer Änderung seiner Entscheidung nicht befugt. Das Bundesarbeitsgericht entscheidet unter Hinzuziehung der ehrenamtlichen Richter durch Beschluß, der ohne mündliche Verhandlung ergehen kann. Die ehrenamtlichen Richter wirken nicht mit, wenn die Nichtzulassungsbeschwerde als unzulässig verworfen wird, weil sie nicht statthaft oder nicht in der gesetzlichen Form und Frist eingelegt und begründet ist. Dem Beschluss soll eine kurze Begründung beigefügt werden. Von einer Begründung kann abgesehen werden, wenn sie nicht geeignet wäre, zur Klärung der Voraussetzungen beizutragen, unter denen eine Revision zuzulassen ist, oder wenn der Beschwerde stattgegeben wird. Mit der Ablehnung der Beschwerde durch das Bundesarbeitsgericht wird das Urteil rechtskräftig.</P><P>(6) Wird der Beschwerde stattgegeben, so wird das Beschwerdeverfahren als Revisionsverfahren fortgesetzt. In diesem Fall gilt die form- und fristgerechte Einlegung der Nichtzulassungsbeschwerde als Einlegung der Revision. Mit der Zustellung der Entscheidung beginnt die Revisionsbegründungsfrist.</P><P>(7) Hat das Landesarbeitsgericht den Anspruch des Beschwerdeführers auf rechtliches Gehör in entscheidungserheblicher Weise verletzt, so kann das Bundesarbeitsgericht abweichend von Absatz 6 in dem der Beschwerde stattgebenden Beschluss das angefochtene Urteil aufheben und den Rechtsstreit zur neuen Verhandlung und Entscheidung an das Landesarbeitsgericht zurückverweisen.</P></Content>
```

## Modelled Subsection

Modelled: `§ 72a Abs. 2 Satz 1` (Einlegung der Beschwerde: schriftlich, bei dem Bundesarbeitsgericht, innerhalb der Notfrist von einem Monat nach Zustellung des in vollständiger Form abgefaßten Urteils). Abs. 1 supplies the trigger, namely that the Nichtzulassung der Revision durch das Landesarbeitsgericht selbständig durch Beschwerde angefochten werden kann. Out of scope: Abs. 3 (Begründungsfrist and grounds), Abs. 4 (aufschiebende Wirkung), Abs. 5 (Entscheidung durch das Bundesarbeitsgericht), Abs. 6 (Fortsetzung als Revisionsverfahren), Abs. 7 (Zurückverweisung). The copy requirement of Abs. 2 Satz 2 ("soll" ... beigefügt werden) is a soft requirement and is not an element.

## Tatbestand → elements

| Element id | Statutory words (verbatim slice) | Kind | Role |
|---|---|---|---|
| `beschwerde_gegen_nichtzulassung` | "Die Nichtzulassung der Revision durch das Landesarbeitsgericht kann selbständig durch Beschwerde angefochten werden." (Abs. 1) | BOOL | trigger |
| `bei_bundesarbeitsgericht` | "Die Beschwerde ist bei dem Bundesarbeitsgericht ... einzulegen." (Abs. 2) | BOOL | condition |
| `schriftlich` | "... schriftlich einzulegen." (Abs. 2) | BOOL | condition |
| `innerhalb_notfrist` | "innerhalb einer Notfrist von einem Monat nach Zustellung des in vollständiger Form abgefaßten Urteils" (Abs. 2) | BOOL | condition |

Kinds: all four elements are BOOL. The only period in the modelled subsection is stated in months ("einem Monat"), so it is modelled as the Boolean "innerhalb der Frist" and not as an integer. No integer threshold is stated in Abs. 2.

## Verdict Rule

- `trigger` = `beschwerde_gegen_nichtzulassung`. When it is false the verdict is `Silent`.
- `holds` = all four elements (`all`).
- When the trigger is true and at least one condition fails, the verdict is `Negated`.

Formally: `Silent` if not E1; otherwise `Holds` if E2 and E3 and E4; otherwise `Negated`.

## Verified Witnesses

`core.lean` (namespace `NormVM.Clusters.ArbggS72a`, imports `NormVM.DeonticCore`):
- `silent_witness`: no appeal against non-admission (`factsSilent`).
- `negated_witness`: appeal filed with the Landesarbeitsgericht instead of the Bundesarbeitsgericht (`factsWrongCourt`, E2 fails).
- `holds_witness`: timely written filing with the Bundesarbeitsgericht (`factsFiled`).
- `boundary_witness`: `factsFiled` and `factsLate` differ only in E4 (one month observed versus not observed); the verdict flips from `Holds` to `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_appeal` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures: the Holds vector, one isolated flip per condition (E2, E3, E4 each give Negated), the trigger flipped alone (Silent), an all-false vector (Silent), and a trigger-only vector (Negated).

## Opposing Seats

`seats/beschwerdefuehrer.json` (party filing the appeal) and `seats/gegenpartei.json` (opposing party) both map the four core fields. Both seats ask the same four questions, phrased for each side.

## Scope Limits

- Only the operative filing rule of Abs. 2 Satz 1 is modelled. Abs. 1 appears only as the trigger.
- Whether a Nichtzulassung was justified, whether the Beschwerdebegründung under Abs. 3 is sufficient, and whether a revision is admitted are not decided here.
- Periods are modelled as Booleans. The Notfrist is not computed from a service date.
- The verdict is about the formal filing conditions as encoded; it does not assess the merits of an appeal.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
