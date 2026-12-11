# ArbGG § 72 — Grundsatz

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(arbgg, § 72, 129462, 131940, 50e6cb2e74891b81469a2c2cb370d1ac5eda662313436f10939fba74425c21a8) -->
```xml-slice
<Content><P>(1) Gegen das Endurteil eines Landesarbeitsgerichts findet die Revision an das Bundesarbeitsgericht statt, wenn sie in dem Urteil des Landesarbeitsgerichts oder in dem Beschluß des Bundesarbeitsgerichts nach § 72a Abs. 5 Satz 2 zugelassen worden ist. § 64 Abs. 3a ist entsprechend anzuwenden.</P><P>(2) Die Revision ist zuzulassen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">eine entscheidungserhebliche Rechtsfrage grundsätzliche Bedeutung hat,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">das Urteil von einer Entscheidung des Bundesverfassungsgerichts, von einer Entscheidung des Gemeinsamen Senats der obersten Gerichtshöfe des Bundes, von einer Entscheidung des Bundesarbeitsgerichts oder, solange eine Entscheidung des Bundesarbeitsgerichts in der Rechtsfrage nicht ergangen ist, von einer Entscheidung einer anderen Kammer desselben Landesarbeitsgerichts oder eines anderen Landesarbeitsgerichts abweicht und die Entscheidung auf dieser Abweichung beruht oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">ein absoluter Revisionsgrund gemäß § 547 Nr. 1 bis 5 der Zivilprozessordnung oder eine entscheidungserhebliche Verletzung des Anspruchs auf rechtliches Gehör geltend gemacht wird und vorliegt.</LA></DD></DL></P><P>(3) Das Bundesarbeitsgericht ist an die Zulassung der Revision durch das Landesarbeitsgericht gebunden.</P><P>(4) Gegen Urteile, durch die über die Anordnung, Abänderung oder Aufhebung eines Arrests oder einer einstweiligen Verfügung entschieden wird, ist die Revision nicht zulässig.</P><P>(5) Für das Verfahren vor dem Bundesarbeitsgericht gelten, soweit dieses Gesetz nichts anderes bestimmt, die Vorschriften der Zivilprozeßordnung über die Revision mit Ausnahme der §§ 552b, 565 und 566 entsprechend.</P><P>(6) Die Vorschriften der §§ 46c bis 46g, 49 Abs. 1, der §§ 50, 50a, 52 und 53, des § 57 Abs. 2, des § 61 Abs. 2 und des § 63 dieses Gesetzes über den elektronischen Rechtsverkehr, Ablehnung von Gerichtspersonen, Zustellung, Videoverhandlung, Öffentlichkeit, Befugnisse des Vorsitzenden und der ehrenamtlichen Richter, gütliche Erledigung des Rechtsstreits sowie Inhalt des Urteils und Übersendung von Urteilen in Tarifvertragssachen und des § 169 Absatz 3 und 4 des Gerichtsverfassungsgesetzes über die Ton- und Fernseh-Rundfunkaufnahmen sowie Ton- und Filmaufnahmen bei der Entscheidungsverkündung gelten entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 72 Abs. 1 Satz 1** (Revisionszulassung im Endurteil eines Landesarbeitsgerichts). § 72 Abs. 1 Satz 2 (Verweis auf § 64 Abs. 3a), § 72 Abs. 2 (Zulassungsgründe Nr. 1 bis 3), Abs. 3 (Bindung des Bundesarbeitsgerichts), Abs. 4 (Arrest und einstweilige Verfügung), Abs. 5 (entsprechende Anwendung der Zivilprozessordnung) und Abs. 6 (Verweis auf weitere Vorschriften) sind out of scope and are not modelled in this cluster.

| Element id | Kind | Words of the slice (Abs. 1) | Role |
|---|---|---|---|
| `lag_endurteil` | BOOL | „Gegen das Endurteil eines Landesarbeitsgerichts findet die Revision an das Bundesarbeitsgericht statt“ | trigger: the norm is engaged only by an Endurteil of a Landesarbeitsgericht |
| `zugelassen_im_lag_urteil` | BOOL | „wenn sie in dem Urteil des Landesarbeitsgerichts … zugelassen worden ist“ (first alternative) | admission alternative 1 |
| `zugelassen_im_bag_beschluss` | BOOL | „wenn sie … in dem Beschluß des Bundesarbeitsgerichts nach § 72a Abs. 5 Satz 2 zugelassen worden ist“ (second alternative) | admission alternative 2 |

No element is numeric: the slice states no amount, day, week, month, year, count or rate, so every element is a BOOL and no integer threshold exists in this subsection.

Consequence words („findet … statt“) are not an element. `Holds` means that the consequence of the norm applies.

## Verdict rule

- `trigger` = `lag_endurteil`. If it is false the verdict is `Silent`.
- `holds` = `all` of [`lag_endurteil`, `any` of [`zugelassen_im_lag_urteil`, `zugelassen_im_bag_beschluss`]].
- Otherwise (trigger true, no admission) the verdict is `Negated`.

Verdict table over the eight input vectors:

| lag_endurteil | zugelassen_im_lag_urteil | zugelassen_im_bag_beschluss | Verdict |
|---|---|---|---|
| false | false | false | Silent |
| false | true | false | Silent |
| false | false | true | Silent |
| false | true | true | Silent |
| true | false | false | Negated |
| true | true | false | Holds |
| true | false | true | Holds |
| true | true | true | Holds |

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ArbggS72`, imports `NormVM.DeonticCore`), decided by `decide`:
- `silent_witness`: no Endurteil of a Landesarbeitsgericht.
- `negated_witness`: Endurteil without any admission.
- `holds_witness`: Endurteil with admission in the Landesarbeitsgericht judgment.
- `boundary_witness`: changing only `zugelassen_im_lag_urteil` from false to true flips `Negated` to `Holds`, with `lag_endurteil` and `zugelassen_im_bag_beschluss` unchanged.
- `holds_requires_endurteil` and `holds_requires_admission`: general lemmas that every `Holds` verdict forces the trigger element and at least one admission element.

