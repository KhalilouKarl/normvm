# FamFG § 68 — Gang des Beschwerdeverfahrens

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 68, 197459, 199796, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Hält das Gericht, dessen Beschluss angefochten wird, die Beschwerde für begründet, hat es ihr abzuhelfen; anderenfalls ist die Beschwerde unverzüglich dem Beschwerdegericht vorzulegen. Das Gericht ist zur Abhilfe nicht befugt, wenn die Beschwerde sich gegen eine Endentscheidung in einer Familiensache richtet.</P><P>(2) Das Beschwerdegericht hat zu prüfen, ob die Beschwerde an sich statthaft und ob sie in der gesetzlichen Form und Frist eingelegt ist. Mangelt es an einem dieser Erfordernisse, ist die Beschwerde als unzulässig zu verwerfen.</P><P>(3) Das Beschwerdeverfahren bestimmt sich im Übrigen nach den Vorschriften über das Verfahren im ersten Rechtszug. Das Beschwerdegericht kann von der Durchführung eines Termins, einer mündlichen Verhandlung oder einzelner Verfahrenshandlungen absehen, wenn diese bereits im ersten Rechtszug vorgenommen wurden und von einer erneuten Vornahme keine zusätzlichen Erkenntnisse zu erwarten sind.</P><P>(4) Das Beschwerdegericht kann die Beschwerde durch Beschluss einem seiner Mitglieder zur Entscheidung als Einzelrichter übertragen; § 526 der Zivilprozessordnung gilt mit der Maßgabe entsprechend, dass eine Übertragung auf einen Richter auf Probe ausgeschlossen ist. Zudem kann das Beschwerdegericht die persönliche Anhörung des Kindes durch Beschluss einem seiner Mitglieder als beauftragtem Richter übertragen, wenn es dies aus Gründen des Kindeswohls für sachgerecht hält oder das Kind offensichtlich nicht in der Lage ist, seine Neigungen und seinen Willen kundzutun. Gleiches gilt für die Verschaffung eines persönlichen Eindrucks von dem Kind.</P><P>(5) Absatz 3 Satz 2 und Absatz 4 Satz 1 finden keine Anwendung, wenn die Beschwerde ein Hauptsacheverfahren betrifft, in dem eine der folgenden Entscheidungen in Betracht kommt: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die teilweise oder vollständige Entziehung der Personensorge nach den §§ 1666 und 1666a des Bürgerlichen Gesetzbuchs,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Ausschluss des Umgangsrechts nach § 1684 des Bürgerlichen Gesetzbuchs oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">eine Verbleibensanordnung nach § 1632 Absatz 4 oder § 1682 des Bürgerlichen Gesetzbuchs.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 68 Abs. 2** (Prüfung durch das Beschwerdegericht: Statthaftigkeit, gesetzliche Form und Frist). Sentence 1 carries the conditions (`Das Beschwerdegericht hat zu prüfen, ob die Beschwerde an sich statthaft und ob sie in der gesetzlichen Form und Frist eingelegt ist.`). Sentence 2 (`Mangelt es an einem dieser Erfordernisse, ist die Beschwerde als unzulässig zu verwerfen.`) is the consequence; it is not an input element. `Holds` means that this consequence applies.

Out of scope: Abs. 1 (Abhilfe durch das Gericht des angefochtenen Beschlusses and the ban on Abhilfe for Endentscheidungen in Familiensachen), Abs. 3 (Verfahren im ersten Rechtszug, Absehen von Terminen), Abs. 4 (Einzelrichter, beauftragter Richter for the Anhörung des Kindes) and Abs. 5 (exceptions to Abs. 3 Satz 2 and Abs. 4 Satz 1).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `beschwerde_vorgelegt` (trigger) | BOOL | `Das Beschwerdegericht hat zu prüfen` (the Beschwerde is before the appellate court for this examination) | `beschwerdeVorgelegt` |
| `statthaft` | BOOL | `ob die Beschwerde an sich statthaft` | `statthaft` |
| `gesetzliche_form` | BOOL | `ob sie in der gesetzlichen Form ... eingelegt ist` (Form) | `gesetzlicheForm` |
| `gesetzliche_frist` | BOOL | `ob sie in der gesetzlichen ... Frist eingelegt ist` (Frist) | `gesetzlicheFrist` |

No element is an integer: the slice states no number of days, amount or rate for this subsection. The `Erfordernisse` of sentence 1 are modelled as three separate Boolean conditions because the statute names them as distinct requirements (Statthaftigkeit, Form, Frist). The elements are positive requirements. The statutory condition for rejection, `Mangelt es an einem dieser Erfordernisse`, is the negation of their conjunction and is encoded in `holds` as `not` of `all` of the three.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `statthaft`, `gesetzliche_form`, `gesetzliche_frist` fails (`holds` = `all` of the trigger and `not` of `all` three requirements). The appeal is rejected as inadmissible.
- **`Negated`:** the trigger holds and all three requirements are met. Abs. 2 does not lead to rejection.
- **`Silent`:** the trigger fails. The appeal is not before the appellate court for this examination, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS68`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same appeal with all requirements met (`Negated`) versus the same appeal with `statthaft` absent (`Holds`). Only `statthaft` differs.
- `holds_requires_defect`: `Holds` forces the trigger and at least one missing requirement.
- `silent_requires_no_review`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/beschwerdefuehrer.json` (Beschwerdeführer) and `seats/beschwerdegegner.json` (Beschwerdegegner). `tests/mirror_cases.json` holds seven cases: two `Holds` cases with a missing requirement, one `Negated` case with all requirements met, two `Silent` cases (trigger absent), and isolated flips for `statthaft`, `gesetzliche_form` and `gesetzliche_frist` from the all-met vector. Because the rejection condition is a disjunction of missing requirements, the isolated boundary flips start from the all-met vector (`Negated`), not from a `Holds` vector: flipping any one requirement to absent yields `Holds`, and flipping the trigger yields `Silent`.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts and therefore whether the consequence of Satz 2 applies. It does not model how the facts (filing date, form, statthaftigkeit) are established, the content of the decision on the Beschwerde, or the procedural consequences of a rejection.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
