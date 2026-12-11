# StBerG § 58 — Tätigkeit als Angestellter

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 58, 216681, 220459, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>Steuerberater und Steuerbevollmächtigte dürfen ihren Beruf als Angestellte einer Person oder Vereinigung im Sinne des § 3 Satz 1 ausüben. Sie dürfen ferner tätig werden <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">als Leitung oder als Angestellte von genossenschaftlichen Prüfungsverbänden, genossenschaftlichen Treuhandstellen oder überörtlichen Prüfungseinrichtungen für Körperschaften und Anstalten des öffentlichen Rechts,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">als Leitung von Buchstellen oder von Beratungsstellen der Lohnsteuerhilfevereine,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">als Angestellte von Buchstellen oder von Beratungsstellen der Lohnsteuerhilfevereine, wenn die Buchstelle, die jeweilige Geschäftsstelle der Buchstelle oder die Beratungsstelle von einem Steuerberater oder Steuerbevollmächtigten geleitet wird,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">als Angestellte von Genossenschaften oder anderen Personenvereinigungen,<DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">deren Mitglieder ausschließlich Personen und Gesellschaften im Sinne des § 3 sind und</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">deren Zweck ausschließlich der Betrieb von Einrichtungen zur Unterstützung der Mitglieder bei der Ausübung ihres Berufs ist,</LA></DD></DL></LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">als Angestellte von Berufskammern der in § 50 Absatz 1 Satz 1 genannten Berufe,</LA></DD><DT>5a.</DT><DD Font="normal"><LA Size="normal">als Angestellte, wenn sie im Rahmen des Angestelltenverhältnisses Tätigkeiten im Sinne des § 33 wahrnehmen. Dies gilt nicht, wenn hierdurch die Pflicht zur unabhängigen und eigenverantwortlichen Berufsausübung beeinträchtigt wird. Der Steuerberater oder Steuerbevollmächtigte darf für einen Auftraggeber, dem er auf Grund eines ständigen Dienst- oder ähnlichen Beschäftigungsverhältnisses seine Arbeitszeit und -kraft zur Verfügung stellen muss, nicht in seiner Eigenschaft als Steuerberater oder Steuerbevollmächtigter tätig werden. Bei Mandatsübernahme hat der Steuerberater oder Steuerbevollmächtigte den Mandanten auf seine Angestelltentätigkeit hinzuweisen. § 57 Abs. 4 Nr. 2 Satz 2 bleibt unberührt,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">als Angestellte von ausländischen Berufsangehörigen, die ihre berufliche Niederlassung im Ausland haben, wenn diese den in § 50 Absatz 1 Satz 1 genannten vergleichbar sind und die Voraussetzungen für die Berufsausübung den Anforderungen dieses Gesetzes im wesentlichen entsprechen; für Angestellte von Vereinigungen mit Sitz im Ausland gilt dies nur, soweit es sich um Vereinigungen handelt, deren Vorstandsmitglieder, Geschäftsführer, persönlich haftende Gesellschafter, Mitglieder oder sonstige Anteilseigner mehrheitlich Personen sind, die im Ausland einen den in § 3 Satz 1 Nummer 1 genannten Berufen in der Ausbildung und den Befugnissen vergleichbaren Beruf ausüben und bei denen die Voraussetzungen für die Berufsausübung den Anforderungen dieses Gesetzes im Wesentlichen entsprechen,</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">als Geschäftsführer oder als Angestellte einer europäischen wirtschaftlichen Interessenvereinigung, wenn alle Geschäftsführer und alle Mitglieder Angehörige europäischer steuerberatender, wirtschaftsprüfender oder rechtsberatender Berufe sind,</LA></DD><DT>8.</DT><DD Font="normal"><LA Size="normal">als Angestellte des Bundesamts für Wirtschaft und Ausfuhrkontrolle, soweit es sich um eine Tätigkeit bei der Abschlussprüferaufsichtsstelle handelt. § 59 steht dem nicht entgegen.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 58 Abs. 1 Satz 2 Nr. 4** (Tätigkeit als Angestellte von Genossenschaften oder anderen Personenvereinigungen, lit. a und lit. b). The slice contains a single paragraph; its second sentence (`Sie dürfen ferner tätig werden` with the numbered list) is the operative enumeration, and only item 4 with its sub-items a) and b) is modelled. Items 1 to 3, 5, 5a, 6, 7 and 8 are out of scope, as are the cross-references to § 3 Satz 1, § 33, § 50 Absatz 1 Satz 1, § 57 Abs. 4 Nr. 2 Satz 2 and § 59, which appear only as cross-references. The reference to § 3 inside lit. a enters only as the Boolean condition `members_only_eligible`.

The permission itself (`dürfen … tätig werden`) is the consequence and is not an input element. `Holds` means that the conditions of Nr. 4 are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `employer_cooperative_or_association` (trigger) | BOOL | `als Angestellte von Genossenschaften oder anderen Personenvereinigungen,` (Nr. 4) | `employerCooperativeOrAssociation` |
| `members_only_eligible` | BOOL | `deren Mitglieder ausschließlich Personen und Gesellschaften im Sinne des § 3 sind` (lit. a) | `membersOnlyEligible` |
| `purpose_support_facilities_only` | BOOL | `deren Zweck ausschließlich der Betrieb von Einrichtungen zur Unterstützung der Mitglieder bei der Ausübung ihres Berufs ist` (lit. b) | `purposeSupportFacilitiesOnly` |

No element is an integer: the slice states no amount, period or count for this item. The two sub-items are joined by `und` in the text, so both are required.

## Verdict rule

- **`Holds`:** the trigger holds, `members_only_eligible` holds and `purpose_support_facilities_only` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of lit. a or lit. b fails.
- **`Silent`:** the trigger fails. The employer is not a cooperative or other association of persons, so Nr. 4 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS58`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same employer with lit. a and lit. b met, `Holds`, versus the same employer with lit. b unmet, `Negated`. Only `purpose_support_facilities_only` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both sub-items.
- `silent_requires_no_employer`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/angestellter.json` (angestellte Steuerberaterin oder angestellter Steuerberater) and `seats/fachaufsicht.json` (Fachaufsicht der Berufskammer). `tests/mirror_cases.json` holds seven cases: `Holds`, two `Negated` cases (multiple failures, and one isolated flip per sub-item), `Silent` (trigger absent, all false), an isolated trigger flip from the `Holds` vector (`Silent`), and a mixed `Silent` case with the trigger absent.

## Scope and limits

The verdict only states whether the conditions of § 58 Abs. 1 Satz 2 Nr. 4 are met in the input facts. It does not model the other enumerated employment cases, the Berufspflichten that apply to employed persons, or the consequences of a verdict for any individual.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
