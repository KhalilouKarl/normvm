# FGO § 116 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(fgo, § 116, 133106, 135240, 0ca08cc0abd790da04ce3d8f7707950c8e837234a28a50669a02118729abcafe) -->
```xml-slice
<Content><P>(1) Die Nichtzulassung der Revision kann durch Beschwerde angefochten werden.</P><P>(2) Die Beschwerde ist innerhalb eines Monats nach Zustellung des vollständigen Urteils bei dem Bundesfinanzhof einzulegen. Sie muss das angefochtene Urteil bezeichnen. Der Beschwerdeschrift soll eine Ausfertigung oder Abschrift des Urteils, gegen das Revision eingelegt werden soll, beigefügt werden. Satz 3 gilt nicht im Falle der elektronischen Beschwerdeeinlegung.</P><P>(3) Die Beschwerde ist innerhalb von zwei Monaten nach der Zustellung des vollständigen Urteils zu begründen. Die Begründung ist bei dem Bundesfinanzhof einzureichen. In der Begründung müssen die Voraussetzungen des § 115 Abs. 2 dargelegt werden. Die Begründungsfrist kann von dem Vorsitzenden auf einen vor ihrem Ablauf gestellten Antrag um einen weiteren Monat verlängert werden.</P><P>(4) Die Einlegung der Beschwerde hemmt die Rechtskraft des Urteils.</P><P>(5) Der Bundesfinanzhof entscheidet über die Beschwerde durch Beschluss. Der Beschluss soll kurz begründet werden; von einer Begründung kann abgesehen werden, wenn sie nicht geeignet ist, zur Klärung der Voraussetzungen beizutragen, unter denen eine Revision zuzulassen ist, oder wenn der Beschwerde stattgegeben wird. Mit der Ablehnung der Beschwerde durch den Bundesfinanzhof wird das Urteil rechtskräftig.</P><P>(6) Liegen die Voraussetzungen des § 115 Abs. 2 Nr. 3 vor, kann der Bundesfinanzhof in dem Beschluss das angefochtene Urteil aufheben und den Rechtsstreit zur anderweitigen Verhandlung und Entscheidung zurückverweisen.</P><P>(7) Wird der Beschwerde gegen die Nichtzulassung der Revision stattgegeben, so wird das Beschwerdeverfahren als Revisionsverfahren fortgesetzt, wenn nicht der Bundesfinanzhof das angefochtene Urteil nach Absatz 6 aufhebt; der Einlegung einer Revision durch den Beschwerdeführer bedarf es nicht. Mit der Zustellung der Entscheidung beginnt für den Beschwerdeführer die Revisionsbegründungsfrist, für die übrigen Beteiligten die Revisions- und die Revisionsbegründungsfrist. Auf Satz 1 und 2 ist in dem Beschluss hinzuweisen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 116 Abs. 3** (Begründung der Beschwerde gegen die Nichtzulassung der Revision). The other subsections of the verbatim slice are out of scope: Abs. 1 (Anfechtbarkeit), Abs. 2 (Einlegungsfrist, Form und Bezeichnung des Urteils), Abs. 4 (Hemmung der Rechtskraft), Abs. 5 (Entscheidung durch Beschluss), Abs. 6 (Zurückverweisung) and Abs. 7 (Fortsetzung als Revisionsverfahren).

| Element id | Kind | Slice words (Abs. 3) | Role |
|---|---|---|---|
| `beschwerde_eingelegt` | BOOL | "Die Beschwerde ist" (Satz 1) | E1, trigger |
| `begruendung_frist` | BOOL | "innerhalb von zwei Monaten nach der Zustellung des vollständigen Urteils zu begründen"; "Die Begründungsfrist kann von dem Vorsitzenden auf einen vor ihrem Ablauf gestellten Antrag um einen weiteren Monat verlängert werden." | E2 |
| `begruendung_bei_bfh` | BOOL | "Die Begründung ist bei dem Bundesfinanzhof einzureichen." | E3 |
| `darlegung_voraussetzungen` | BOOL | "In der Begründung müssen die Voraussetzungen des § 115 Abs. 2 dargelegt werden." | E4 |

Notes on the mapping:
- E1 takes the existence of a Beschwerde as a given fact. Its filing is governed by Abs. 2, which is out of scope.
- E2 covers both statutory alternatives: the two-month period, and the period extended by one further month on an application made before the period ends. The element is true when either applies.
- The periods are months, so they are BOOL elements and not integers.
- No element is a legal consequence. Abs. 4 (Hemmung der Rechtskraft) is not an element.

Verdict rule (`holds` = all four elements):
- **`Holds`:** E1 to E4 all hold.
- **`Negated`:** E1 holds and at least one of E2 to E4 fails.
- **`Silent`:** E1 fails. No Beschwerde is present, so Abs. 3 is not engaged.

Verified witnesses (`core.lean`): `silent_witness`, `negated_witness`, `holds_witness`; `boundary_witness` (the inputs differ only in E2, and the verdict moves from `Holds` to `Negated`); `holds_requires_all_elements` and `silent_requires_no_complaint` as general lemmas. `export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

Opposing seats: `seats/beschwerdefuehrer.json` and `seats/gegenpartei.json` each map the four core fields. The E2 questions name both alternatives. `tests/mirror_cases.json` holds seven cases: the `Holds` vector (C1); single flips of E2, E3 and E4 from the `Holds` vector, each `Negated` (C2 to C4); the E1 flip, `Silent` (C5); the all-false vector, `Silent` (C6); and a two-element failure of E2 and E4, `Negated` (C7).

## Scope and Context Fields

Only the four conditions of Abs. 3 are inputs. The content of § 115 Abs. 2 (the admission grounds) is referenced by Abs. 3 but is not modelled here. This cluster does not evaluate whether any admission ground is met. No court decision or commentary is quoted or used.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
