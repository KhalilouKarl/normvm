# SGG § 67 — Wiedereinsetzung in den vorigen Stand

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 67, 95402, 96290, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Wenn jemand ohne Verschulden verhindert war, eine gesetzliche Verfahrensfrist einzuhalten, so ist ihm auf Antrag Wiedereinsetzung in den vorigen Stand zu gewähren.</P><P>(2) Der Antrag ist binnen eines Monats nach Wegfall des Hindernisses zu stellen. Die Tatsachen zur Begründung des Antrags sollen glaubhaft gemacht werden. Innerhalb der Antragsfrist ist die versäumte Rechtshandlung nachzuholen. Ist dies geschehen, so kann die Wiedereinsetzung auch ohne Antrag gewährt werden.</P><P>(3) Nach einem Jahr seit dem Ende der versäumten Frist ist der Antrag unzulässig, außer wenn der Antrag vor Ablauf der Jahresfrist infolge höherer Gewalt unmöglich war.</P><P>(4) Über den Wiedereinsetzungsantrag entscheidet das Gericht, das über die versäumte Rechtshandlung zu befinden hat. Der Beschluß, der die Wiedereinsetzung bewilligt, ist unanfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 67 Abs. 1** (Wiedereinsetzung in den vorigen Stand bei Verhinderung an der Einhaltung einer gesetzlichen Verfahrensfrist ohne Verschulden, auf Antrag). The other subsections are out of scope: § 67 Abs. 2 (Antragsfrist von einem Monat, Glaubhaftmachung, Nachholung der Rechtshandlung), § 67 Abs. 3 (Jahresfrist und höhere Gewalt) and § 67 Abs. 4 (zuständiges Gericht und Unanfechtbarkeit des Bewilligungsbeschlusses). The legal consequence of Abs. 1 (die Wiedereinsetzung ist zu gewähren) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `frist_verhinderung` | „Wenn jemand … verhindert war, eine gesetzliche Verfahrensfrist einzuhalten“ | BOOL | `trigger`, also condition in `holds` |
| `ohne_verschulden` | „ohne Verschulden“ | BOOL | condition in `holds` |
| `auf_antrag` | „auf Antrag“ | BOOL | condition in `holds` |

The slice of Abs. 1 states no number, so no integer element is used. The Verschulden qualifier and the Antrag requirement are modelled as Boolean elements.

## Verdict rule

- **`Silent`:** `frist_verhinderung` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `ohne_verschulden` is true and `auf_antrag` is true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Negated, one Silent from a trigger flip, and one isolated flip per condition element from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `ohne_verschulden` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/antragsteller.json` (Partei, die Wiedereinsetzung begehrt) and `seats/gegenseite.json` (Verfahrensgegner) map the same three core fields. The trigger question on each seat names the verhinderung alternative; the Verschulden question and the Antrag question each name their single statutory alternative.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