`export.lean` (namespace `NormVM.Clusters.ArbggS72.Export`): `evalVerdict` with the same three arguments in element order, and `export_holds_witness`, `export_negated_witness`, `export_silent_witness`, decided by `decide`.

## Mirror cases and isolated boundaries

`tests/mirror_cases.json` lists the eight distinct input vectors, one case each, so no input is duplicated under two ids.
- Trigger boundary: `ARBGG72-C5` is `C1` with `lag_endurteil` flipped (Silent).
- Admission boundary for `zugelassen_im_lag_urteil`: `ARBGG72-C4` is `C1` with that element flipped (Negated).
- Admission boundary for `zugelassen_im_bag_beschluss`: flipping that element in `C2` also yields the vector of `C4`. Both alternatives reach `Negated` only through the same vector with both admissions false, so the two admission boundaries share one case.

## Opposing seats

`seats/klaeger.json` (Revisionskläger, the party challenging the judgment) and `seats/beklagter.json` (Revisionsbeklagter, the opposing party). Each seat maps the three core fields. Each admission element has its own seat question, so both alternatives of Abs. 1 Satz 1 are covered: the admission in the Landesarbeitsgericht judgment and the admission in a Bundesarbeitsgericht decision under § 72a Abs. 5 Satz 2.

## Scope and limits

- Only § 72 Abs. 1 Satz 1 is modelled. Whether an Endurteil is a final judgment in the procedural sense is taken as an input, not decided here.
- The § 72 Abs. 1 Satz 2 cross-reference to § 64 Abs. 3a is not modelled.
- Abs. 2 (Zulassungsgründe) is not modelled. Its alternatives would need their own cluster.
- The admission itself is taken as a given Boolean fact. The cluster does not decide whether an admission was properly made.
- Doctrinal questions on the meaning of „grundsätzliche Bedeutung“ or of the Zulassung are not addressed in this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
