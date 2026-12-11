# GWB § 97 — Grundsätze der Vergabe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(gwb, § 97, 427997, 429047, c197e700268b91dbe191816de80c48f706e419856015be92454aeae6f29fa4cb) -->
```xml-slice
<Content><P>(1) Öffentliche Aufträge und Konzessionen werden im Wettbewerb und im Wege transparenter Verfahren vergeben. Dabei werden die Grundsätze der Wirtschaftlichkeit und der Verhältnismäßigkeit gewahrt.</P><P>(2) Die Teilnehmer an einem Vergabeverfahren sind gleich zu behandeln, es sei denn, eine Ungleichbehandlung ist unionsrechtlich oder aufgrund eines Bundesgesetzes geboten oder gestattet.</P><P>(3) Bei der Vergabe werden Aspekte der Qualität und der Innovation sowie soziale und umweltbezogene Aspekte nach Maßgabe dieses Teils berücksichtigt.</P><P>(4) Mittelständische Interessen sind bei der Vergabe öffentlicher Aufträge vornehmlich zu berücksichtigen.</P><P>(5) Für das Senden, Empfangen, Weiterleiten und Speichern von Daten in einem Vergabeverfahren verwenden Auftraggeber und Unternehmen grundsätzlich elektronische Mittel nach Maßgabe der aufgrund des § 113 erlassenen Verordnungen.</P><P>(6) Unternehmen haben Anspruch darauf, dass die Bestimmungen über das Vergabeverfahren eingehalten werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 97 Abs. 2** (Gleichbehandlung der Teilnehmer an einem Vergabeverfahren, mit Ausnahmen). Abs. 1, 3, 4, 5 and 6 are out of scope of this cluster.

Element-to-words mapping (words taken from the verbatim slice above):

| Element id | Words of the slice | Lean field |
|---|---|---|
| `participant_in_procedure` (trigger) | „Die Teilnehmer an einem Vergabeverfahren sind gleich zu behandeln" | `participantInProcedure` |
| `union_law_required` | „es sei denn, eine Ungleichbehandlung ist unionsrechtlich … geboten" | `unionLawRequired` |
| `union_law_permitted` | „es sei denn, eine Ungleichbehandlung ist unionsrechtlich … gestattet" | `unionLawPermitted` |
| `federal_law_required` | „aufgrund eines Bundesgesetzes geboten" | `federalLawRequired` |
| `federal_law_permitted` | „aufgrund eines Bundesgesetzes … gestattet" | `federalLawPermitted` |

The consequence „sind gleich zu behandeln" is not an element. `Holds` means that the equal-treatment requirement applies in the situation described by the inputs.

## Verdict rule

- **`Silent`:** `participant_in_procedure` is false. Abs. 2 is not engaged.
- **`Holds`:** `participant_in_procedure` is true and none of the four exception elements holds.
- **`Negated`:** `participant_in_procedure` is true and at least one exception element holds.

`holds = all [ participant_in_procedure, not (any [four exception elements]) ]`, trigger = `participant_in_procedure`.

The model takes the four exception alternatives as Boolean inputs. It does not decide whether a given unequal treatment is in fact justified.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: `factsHolds` and `factsFederalPermitted` differ only in `federalLawPermitted` and yield `Holds` and `Negated`.
- `holds_requires_participant_and_no_exception` and `silent_requires_no_participant` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

Mirror cases in `tests/mirror_cases.json`: eight cases, the base vectors plus one isolated flip per element from the Holds vector.

## Opposing seats

`seats/bieter.json` (participant) and `seats/auftraggeber.json` (contracting authority) both map the five core fields. Each exception element has one question per statutory alternative (EU law or federal statute; geboten or gestattet).

## Scope

Not modelled: Abs. 1 (Wettbewerb, transparente Verfahren, Wirtschaftlichkeit, Verhältnismäßigkeit), Abs. 3 (Qualität, Innovation, soziale und umweltbezogene Aspekte), Abs. 4 (mittelständische Interessen), Abs. 5 (elektronische Mittel) and Abs. 6 (Anspruch auf Einhaltung der Bestimmungen).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
