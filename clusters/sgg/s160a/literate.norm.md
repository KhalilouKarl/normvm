# SGG § 160a — Begründung der Beschwerde gegen die Nichtzulassung der Revision

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 160a, 197662, 199398, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Die Nichtzulassung der Revision kann selbständig durch Beschwerde angefochten werden. Die Beschwerde ist bei dem Bundessozialgericht innerhalb eines Monats nach Zustellung des Urteils einzulegen. Der Beschwerdeschrift soll eine Ausfertigung oder beglaubigte Abschrift des Urteils, gegen das die Revision eingelegt werden soll, beigefügt werden. Satz 3 gilt nicht, soweit nach § 65a elektronische Dokumente übermittelt werden.</P><P>(2) Die Beschwerde ist innerhalb von zwei Monaten nach Zustellung des Urteils zu begründen. Die Begründungsfrist kann auf einen vor ihrem Ablauf gestellten Antrag von dem Vorsitzenden einmal bis zu einem Monat verlängert werden. In der Begründung muß die grundsätzliche Bedeutung der Rechtssache dargelegt oder die Entscheidung, von der das Urteil des Landessozialgerichts abweicht, oder der Verfahrensmangel bezeichnet werden.</P><P>(3) Die Einlegung der Beschwerde hemmt die Rechtskraft des Urteils.</P><P>(4) Das Bundessozialgericht entscheidet unter Zuziehung der ehrenamtlichen Richter durch Beschluss; § 169 gilt entsprechend. Dem Beschluß soll eine kurze Begründung beigefügt werden; von einer Begründung kann abgesehen werden, wenn sie nicht geeignet ist, zur Klärung der Voraussetzungen der Revisionszulassung beizutragen. Mit der Ablehnung der Beschwerde durch das Bundessozialgericht wird das Urteil rechtskräftig. Wird der Beschwerde stattgegeben, so beginnt mit der Zustellung dieser Entscheidung der Lauf der Revisionsfrist.</P><P>(5) Liegen die Voraussetzungen des § 160 Abs. 2 Nr. 3 vor, kann das Bundessozialgericht in dem Beschluss das angefochtene Urteil aufheben und die Sache zur erneuten Verhandlung und Entscheidung zurückverweisen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 160a Abs. 2 Satz 1 and Satz 3** (Begründungsfrist der Beschwerde und Inhalt der Begründung), with the trigger taken from **Abs. 1 Satz 1** (Nichtzulassung der Revision wird durch Beschwerde angefochten), since Abs. 2 presupposes a Beschwerde against the non-admission.

Out of scope: Abs. 1 Satz 2 (Einlegungsfrist of one month and the Bundessozialgericht as the filing court), Abs. 1 Satz 3 (Ausfertigung or beglaubigte Abschrift as an attachment), Abs. 1 Satz 4 (electronic documents under § 65a), Abs. 2 Satz 2 (extension of the grounds period by the Vorsitzender), Abs. 3 (Hemmung der Rechtskraft), Abs. 4 (decision by Beschluss, Ablehnung, Lauf der Revisionsfrist) and Abs. 5 (Zurückverweisung under § 160 Abs. 2 Nr. 3). The legal consequence of Abs. 2 is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `beschwerde_eingelegt` | „Die Nichtzulassung der Revision kann selbständig durch Beschwerde angefochten werden.“ (Abs. 1 Satz 1) | BOOL | `trigger` |
| `begruendung_innerhalb_frist` | „Die Beschwerde ist innerhalb von zwei Monaten nach Zustellung des Urteils zu begründen.“ (Abs. 2 Satz 1) | BOOL | condition in `holds` |
| `begruendung_zulassungsgrund` | „In der Begründung muß die grundsätzliche Bedeutung der Rechtssache dargelegt oder die Entscheidung, von der das Urteil des Landessozialgerichts abweicht, oder der Verfahrensmangel bezeichnet werden.“ (Abs. 2 Satz 3) | BOOL | condition in `holds` |

The period is stated in months, so it is modelled as the Boolean element `begruendung_innerhalb_frist` and not as an integer. The three alternatives of Abs. 2 Satz 3 (grundsätzliche Bedeutung, Abweichung, Verfahrensmangel) form one element, since the text requires that one of them be named. The slice states no integer threshold that the element needs, so no integer element is used.

## Verdict rule

- **`Silent`:** `beschwerde_eingelegt` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `begruendung_innerhalb_frist` and `begruendung_zulassungsgrund` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six distinct vectors: C1 Holds (all conditions met), C2 Silent (no complaint), C3 Negated (both conditions missing), and one isolated flip from the Holds vector per element: C4 Silent (trigger flipped), C5 Negated (`begruendung_innerhalb_frist` flipped), C6 Negated (`begruendung_zulassungsgrund` flipped).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `begruendung_innerhalb_frist` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/beschwerdefuehrer.json` (Partei, die die Nichtzulassung anficht) and `seats/beschwerdegegner.json` (Gegenseite der Beschwerde) map the same three core fields. The content question on each seat names all three alternatives of Abs. 2 Satz 3: die grundsätzliche Bedeutung der Rechtssache, die Entscheidung, von der das Urteil abweicht, und den Verfahrensmangel. The period question names the two-month period after Zustellung.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
