# SGG § 106a — Zurückweisung verspäteten Vorbringens

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 106a, 145385, 146821, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Der Vorsitzende kann dem Kläger eine Frist setzen zur Angabe der Tatsachen, durch deren Berücksichtigung oder Nichtberücksichtigung im Verwaltungsverfahren er sich beschwert fühlt.</P><P>(2) Der Vorsitzende kann einem Beteiligten unter Fristsetzung aufgeben, zu bestimmten Vorgängen <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Tatsachen anzugeben oder Beweismittel zu bezeichnen,</LA></DD><DT>2.</DT><DD Font="normal"><LA>Urkunden oder andere bewegliche Sachen vorzulegen sowie elektronische Dokumente zu übermitteln, soweit der Beteiligte dazu verpflichtet ist.</LA></DD></DL></P><P>(3) Das Gericht kann Erklärungen und Beweismittel, die erst nach Ablauf einer nach den Absätzen 1 und 2 gesetzten Frist vorgebracht werden, zurückweisen und ohne weitere Ermittlungen entscheiden, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>ihre Zulassung nach der freien Überzeugung des Gerichts die Erledigung des Rechtsstreits verzögern würde und</LA></DD><DT>2.</DT><DD Font="normal"><LA>der Beteiligte die Verspätung nicht genügend entschuldigt und</LA></DD><DT>3.</DT><DD Font="normal"><LA>der Beteiligte über die Folgen einer Fristversäumung belehrt worden ist.</LA></DD></DL>Der Entschuldigungsgrund ist auf Verlangen des Gerichts glaubhaft zu machen. Satz 1 gilt nicht, wenn es mit geringem Aufwand möglich ist, den Sachverhalt auch ohne Mitwirkung des Beteiligten zu ermitteln.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 106a Abs. 3** (Zurückweisung von Erklärungen und Beweismitteln, die erst nach Ablauf einer nach Abs. 1 und 2 gesetzten Frist vorgebracht werden). The other parts are out of scope: § 106a Abs. 1 (Fristsetzung an den Kläger zur Angabe von Tatsachen) and Abs. 2 (Fristsetzung an einen Beteiligten für Tatsachen, Beweismittel, Urkunden und elektronische Dokumente). They appear here only as the source of the deadline in the trigger. The sentence on the glaubhaft machen des Entschuldigungsgrundes (Verlangen des Gerichts) is a procedural burden and is not modelled as an element.

The consequence (das Gericht kann zurückweisen und ohne weitere Ermittlungen entscheiden) is not an element. `Holds` means that the conditions of Abs. 3 are met and the consequence is open to the court. The text uses „kann“, so `Holds` does not state that the court must reject the submission.

| Element id | Words of the slice (Abs. 3) | Kind | Role |
|---|---|---|---|
| `verspaetet_vorgebracht` | „Erklärungen und Beweismittel, die erst nach Ablauf einer nach den Absätzen 1 und 2 gesetzten Frist vorgebracht werden“ | BOOL | `trigger` |
| `verzoegert_erledigung` | „ihre Zulassung nach der freien Überzeugung des Gerichts die Erledigung des Rechtsstreits verzögern würde“ (Nr. 1) | BOOL | condition in `holds` |
| `verspaetung_nicht_entschuldigt` | „der Beteiligte die Verspätung nicht genügend entschuldigt“ (Nr. 2) | BOOL | condition in `holds` |
| `belehrt_ueber_folgen` | „der Beteiligte über die Folgen einer Fristversäumung belehrt worden ist“ (Nr. 3) | BOOL | condition in `holds` |
| `geringer_aufwand_ohne_mitwirkung` | „Satz 1 gilt nicht, wenn es mit geringem Aufwand möglich ist, den Sachverhalt auch ohne Mitwirkung des Beteiligten zu ermitteln“ | BOOL | exception, negated in `holds` |

Notes on the mapping:
- Nr. 1 to Nr. 3 are joined by „und“ in the slice, so all three are required. The exception sentence is modelled as a fifth element that must be false for `Holds`. It is marked as an exception to „Satz 1“ in the slice. The reading that „Satz 1“ refers to the first sentence of Abs. 3 is the author's reading of the slice and is not confirmed by another source.
- The statute states no period in days, months or years and no euro amount. No integer element is used, so the rule has no boundary witness with integer thresholds. Its boundary is the exception element.

## Verdict rule

- **`Silent`:** `verspaetet_vorgebracht` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `verzoegert_erledigung`, `verspaetung_nicht_entschuldigt` and `belehrt_ueber_folgen` are true, and `geringer_aufwand_ohne_mitwirkung` is false.
- **`Negated`:** the trigger is true, but at least one of the three conditions is false, or the exception applies.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds eight cases: one Holds, one Silent without trigger, one Negated with no condition met, and one isolated flip per element from the Holds vector (the trigger flip gives Silent, the other four flips give Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `geringer_aufwand_ohne_mitwirkung` set to true, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/gericht.json` (Gericht, Vorsitz und Kammer) and `seats/beteiligter.json` (Beteiligter, Kläger oder anderer Verfahrensbeteiligter) map the same five core fields. The trigger question on each seat names both alternatives of the deadline source (Abs. 1 for the Kläger, Abs. 2 for a Beteiligter) and both kinds of late submission (Erklärungen and Beweismittel).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
