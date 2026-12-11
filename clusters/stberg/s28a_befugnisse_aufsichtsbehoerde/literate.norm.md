# StBerG § 28a — Befugnisse der Aufsichtsbehörde

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 28a, 126161, 128353, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Die mit der Aufsicht betrauten Amtsträger der Aufsichtsbehörde sind berechtigt, die Geschäftsräume der Lohnsteuerhilfevereine während der üblichen Geschäfts- und Arbeitszeiten zu betreten, um Prüfungen vorzunehmen oder sonstige Feststellungen zu treffen, die zur Ausübung der Aufsicht erforderlich sind. Eine Prüfung ist auch in den Geschäftsräumen der Vorstandsmitglieder des Lohnsteuerhilfevereins und derjenigen Personen zulässig, derer sich der Lohnsteuerhilfeverein bei der Hilfeleistung in Steuersachen bedient.</P><P>(2) Die von der Prüfung nach Absatz 1 Betroffenen haben den mit der Prüfung betrauten Amtsträgern auf Verlangen Auskunft zu erteilen sowie Handakten und Geschäftsdokumente des Lohnsteuerhilfevereins vorzulegen, soweit dies zur Durchführung der Maßnahmen nach Absatz 1 erforderlich ist. § 28 Absatz 2 gilt entsprechend.</P><P>(3) Liegen der Aufsichtsbehörde Hinweise vor, die ernsthafte Zweifel daran begründen, dass die Leitung einer Beratungsstelle die Voraussetzungen des § 20 Absatz 2 und 3 erfüllt oder dass in einer Beratungsstelle die in § 22 bezeichneten Pflichten eingehalten werden, so sind der Lohnsteuerhilfeverein und die Leitung der Beratungsstelle hierzu zu hören. Im Fall von Pflichtverletzungen ist die Möglichkeit einzuräumen, innerhalb einer angemessenen, von der Aufsichtsbehörde zu bestimmenden Frist einen gesetzmäßigen Zustand herbeizuführen.</P><P>(4) Ist für eine Beratungsstelle keine Leitung bestellt, so ist der Lohnsteuerhilfeverein zu hören und ihm die Möglichkeit einzuräumen, innerhalb einer angemessenen, von der Aufsichtsbehörde zu bestimmenden Frist eine Leitung zu bestellen.</P><P>(5) Die Aufsichtsbehörde kann die Schließung einer Beratungsstelle anordnen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">für diese keine Leitung bestellt ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">deren Leitung die Voraussetzungen des § 20 Absatz 2 oder 3 nicht erfüllt oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">in dieser die Einhaltung der Pflichten nach § 22 nicht gewährleistet ist.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 28a Abs. 2** (Auskunfts- und Vorlagepflicht der von der Prüfung nach Abs. 1 Betroffenen). The rule's conditions are the words `Die von der Prüfung nach Absatz 1 Betroffenen`, `auf Verlangen` and `soweit dies zur Durchführung der Maßnahmen nach Absatz 1 erforderlich ist`. The duty itself (`Auskunft zu erteilen sowie Handakten und Geschäftsdokumente … vorzulegen`) is the legal consequence and is not an input element. The second sentence (`§ 28 Absatz 2 gilt entsprechend.`) is a cross-reference and is not modelled.

Out of scope: Abs. 1 (powers of entry and inspection), Abs. 3 (hearing and remedy periods), Abs. 4 (appointment of a management) and Abs. 5 (closure of a Beratungsstelle, whose conditions are a disjunction and are therefore not used here). The content of § 28 Absatz 2 is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `pruefung_betroffen` (trigger) | BOOL | `Die von der Prüfung nach Absatz 1 Betroffenen` | `pruefungBetroffen` |
| `auf_verlangen` | BOOL | `auf Verlangen` | `aufVerlangen` |
| `erforderlich_zur_durchfuehrung` | BOOL | `soweit dies zur Durchführung der Maßnahmen nach Absatz 1 erforderlich ist` | `erforderlichZurDurchfuehrung` |

No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** the trigger holds, `auf_verlangen` holds and `erforderlich_zur_durchfuehrung` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the request or the necessity is absent.
- **`Silent`:** the trigger fails. The person is not affected by an inspection under Abs. 1, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS28a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same person with request and necessity present, `Holds`, versus the same person without a request, `Negated`. Only `auf_verlangen` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_inspection`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/aufsichtsbehoerde.json` (Aufsichtsbehörde) and `seats/lohnsteuerhilfeverein.json` (Lohnsteuerhilfeverein). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (multiple failures), `Silent` (not affected, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the request and necessity flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, the scope of the information or documents to be produced, or the procedural consequences of a request.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
