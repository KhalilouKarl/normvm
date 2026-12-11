# IfSG § 49 — Anzeigepflichten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 49, 345042, 346636, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>(1) Wer Tätigkeiten im Sinne von § 44 erstmalig aufnehmen will, hat dies der zuständigen Behörde mindestens 30 Tage vor Aufnahme anzuzeigen. Die Anzeige nach Satz 1 muss enthalten: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">eine beglaubigte Abschrift der Erlaubnis, soweit die Erlaubnis nicht von der Behörde nach Satz 1 ausgestellt wurde, oder Angaben zur Erlaubnisfreiheit im Sinne von § 45,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">Angaben zu Art und Umfang der beabsichtigten Tätigkeiten sowie Entsorgungsmaßnahmen,</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">Angaben zur Beschaffenheit der Räume und Einrichtungen.</LA></DD> </DL>Soweit die Angaben in einem anderen durch Bundesrecht geregelten Verfahren bereits gemacht wurden, kann auf die dort vorgelegten Unterlagen Bezug genommen werden. Die Anzeigepflicht gilt nicht für Personen, die auf der Grundlage des § 46 tätig sind.</P><P>(2) Mit Zustimmung der zuständigen Behörde können die Tätigkeiten im Sinne von § 44 vor Ablauf der Frist aufgenommen werden.</P><P>(3) Die zuständige Behörde untersagt Tätigkeiten, wenn eine Gefährdung der Gesundheit der Bevölkerung zu besorgen ist, insbesondere weil <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">für Art und Umfang der Tätigkeiten geeignete Räume oder Einrichtungen nicht vorhanden sind oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Voraussetzungen für eine gefahrlose Entsorgung nicht gegeben sind.</LA></DD> </DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 49 Abs. 2** (Aufnahme der Tätigkeiten vor Ablauf der Frist mit Zustimmung der zuständigen Behörde). Abs. 2 is the only subsection in this slice with a condition that is a Tatbestand: the early start is possible with authority consent, and the period it refers to is the 30-day Frist of Abs. 1 Satz 1 (`mindestens 30 Tage vor Aufnahme`).

Out of scope: Abs. 1 (the duty to give notice, its timing as a duty, the required content of the notice in Nr. 1 to 3, the reference to other federal procedures, and the exception for persons acting under § 46); Abs. 3 (prohibition of activities for health-hazard reasons, including its illustrative grounds Nr. 1 and Nr. 2). Those grounds are not modelled as elements, because Abs. 3 gives them as examples (`insbesondere`) of a hazard and not as a closed list. The consequence `können ... aufgenommen werden` is the permission itself and is not an input.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `days_notice_to_start` (trigger, through `lt 30`) | DAYS | `vor Ablauf der Frist` (Abs. 2), with the Frist of `mindestens 30 Tage vor Aufnahme` (Abs. 1 Satz 1) | `daysNoticeToStart` |
| `authority_consent` | BOOL | `Mit Zustimmung der zuständigen Behörde` | `authorityConsent` |

The trigger is the element `days_notice_to_start` compared with the threshold 30 (`{"lt": [{"var": "days_notice_to_start"}, {"int": 30}]}`). It is engaged only when the start falls before the 30-day Frist has run. The threshold 30 is the only number in the modelled text, and it is taken from the slice. `holds` is `authority_consent`.

## Verdict rule

- **`Silent`:** the trigger fails, that is `days_notice_to_start` is 30 or more. Abs. 2 is not engaged, because the start is not before the end of the Frist.
- **`Holds`:** the trigger holds (fewer than 30 days) and `authority_consent` holds. The early start is permitted under Abs. 2.
- **`Negated`:** the trigger holds (fewer than 30 days) and `authority_consent` does not hold. Abs. 2 does not apply, so the early start is not covered by the consent condition.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.IfsgS49`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: 29 days with consent, `Holds`, versus 30 days with consent, `Silent`. The threshold moves by one day (x versus x+1 on the 30-day Frist).
- `holds_requires_all_elements`: `Holds` forces fewer than 30 days and the authority's consent.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same two core fields: `seats/anzeigepflichtige_person.json` (Person giving the notice) and `seats/zustaendige_behoerde.json` (Competent authority). `tests/mirror_cases.json` holds seven cases: `Holds` at 10 and at 29 days, `Negated` without consent, `Silent` at 45 days without consent, and `Negated` on the same day as the notice. The isolated flips from the `Holds` vector at 29 days with consent are the day count set to 30 (`Silent`, the trigger element) and the consent set to false (`Negated`).

## Scope and limits

The verdict only states whether the Abs. 2 condition is met for the facts given. It does not model how the notice period is counted, whether a person is subject to the notice duty of Abs. 1, the content of the authority's decision, or any permission or prohibition under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
