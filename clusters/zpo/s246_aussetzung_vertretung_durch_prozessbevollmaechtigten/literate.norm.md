# ZPO § 246 — Aussetzung bei Vertretung durch Prozessbevollmächtigten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 246, 380059, 380865, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Fand in den Fällen des Todes, des Verlustes der Prozessfähigkeit, des Wegfalls des gesetzlichen Vertreters, der Anordnung einer Nachlassverwaltung oder des Eintritts der Nacherbfolge (§§ 239, 241, 242) eine Vertretung durch einen Prozessbevollmächtigten statt, so tritt eine Unterbrechung des Verfahrens nicht ein; das Prozessgericht hat jedoch auf Antrag des Bevollmächtigten, in den Fällen des Todes und der Nacherbfolge auch auf Antrag des Gegners die Aussetzung des Verfahrens anzuordnen.</P><P>(2) Die Dauer der Aussetzung und die Aufnahme des Verfahrens richten sich nach den Vorschriften der §§ 239, 241 bis 243; in den Fällen des Todes und der Nacherbfolge ist die Ladung mit dem Schriftsatz, in dem sie beantragt ist, auch dem Bevollmächtigten zuzustellen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 246 Abs. 1** (Fortbestand der Vertretung durch einen Prozessbevollmächtigten bei Tod, Verlust der Prozessfähigkeit, Wegfall des gesetzlichen Vertreters, Nachlassverwaltung oder Nacherbfolge, mit Aussetzungspflicht auf Antrag). The first sentence of Abs. 1 carries the conditions of the rule. The consequence (no interruption, and the court orders the stay) is not an input.

Out of scope: Abs. 2 (duration of the stay, resumption, and service of the summons on the Bevollmächtigter). The cross-referenced provisions §§ 239, 241 bis 243 appear only as references and are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `qualifying_event` (trigger) | BOOL | `Fand in den Fällen des Todes, des Verlustes der Prozessfähigkeit, des Wegfalls des gesetzlichen Vertreters, der Anordnung einer Nachlassverwaltung oder des Eintritts der Nacherbfolge` | `qualifyingEvent` |
| `attorney_represented` | BOOL | `Fand … eine Vertretung durch einen Prozessbevollmächtigten statt` | `attorneyRepresented` |
| `application_made` | BOOL | `das Prozessgericht hat jedoch auf Antrag des Bevollmächtigten, in den Fällen des Todes und der Nacherbfolge auch auf Antrag des Gegners` | `applicationMade` |

No element is an integer: the slice states no amount, period or count for this subsection. The alternatives of `application_made` (Antrag des Bevollmächtigten; im Fall des Todes oder der Nacherbfolge zusätzlich Antrag des Gegners) are covered by the opposing seat questions. The element is true when an application of one of these two entitled persons is made. The core treats the event-specific restriction of the opponent's right as part of this fact and does not model it separately.

## Verdict rule

- **`Holds`:** `qualifying_event`, `attorney_represented` and `application_made` all hold (`holds` = `all` of the three).
- **`Negated`:** the trigger holds but at least one of `attorney_represented` and `application_made` fails.
- **`Silent`:** the trigger fails. None of the listed events occurred, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS246`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same event with attorney representation and an application, `Holds`, versus the same case without the application, `Negated`. Only `application_made` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_event`: `Silent` is reached only when no listed event occurred.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/bevollmaechtigter.json` (Prozessbevollmächtigter) and `seats/gegner.json` (Gegner). `tests/mirror_cases.json` holds seven cases: `Holds`; `Silent` with no event (all false, and a trigger flip from the `Holds` vector); `Negated` with no attorney and no application; and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 246 Abs. 1 are met in the input facts. It does not model whether the stay is granted in fact, the duration of the stay, the resumption of the proceedings, or the service of the summons under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
