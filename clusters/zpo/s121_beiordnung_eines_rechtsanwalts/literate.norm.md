# ZPO § 121 — Beiordnung eines Rechtsanwalts

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 121, 257260, 258295, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Ist eine Vertretung durch Anwälte vorgeschrieben, wird der Partei ein zur Vertretung bereiter Rechtsanwalt ihrer Wahl beigeordnet.</P><P>(2) Ist eine Vertretung durch Anwälte nicht vorgeschrieben, wird der Partei auf ihren Antrag ein zur Vertretung bereiter Rechtsanwalt ihrer Wahl beigeordnet, wenn die Vertretung durch einen Rechtsanwalt erforderlich erscheint oder der Gegner durch einen Rechtsanwalt vertreten ist.</P><P>(3) Ein nicht in dem Bezirk des Prozessgerichts niedergelassener Rechtsanwalt kann nur beigeordnet werden, wenn dadurch weitere Kosten nicht entstehen.</P><P>(4) Wenn besondere Umstände dies erfordern, kann der Partei auf ihren Antrag ein zur Vertretung bereiter Rechtsanwalt ihrer Wahl zur Wahrnehmung eines Termins zur Beweisaufnahme vor dem ersuchten Richter oder zur Vermittlung des Verkehrs mit dem Prozessbevollmächtigten beigeordnet werden.</P><P>(5) Findet die Partei keinen zur Vertretung bereiten Anwalt, ordnet der Vorsitzende ihr auf Antrag einen Rechtsanwalt bei.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 121 Abs. 2** (Beiordnung eines Rechtsanwalts, wenn eine Vertretung durch Anwälte nicht vorgeschrieben ist). The rule is: `Ist eine Vertretung durch Anwälte nicht vorgeschrieben, wird der Partei auf ihren Antrag ein zur Vertretung bereiter Rechtsanwalt ihrer Wahl beigeordnet, wenn die Vertretung durch einen Rechtsanwalt erforderlich erscheint oder der Gegner durch einen Rechtsanwalt vertreten ist.`

Out of scope: Abs. 1 (mandatory representation, which is the reason the trigger is absent), Abs. 3 (counsel outside the court district, only where no further costs arise), Abs. 4 (counsel for an evidence hearing or liaison with the party's counsel), and Abs. 5 (assignment by the presiding judge where the party finds no counsel willing to represent).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `representation_not_mandatory` (trigger) | BOOL | `Ist eine Vertretung durch Anwälte nicht vorgeschrieben` (Abs. 2) | `representationNotMandatory` |
| `party_applied` | BOOL | `wird der Partei auf ihren Antrag` (Abs. 2) | `partyApplied` |
| `lawyer_necessary_or_opposing_represented` | BOOL | `wenn die Vertretung durch einen Rechtsanwalt erforderlich erscheint oder der Gegner durch einen Rechtsanwalt vertreten ist` (Abs. 2) | `lawyerNecessaryOrOpposingRepresented` |

The third element is one condition with two statutory alternatives joined by `oder`. It is modelled as a single BOOL so that each element can be flipped in isolation. The seat questions cover both alternatives.

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`wird ... beigeordnet`) is not an input element. `Holds` means that the conditions of Abs. 2 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `party_applied` holds and `lawyer_necessary_or_opposing_represented` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the application or the lawyer condition fails. Example: `Negated` with no application and no lawyer condition (`factsMultiFail`).
- **`Silent`:** the trigger fails. Representation by lawyers is mandatory, so Abs. 2 is not engaged and Abs. 1 governs.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS121`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same non-mandatory case with application filed and the lawyer condition met, `Holds`, versus the same case with the lawyer condition absent, `Negated`. Only `lawyer_necessary_or_opposing_represented` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_mandatory_representation`: `Silent` is reached only when the trigger is absent.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragstellende_partei.json` (Applying party) and `seats/gegenpartei.json` (Opposing party). `tests/mirror_cases.json` holds eight cases covering all eight vectors of the three Boolean elements. These include `Holds` (all true), `Negated` with several failures, `Silent` with mandatory representation, and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, the content of the lawyer's suitability or willingness to represent, the cost limits of Abs. 3, or the procedural consequences of an assignment.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
