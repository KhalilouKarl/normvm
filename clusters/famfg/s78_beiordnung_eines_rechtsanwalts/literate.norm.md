# FamFG § 78 — Beiordnung eines Rechtsanwalts

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 78, 213830, 214913, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Ist eine Vertretung durch einen Rechtsanwalt vorgeschrieben, wird dem Beteiligten ein zur Vertretung bereiter Rechtsanwalt seiner Wahl beigeordnet.</P><P>(2) Ist eine Vertretung durch einen Rechtsanwalt nicht vorgeschrieben, wird dem Beteiligten auf seinen Antrag ein zur Vertretung bereiter Rechtsanwalt seiner Wahl beigeordnet, wenn wegen der Schwierigkeit der Sach- und Rechtslage die Vertretung durch einen Rechtsanwalt erforderlich erscheint.</P><P>(3) Ein nicht in dem Bezirk des Verfahrensgerichts niedergelassener Rechtsanwalt kann nur beigeordnet werden, wenn hierdurch besondere Kosten nicht entstehen.</P><P>(4) Wenn besondere Umstände dies erfordern, kann dem Beteiligten auf seinen Antrag ein zur Vertretung bereiter Rechtsanwalt seiner Wahl zur Wahrnehmung eines Termins zur Beweisaufnahme vor dem ersuchten Richter oder zur Vermittlung des Verkehrs mit dem Verfahrensbevollmächtigten beigeordnet werden.</P><P>(5) Findet der Beteiligte keinen zur Vertretung bereiten Anwalt, ordnet der Vorsitzende ihm auf Antrag einen Rechtsanwalt bei.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 78 Abs. 2** (Beiordnung eines Rechtsanwalts, wenn eine Vertretung durch einen Rechtsanwalt nicht vorgeschrieben ist). Sentence 1 of Abs. 2 carries the conditions of the rule (`Ist eine Vertretung durch einen Rechtsanwalt nicht vorgeschrieben, wird dem Beteiligten auf seinen Antrag ein zur Vertretung bereiter Rechtsanwalt seiner Wahl beigeordnet, wenn wegen der Schwierigkeit der Sach- und Rechtslage die Vertretung durch einen Rechtsanwalt erforderlich erscheint.`).

Out of scope: Abs. 1 (mandatory representation, which yields `Silent` here), Abs. 3 (location of the lawyer and extra costs), Abs. 4 (appointment for a witness hearing or liaison), Abs. 5 (appointment by the presiding judge when no lawyer is willing). Their conditions are not elements of this verdict.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `representation_not_mandatory` (trigger) | BOOL | `Ist eine Vertretung durch einen Rechtsanwalt nicht vorgeschrieben` | `representationNotMandatory` |
| `application_filed` | BOOL | `auf seinen Antrag` | `applicationFiled` |
| `difficulty_requires_lawyer` | BOOL | `wegen der Schwierigkeit der Sach- und Rechtslage die Vertretung durch einen Rechtsanwalt erforderlich erscheint` | `difficultyRequiresLawyer` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`beigeordnet`) is not an input element. `Holds` means that the conditions of Abs. 2 are met. The qualifier `zur Vertretung bereiter Rechtsanwalt seiner Wahl` describes the object of the consequence and is not modelled as a condition.

## Verdict rule

- **`Holds`:** the trigger holds, `application_filed` holds and `difficulty_requires_lawyer` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the application or the difficulty condition is absent.
- **`Silent`:** the trigger fails, i.e. representation by a lawyer is mandatory. Abs. 2 is not engaged; Abs. 1 governs.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS78`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same proceeding with all conditions met, `Holds`, versus the same proceeding without an application, `Negated`. Only `application_filed` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the application and the difficulty condition.
- `silent_requires_not_mandatory`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Beteiligter, applicant for the appointment) and `seats/verfahrensgericht.json` (court of the proceeding). `tests/mirror_cases.json` holds seven cases: `Holds`, two single-failure `Negated` cases (no application; no difficulty), a multiple-failure `Negated` case, two `Silent` cases (representation mandatory, all false) and one further `Silent` case with only the difficulty condition true. The isolated flips from the `Holds` vector are `Negated` (application, difficulty) and `Silent` (trigger).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, the amount or scope of the appointment, the choice of lawyer, or any consequence of the appointment for costs.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
