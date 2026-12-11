# FamGKG § 21 — Kostenschuldner in Antragsverfahren, Vergleich

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famgkg, § 21, 38526, 39629, 2e8974b9acf3e4e385f40006eedf66e534651a482eab424d85894f6d456c9cd3) -->
```xml-slice
<Content><P>(1) In Verfahren, die nur durch Antrag eingeleitet werden, schuldet die Kosten, wer das Verfahren des Rechtszugs beantragt hat. Dies gilt nicht <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">für den ersten Rechtszug in Gewaltschutzsachen und in Verfahren nach dem EU-Gewaltschutzverfahrensgesetz,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">im Verfahren auf Erlass einer gerichtlichen Anordnung auf Rückgabe des Kindes oder über das Recht zum persönlichen Umgang nach dem Internationalen Familienrechtsverfahrensgesetz,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">für einen Minderjährigen in Verfahren, die seine Person betreffen, und</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">für einen Verfahrensbeistand.</LA></DD></DL>Im Verfahren, das gemäß § 700 Abs. 3 der Zivilprozessordnung dem Mahnverfahren folgt, schuldet die Kosten, wer den Vollstreckungsbescheid beantragt hat.</P><P>(2) Die Gebühr für den Abschluss eines gerichtlichen Vergleichs schuldet jeder, der an dem Abschluss beteiligt ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 21 Abs. 1 Satz 1 und Satz 2** (Kostenschuldner in Verfahren, die nur durch Antrag eingeleitet werden, mit den Ausnahmen Nr. 1 bis 4). The other parts are out of scope: the Mahnverfahren sentence in Abs. 1 (Vollstreckungsbescheid nach § 700 Abs. 3 ZPO) and § 21 Abs. 2 (Gebühr für den Abschluss eines gerichtlichen Vergleichs). The legal consequence (die Kosten schuldet, wer das Verfahren beantragt hat) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `nur_durch_antrag_eingeleitet` | „In Verfahren, die nur durch Antrag eingeleitet werden“ | BOOL | `trigger` |
| `verfahren_beantragt` | „wer das Verfahren des Rechtszugs beantragt hat“ | BOOL | condition in `holds` |
| `ausnahme_nr_1_bis_4` | „Dies gilt nicht“ with the list Nr. 1 („für den ersten Rechtszug in Gewaltschutzsachen und in Verfahren nach dem EU-Gewaltschutzverfahrensgesetz“), Nr. 2 („im Verfahren auf Erlass einer gerichtlichen Anordnung auf Rückgabe des Kindes oder über das Recht zum persönlichen Umgang nach dem Internationalen Familienrechtsverfahrensgesetz“), Nr. 3 („für einen Minderjährigen in Verfahren, die seine Person betreffen“), Nr. 4 („für einen Verfahrensbeistand“) | BOOL | negated condition in `holds` |

The slice states no number in Abs. 1 and no euro amount, so no integer element is used. The four exceptions Nr. 1 to 4 are one Boolean element, because they all state the same exception from the same sentence. Each alternative is asked separately in the seat questions.

## Verdict rule

- **`Silent`:** `nur_durch_antrag_eingeleitet` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `verfahren_beantragt` is true, and `ausnahme_nr_1_bis_4` is false.
- **`Negated`:** the trigger is true, and either the person did not apply for the procedure, or an exception Nr. 1 to 4 applies.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Negated from the isolated flips of `verfahren_beantragt` and `ausnahme_nr_1_bis_4`, one further Negated, and two Silent (one from the isolated flip of the trigger, one with all elements false).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `ausnahme_nr_1_bis_4` set to true, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/antragsteller.json` (die Person, die das Verfahren beantragt hat) and `seats/gegenseite.json` (die Gegenseite des Verfahrens) map the same three core fields. The trigger question names the case that the procedure is initiated only by application. The exception question names all four alternatives of Nr. 1 to 4 (Gewaltschutzsachen and EU-Gewaltschutzverfahrensgesetz, Rückgabe des Kindes or Umgang, Minderjähriger in seine Person betreffenden Verfahren, Verfahrensbeistand).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
