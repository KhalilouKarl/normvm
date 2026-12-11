# FamFG § 138 — Beiordnung eines Rechtsanwalts

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 138, 287210, 287986, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Ist in einer Scheidungssache der Antragsgegner nicht anwaltlich vertreten, hat das Gericht ihm für die Scheidungssache und eine Kindschaftssache als Folgesache von Amts wegen zur Wahrnehmung seiner Rechte im ersten Rechtszug einen Rechtsanwalt beizuordnen, wenn diese Maßnahme nach der freien Überzeugung des Gerichts zum Schutz des Beteiligten unabweisbar erscheint; § 78c Abs. 1 und 3 der Zivilprozessordnung gilt entsprechend. Vor einer Beiordnung soll der Beteiligte persönlich angehört und dabei auch darauf hingewiesen werden, dass und unter welchen Voraussetzungen Familiensachen gleichzeitig mit der Scheidungssache verhandelt und entschieden werden können.</P><P>(2) Der beigeordnete Rechtsanwalt hat die Stellung eines Beistands.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 138 Abs. 1 Satz 1** (Beiordnung eines Rechtsanwalts für den Antragsgegner in einer Scheidungssache). The sentence `Ist in einer Scheidungssache der Antragsgegner nicht anwaltlich vertreten, … wenn diese Maßnahme nach der freien Überzeugung des Gerichts zum Schutz des Beteiligten unabweisbar erscheint` carries the conditions of the rule.

Out of scope: the consequence clause (`hat das Gericht ihm … einen Rechtsanwalt beizuordnen`, including `von Amts wegen` and the scope `für die Scheidungssache und eine Kindschaftssache als Folgesache … im ersten Rechtszug`); the cross-reference `§ 78c Abs. 1 und 3 der Zivilprozessordnung gilt entsprechend`; the hearing duty in Abs. 1 Satz 2 (`Vor einer Beiordnung soll der Beteiligte persönlich angehört …`); and Abs. 2 (`Der beigeordnete Rechtsanwalt hat die Stellung eines Beistands.`).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `divorce_case` (trigger) | BOOL | `in einer Scheidungssache` | `divorceCase` |
| `respondent_unrepresented` | BOOL | `der Antragsgegner nicht anwaltlich vertreten` | `respondentUnrepresented` |
| `appointment_indispensable` | BOOL | `nach der freien Überzeugung des Gerichts zum Schutz des Beteiligten unabweisbar erscheint` | `appointmentIndispensable` |

No element is an integer: the slice states no amount, period or count for this sentence. The consequence (`einen Rechtsanwalt beizuordnen`) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met and the appointment applies.

## Verdict rule

- **`Holds`:** `divorce_case`, `respondent_unrepresented` and `appointment_indispensable` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the matter is a Scheidungssache but at least one of the two further conditions fails. Example: `Negated` with the respondent represented (`factsRepresented`).
- **`Silent`:** the matter is not a Scheidungssache. § 138 Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS138`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same Scheidungssache with the respondent unrepresented and the appointment indispensable, `Holds`, versus the same case with the appointment not indispensable, `Negated`. Only `appointment_indispensable` differs.
- `holds_requires_all_elements`: `Holds` forces every condition of Satz 1.
- `silent_requires_no_divorce`: `Silent` is reached only when the matter is not a Scheidungssache.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). `tests/mirror_cases.json` holds six cases: `Holds`; `Negated` (multiple failures); `Silent` with the other two conditions true (trigger flip); `Silent` with all conditions false; and one isolated flip per non-trigger element from the `Holds` vector (`respondent_unrepresented` gives `Negated`, `appointment_indispensable` gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the court establishes the respondent's representation or its free assessment, the hearing under Satz 2, the scope of the appointment, or the procedural consequences of an appointment or its omission.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
