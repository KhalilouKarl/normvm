# ZPO § 233 — Wiedereinsetzung in den vorigen Stand

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 233, 370047, 370480, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>War eine Partei ohne ihr Verschulden verhindert, eine Notfrist oder die Frist zur Begründung der Berufung, der Revision, der Nichtzulassungsbeschwerde oder der Rechtsbeschwerde oder die Frist des § 234 Abs. 1 einzuhalten, so ist ihr auf Antrag Wiedereinsetzung in den vorigen Stand zu gewähren. Ein Fehlen des Verschuldens wird vermutet, wenn eine Rechtsbehelfsbelehrung unterblieben oder fehlerhaft ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 233 Satz 1** (Wiedereinsetzung in den vorigen Stand bei unverschuldeter Verhinderung an der Einhaltung einer Notfrist oder einer ausdrücklich genannten Frist). The second sentence (`Ein Fehlen des Verschuldens wird vermutet, …`, a presumption tied to the Rechtsbehelfsbelehrung) is out of scope and is not modelled. The consequence (`ist ihr … Wiedereinsetzung … zu gewähren`) is not an input element; `Holds` means that the conditions of Satz 1 are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `deadline_listed` (trigger) | BOOL | `eine Notfrist oder die Frist zur Begründung der Berufung, der Revision, der Nichtzulassungsbeschwerde oder der Rechtsbeschwerde oder die Frist des § 234 Abs. 1` | `deadlineListed` |
| `prevented_without_fault` | BOOL | `War eine Partei ohne ihr Verschulden verhindert, … einzuhalten` | `preventedWithoutFault` |
| `application_filed` | BOOL | `auf Antrag` | `applicationFiled` |

No element is an integer: the slice states no period, amount or count for this subsection. The enumeration of deadlines is modelled as one trigger element, because the sentence treats the listed deadlines as a single class of acts that the norm covers. The alternatives are listed in the seat question for that element.

## Verdict rule

- **`Holds`:** `deadline_listed`, `prevented_without_fault` and `application_filed` all hold (`holds` = `all` of the three).
- **`Negated`:** the listed deadline is in scope but the party's prevention without fault or the application is missing.
- **`Silent`:** the missed act is not a Notfrist or one of the listed deadlines. § 233 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS233`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same listed deadline and application, `Holds` with prevention without fault, versus `Negated` without it. Only `prevented_without_fault` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_unlisted_deadline`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (the party seeking restitution) and `seats/gegenpartei.json` (the opposing party). The trigger seat question lists every alternative named in the sentence. `tests/mirror_cases.json` holds six cases: `Holds`, `Silent` (unlisted deadline), `Negated` (own fault, no application, both missing), and the isolated flips from the `Holds` vector (trigger flip gives `Silent`; the other two flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Satz 1 are met in the input facts. It does not model the establishment of the facts (including what counts as Verschulden), the second sentence's presumption, the procedural steps of the Wiedereinsetzungsverfahren, or the time limit of § 234 Abs. 1 beyond its name.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
