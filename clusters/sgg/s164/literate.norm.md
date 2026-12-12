# SGG § 164 — Einlegung der Revision (Abs. 1 Satz 1)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 164, 202201, 203209, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Die Revision ist bei dem Bundessozialgericht innerhalb eines Monats nach Zustellung des Urteils oder des Beschlusses über die Zulassung der Revision (§ 160a Absatz 4 Satz 1 oder § 161 Abs. 3 Satz 2) schriftlich einzulegen. Die Revision muß das angefochtene Urteil angeben; eine Ausfertigung oder beglaubigte Abschrift des angefochtenen Urteils soll beigefügt werden, sofern dies nicht schon nach § 160a Abs. 1 Satz 3 geschehen ist. Satz 2 zweiter Halbsatz gilt nicht, soweit nach § 65a elektronische Dokumente übermittelt werden.</P><P>(2) Die Revision ist innerhalb von zwei Monaten nach Zustellung des Urteils oder des Beschlusses über die Zulassung der Revision zu begründen. Die Begründungsfrist kann auf einen vor ihrem Ablauf gestellten Antrag von dem Vorsitzenden verlängert werden. Die Begründung muß einen bestimmten Antrag enthalten, die verletzte Rechtsnorm und, soweit Verfahrensmängel gerügt werden, die Tatsachen bezeichnen, die den Mangel ergeben.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 164 Abs. 1 Satz 1** (Einlegung der Revision beim Bundessozialgericht innerhalb eines Monats nach Zustellung, schriftlich). Out of scope: § 164 Abs. 1 Satz 2 (Angabe des angefochtenen Urteils, Beifügung einer Ausfertigung), the Satz 3 reference to § 65a, and § 164 Abs. 2 (Begründungsfrist von zwei Monaten, Verlängerung, Begründungsinhalt). The legal consequence of Satz 1 is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1 Satz 1) | Kind | Role |
|---|---|---|---|
| `revision_eingelegt` | „Die Revision ist … einzulegen“, bezogen auf „das Urteil oder den Beschluss über die Zulassung der Revision“ | BOOL | `trigger` |
| `schriftlich_eingelegt` | „schriftlich einzulegen“ | BOOL | condition in `holds` |
| `bei_bundessozialgericht` | „bei dem Bundessozialgericht“ | BOOL | condition in `holds` |
| `innerhalb_eines_monats` | „innerhalb eines Monats nach Zustellung des Urteils oder des Beschlusses über die Zulassung der Revision“ | BOOL | condition in `holds` |

The period is stated in months, so it is modelled as one Boolean element (`innerhalb_eines_monats`), not as an integer. No integer element is used.

## Verdict rule

- **`Silent`:** `revision_eingelegt` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `schriftlich_eingelegt`, `bei_bundessozialgericht` and `innerhalb_eines_monats` are all true.
- **`Negated`:** the trigger is true, but at least one of the three conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds eight cases with pairwise distinct input vectors: one Holds, two Silent, five Negated. It includes one isolated flip per element from the Holds vector (trigger flip gives Silent, the other three flips give Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `innerhalb_eines_monats` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/revisionsklaeger.json` (Revisionskläger) and `seats/revisionsbeklagter.json` (Revisionsbeklagter) map the same four core fields. The trigger question on each seat names both alternatives of the trigger: Urteil and Beschluss über die Zulassung der Revision. The period question names both alternatives of the service object: Urteil and Beschluss über die Zulassung der Revision.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
