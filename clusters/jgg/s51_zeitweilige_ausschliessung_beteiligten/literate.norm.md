# JGG § 51 — Zeitweilige Ausschließung von Beteiligten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(jgg, § 51, 133801, 138004, 5049ffa276569e6e739d22458f55635219f467c2c1d84c2f1c70d6ed332eac85) -->
```xml-slice
<Content><P>(1) Der Vorsitzende soll den Angeklagten für die Dauer solcher Erörterungen von der Verhandlung ausschließen, aus denen Nachteile für die Erziehung entstehen können. Er hat ihn von dem, was in seiner Abwesenheit verhandelt worden ist, zu unterrichten, soweit es für seine Verteidigung erforderlich ist.</P><P>(2) Der Vorsitzende kann auch Erziehungsberechtigte und gesetzliche Vertreter des Angeklagten von der Verhandlung ausschließen, soweit <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">erhebliche erzieherische Nachteile drohen, weil zu befürchten ist, dass durch die Erörterung der persönlichen Verhältnisse des Angeklagten in ihrer Gegenwart eine erforderliche künftige Zusammenarbeit zwischen den genannten Personen und der Jugendgerichtshilfe bei der Umsetzung zu erwartender jugendgerichtlicher Sanktionen in erheblichem Maße erschwert wird,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">sie verdächtig sind, an der Verfehlung des Angeklagten beteiligt zu sein, oder soweit sie wegen einer Beteiligung verurteilt sind,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">eine Gefährdung des Lebens, des Leibes oder der Freiheit des Angeklagten, eines Zeugen oder einer anderen Person oder eine sonstige erhebliche Beeinträchtigung des Wohls des Angeklagten zu besorgen ist,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">zu befürchten ist, dass durch ihre Anwesenheit die Ermittlung der Wahrheit beeinträchtigt wird, oder</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Umstände aus dem persönlichen Lebensbereich eines Verfahrensbeteiligten, Zeugen oder durch eine rechtswidrige Tat Verletzten zur Sprache kommen, deren Erörterung in ihrer Anwesenheit schutzwürdige Interessen verletzen würde, es sei denn, das Interesse der Erziehungsberechtigten und gesetzlichen Vertreter an der Erörterung dieser Umstände in ihrer Gegenwart überwiegt.</LA></DD></DL>Der Vorsitzende kann in den Fällen des Satzes 1 Nr. 3 bis 5 auch Erziehungsberechtigte und gesetzliche Vertreter des Verletzten von der Verhandlung ausschließen, im Fall der Nummer 3 auch dann, wenn eine sonstige erhebliche Beeinträchtigung des Wohls des Verletzten zu besorgen ist. Erziehungsberechtigte und gesetzliche Vertreter sind auszuschließen, wenn die Voraussetzungen des Satzes 1 Nr. 5 vorliegen und der Ausschluss von der Person, deren Lebensbereich betroffen ist, beantragt wird. Satz 1 Nr. 5 gilt nicht, soweit die Personen, deren Lebensbereiche betroffen sind, in der Hauptverhandlung dem Ausschluss widersprechen.</P><P>(3) § 177 des Gerichtsverfassungsgesetzes gilt entsprechend.</P><P>(4) In den Fällen des Absatzes 2 ist vor einem Ausschluss auf ein einvernehmliches Verlassen des Sitzungssaales hinzuwirken. Der Vorsitzende hat die Erziehungsberechtigten und gesetzlichen Vertreter des Angeklagten, sobald diese wieder anwesend sind, in geeigneter Weise von dem wesentlichen Inhalt dessen zu unterrichten, was während ihrer Abwesenheit ausgesagt oder sonst verhandelt worden ist.</P><P>(5) Der Ausschluss von Erziehungsberechtigten und gesetzlichen Vertretern nach den Absätzen 2 und 3 ist auch zulässig, wenn sie zum Beistand (§ 69) bestellt sind.</P><P>(6) Werden die Erziehungsberechtigten und die gesetzlichen Vertreter für einen nicht unerheblichen Teil der Hauptverhandlung ausgeschlossen, so ist für die Dauer ihres Ausschlusses von dem Vorsitzenden einer anderen für den Schutz der Interessen des Jugendlichen geeigneten volljährigen Person die Anwesenheit zu gestatten. Dem Jugendlichen soll Gelegenheit gegeben werden, eine volljährige Person seines Vertrauens zu bezeichnen. Die anwesende andere geeignete Person erhält in der Hauptverhandlung auf Verlangen das Wort. Wird keiner sonstigen anderen Person nach Satz 1 die Anwesenheit gestattet, muss ein für die Betreuung des Jugendlichen in dem Jugendstrafverfahren zuständiger Vertreter der Jugendhilfe anwesend sein.</P><P>(7) Sind in der Hauptverhandlung keine Erziehungsberechtigten und keine gesetzlichen Vertreter anwesend, weil sie binnen angemessener Frist nicht erreicht werden konnten, so gilt Absatz 6 entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 51 Abs. 2 Satz 1** (Ausschluss von Erziehungsberechtigten und gesetzlichen Vertretern des Angeklagten von der Verhandlung, soweit einer der Ausschlussgründe Nr. 1 bis 5 vorliegt). Out of scope: Abs. 1 (Ausschluss des Angeklagten und Unterrichtungspflicht), Abs. 2 Satz 2 (Ausschluss wegen Nr. 3 bis 5 bei Erziehungsberechtigten des Verletzten), Abs. 2 Satz 3 (zwingender Ausschluss bei Nr. 5 auf Antrag) und Satz 4 (Widerspruch), Abs. 3 (Verweis auf § 177 GVG), Abs. 4 bis 7 (Verfahrensfolgen, Anwesenheit anderer Personen). The legal consequence („kann … ausschließen“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 2 Satz 1) | Kind | Role |
|---|---|---|---|
| `erziehungsberechtigt_oder_vertreter` | „Erziehungsberechtigte und gesetzliche Vertreter des Angeklagten“ | BOOL | `trigger` |
| `nr1_erzieherische_nachteile` | „erhebliche erzieherische Nachteile drohen, weil zu befürchten ist, dass … eine erforderliche künftige Zusammenarbeit … erschwert wird“ (Nr. 1) | BOOL | alternative in `holds` (any) |
| `nr2_beteiligung_verdacht_oder_verurteilung` | „sie verdächtig sind, an der Verfehlung des Angeklagten beteiligt zu sein, oder soweit sie wegen einer Beteiligung verurteilt sind“ (Nr. 2) | BOOL | alternative in `holds` (any) |
| `nr3_gefaehrdung_oder_wohlbeeintraechtigung` | „eine Gefährdung des Lebens, des Leibes oder der Freiheit des Angeklagten, eines Zeugen oder einer anderen Person oder eine sonstige erhebliche Beeinträchtigung des Wohls des Angeklagten zu besorgen ist“ (Nr. 3) | BOOL | alternative in `holds` (any) |
| `nr4_ermittlung_der_wahrheit` | „zu befürchten ist, dass durch ihre Anwesenheit die Ermittlung der Wahrheit beeinträchtigt wird“ (Nr. 4) | BOOL | alternative in `holds` (any) |
| `nr5_persoenlicher_lebensbereich` | „Umstände aus dem persönlichen Lebensbereich eines Verfahrensbeteiligten, Zeugen oder durch eine rechtswidrige Tat Verletzten zur Sprache kommen, deren Erörterung in ihrer Anwesenheit schutzwürdige Interessen verletzen würde, es sei denn, das Interesse … überwiegt“ (Nr. 5) | BOOL | alternative in `holds` (any) |

Design notes:
- The trigger is the statute's own scope words (Erziehungsberechtigte und gesetzliche Vertreter des Angeklagten). No presupposition element (Vorsitzender, Verhandlung) is used.
- Nr. 2 and Nr. 3 each contain two alternatives joined by „oder“. Each is kept as one element, so one fact is not split into two elements; the seats name both alternatives.
- The „es sei denn“ exception of Nr. 5 is folded into the Nr. 5 element as a negative condition (the parents' interest does not outweigh). It applies only to Nr. 5.
- The six-element limit is reached. The Nr. 5 Satz 4 rule (Widerspruch der betroffenen Personen) and the Satz 2 extension to Erziehungsberechtigte des Verletzten are not modelled.
- The slice states no number, so no integer element is used.

## Verdict rule

- **`Silent`:** `erziehungsberechtigt_oder_vertreter` is false. The rule is not engaged.
- **`Holds`:** the trigger is true and at least one of `nr1` to `nr5` is true.
- **`Negated`:** the trigger is true and none of `nr1` to `nr5` is true.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds nine cases: six Holds (one per single ground, one with all grounds), one Negated, two Silent. The isolated boundary for the trigger is C1 → C8 (Silent). For each ground, the isolated boundary is its single-ground Holds case (C1 to C5) flipped to C7 (Negated). The trigger and Nr. 1 boundary are therefore covered together with the other grounds.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case with Nr. 1 and the same case with Nr. 1 set to false, which gives Negated.
- `holds_requires_trigger_and_ground` as a general lemma: Holds forces the trigger and at least one of Nr. 1 to Nr. 5.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/vorsitz.json` (Vorsitz der Hauptverhandlung, deciding on the exclusion) and `seats/erziehungsberechtigte.json` (Erziehungsberechtigte und gesetzliche Vertreter, affected) map the same six core fields. The trigger question on each seat names the parent and legal guardian alternatives. Nr. 2 names both „verdächtig“ and „verurteilt“. Nr. 3 names both „Gefährdung“ and „sonstige erhebliche Beeinträchtigung“. Nr. 5 names the „es sei denn“ exception.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
