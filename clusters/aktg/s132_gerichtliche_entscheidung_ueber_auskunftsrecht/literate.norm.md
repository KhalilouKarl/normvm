# AktG § 132 Abs. 2 — Antragsberechtigung für die gerichtliche Entscheidung über das Auskunftsrecht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 132, 307837, 309655, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Ob der Vorstand die Auskunft zu geben hat, entscheidet auf Antrag ausschließlich das Landgericht, in dessen Bezirk die Gesellschaft ihren Sitz hat.</P><P>(2) Antragsberechtigt ist jeder Aktionär, dem die verlangte Auskunft nicht gegeben worden ist, und, wenn über den Gegenstand der Tagesordnung, auf den sich die Auskunft bezog, Beschluß gefaßt worden ist, jeder in der Hauptversammlung erschienene Aktionär, der in der Hauptversammlung Widerspruch zur Niederschrift erklärt hat. Im Fall der virtuellen Hauptversammlung sind folgende elektronisch zugeschaltete Aktionäre antragsberechtigt: <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>jeder Aktionär, dem die verlangte Auskunft nicht gegeben worden ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA>jeder Aktionär, der Widerspruch im Wege elektronischer Kommunikation erklärt hat, wenn über den Gegenstand der Tagesordnung, auf den sich die Auskunft bezog, Beschluss gefasst worden ist.</LA></DD></DL>Der Antrag ist binnen zwei Wochen nach der Hauptversammlung zu stellen, in der die Auskunft abgelehnt worden ist.</P><P>(3) § 99 Abs. 1, 3 Satz 1, 2 und 4 bis 6 sowie Abs. 5 Satz 1 und 3 gilt entsprechend. Die Beschwerde findet nur statt, wenn das Landgericht sie in der Entscheidung für zulässig erklärt. § 70 Abs. 2 des Gesetzes über das Verfahren in Familiensachen und in den Angelegenheiten der freiwilligen Gerichtsbarkeit ist entsprechend anzuwenden.</P><P>(4) Wird dem Antrag stattgegeben, so ist die Auskunft auch außerhalb der Hauptversammlung zu geben. Aus der Entscheidung findet die Zwangsvollstreckung nach den Vorschriften der Zivilprozeßordnung statt.</P><P>(5) Das mit dem Verfahren befaßte Gericht bestimmt nach billigem Ermessen, welchem Beteiligten die Kosten des Verfahrens aufzuerlegen sind.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 132 Abs. 2** (Antragsberechtigung). Satz 1 names two alternatives for the applicant: (a) the shareholder to whom the requested information was not given, and (b) where a resolution was passed on the agenda item to which the information related, a shareholder who entered an objection for the minutes at the general meeting. Satz 2 extends the same alternatives to a virtual general meeting, where the objection is made by electronic communication. The final sentence of Abs. 2 sets the time limit for the application. The procedure in Abs. 1 (jurisdiction), Abs. 3 (application of § 99 and the complaint), Abs. 4 (performance outside the general meeting and enforcement) and Abs. 5 (allocation of costs) are out of scope.

| Element id | Kind | Words of the slice | Lean parameter |
|---|---|---|---|
| `antrag_gestellt` (trigger) | BOOL | `entscheidet auf Antrag` (Abs. 1); `Antragsberechtigt` (Abs. 2) | `antragGestellt` |
| `auskunft_nicht_gegeben` | BOOL | `jeder Aktionär, dem die verlangte Auskunft nicht gegeben worden ist` (Satz 1, first alternative; repeated in Satz 2 Nr. 1) | `auskunftNichtGegeben` |
| `beschluss_zum_tagesordnungspunkt` | BOOL | `wenn über den Gegenstand der Tagesordnung, auf den sich die Auskunft bezog, Beschluß gefaßt worden ist` (Satz 1, second alternative) | `beschlussZumTagesordnungspunkt` |
| `widerspruch_erklaert` | BOOL | `der in der Hauptversammlung erschienene Aktionär, der in der Hauptversammlung Widerspruch zur Niederschrift erklärt hat` (Satz 1); `jeder Aktionär, der Widerspruch im Wege elektronischer Kommunikation erklärt hat` (Satz 2 Nr. 2) | `widerspruchErklaert` |
| `antrag_binnen_zwei_wochen` | BOOL | `Der Antrag ist binnen zwei Wochen nach der Hauptversammlung zu stellen, in der die Auskunft abgelehnt worden ist.` | `antragBinnenZweiWochen` |

No element is an integer. The period `zwei Wochen` is stated in weeks, not in days, so it is a BOOL element (`innerhalb der Frist`). The consequence (`Antragsberechtigt ist`) is not an input element; `Holds` means that the conditions of Abs. 2 are met.

The first alternative of Satz 1 and the virtual-meeting variant in Satz 2 Nr. 1 share the element `auskunft_nicht_gegeben`. The Widerspruch element covers both the physical general meeting (Satz 1) and the electronic-communication variant of a virtual meeting (Satz 2 Nr. 2). Attendance at the meeting is not a separate element; it is part of the Satz 1 wording and is not modelled apart from the objection.

## Verdict rule

- **`Holds`:** `antrag_gestellt` holds, `antrag_binnen_zwei_wochen` holds, and either `auskunft_nicht_gegeben` holds or both `beschluss_zum_tagesordnungspunkt` and `widerspruch_erklaert` hold (`holds` = `all` of the trigger, the `any` of the two alternatives, and the time limit).
- **`Negated`:** the trigger holds but the time limit fails, or neither alternative is satisfied.
- **`Silent`:** the trigger fails. No application has been filed, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS132`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application, filed within the time limit, with the refusal present (`Holds`), versus the same application filed after the time limit (`Negated`). Only `antrag_binnen_zwei_wochen` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the time limit, and one of the two alternatives.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/antragsteller.json` (the applicant shareholder) and `seats/gesellschaft.json` (the company). `tests/mirror_cases.json` holds eight distinct vectors: two `Holds` vectors (one per alternative), `Negated` vectors, and `Silent` vectors. Every element has one isolated flip from a `Holds` vector: the trigger flip gives `Silent`, and each other flip gives `Negated`. The two alternatives are never both needed, so the flips for the second alternative start from the second `Holds` vector.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model the jurisdiction of the Landgericht (Abs. 1), the complaint procedure (Abs. 3), the enforcement or performance outside the general meeting (Abs. 4), the allocation of costs (Abs. 5), or whether a shareholder's information request was itself justified.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
