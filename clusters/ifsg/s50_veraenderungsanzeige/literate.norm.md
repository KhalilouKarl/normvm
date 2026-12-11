# IfSG § 50 — Veränderungsanzeige

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 50, 346877, 347350, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>Wer eine in § 44 genannte Tätigkeit ausübt, hat jede wesentliche Veränderung der Beschaffenheit der Räume und Einrichtungen, der Entsorgungsmaßnahmen sowie von Art und Umfang der Tätigkeit unverzüglich der zuständigen Behörde anzuzeigen. Anzuzeigen ist auch die Beendigung oder Wiederaufnahme der Tätigkeit. § 49 Abs. 1 Satz 3 gilt entsprechend. Die Anzeigepflicht gilt nicht für Personen, die auf der Grundlage des § 46 tätig sind.</P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 50 Satz 1** (Anzeigepflicht bei wesentlicher Veränderung), together with the Satz that adds the Beendigung oder Wiederaufnahme der Tätigkeit to the reportable events, and the final Satz on the exception for persons acting under § 46. The remaining Sätze are out of scope: the cross-reference `§ 49 Abs. 1 Satz 3 gilt entsprechend` is not modelled, and the timing words `unverzüglich` are not an element (no time period or other integer is stated in the slice). The § 44 and § 46 activities are referenced only by their Boolean facts.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `activity_s44` (trigger) | BOOL | `Wer eine in § 44 genannte Tätigkeit ausübt` | `activityS44` |
| `reportable_event` | BOOL | `jede wesentliche Veränderung der Beschaffenheit der Räume und Einrichtungen, der Entsorgungsmaßnahmen sowie von Art und Umfang der Tätigkeit` or `die Beendigung oder Wiederaufnahme der Tätigkeit` | `reportableEvent` |
| `acting_under_s46` | BOOL | `Die Anzeigepflicht gilt nicht für Personen, die auf der Grundlage des § 46 tätig sind` (exception) | `actingUnderS46` |

The alternatives of the reportable event (change of premises, facilities, disposal measures, or of kind and scope of the activity; end; resumption) are one element, because the statute makes them one duty to report. No element is an integer: the slice states no amount, period or count. The consequence (`hat ... anzuzeigen`) is not an input element. `Holds` means that the reporting duty applies.

## Verdict rule

- **`Holds`:** `activity_s44` holds, `reportable_event` holds, and `acting_under_s46` does not hold (`holds` = `all` of the two positive elements and `not` of the exception).
- **`Negated`:** the trigger holds but no reportable event occurred, or the § 46 exception applies.
- **`Silent`:** the trigger fails. No activity under § 44 is performed, so § 50 is not engaged.

Open reading point: the trigger is modelled as the present performance of the § 44 activity (`ausübt`). The statute also reaches the ending of the activity; for a person who has already ended it, the input `activity_s44` may be read as false. The model does not decide this and follows the literal trigger.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.IfsgS50`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same activity with a reportable event and no exception, `Holds`, versus the same activity with the § 46 exception present, `Negated`. Only `acting_under_s46` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the reportable event, and the absence of the exception.
- `silent_requires_no_activity`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/zustaendige_behoerde.json` (zuständige Behörde) and `seats/taetigkeitsausuebende_person.json` (tätigkeitsausübende Person). Each seat question for `reportable_event` names all three alternatives of the element. `tests/mirror_cases.json` holds seven cases: `Holds`; `Negated` by the missing event; `Negated` by the § 46 exception; `Negated` by both; `Silent` with no activity (this is the isolated trigger flip from the `Holds` vector); and two further `Silent` vectors. The isolated flips from the `Holds` vector are: trigger flip gives `Silent` (C5), event flip gives `Negated` (C2), exception flip gives `Negated` (C3).

## Scope and limits

The verdict only states whether the conditions of § 50 Satz 1 are met in the input facts. It does not model the content of a report, the time limit `unverzüglich`, the entitlement of the authority, or the cross-referenced § 49 Abs. 1 Satz 3, and it does not model the content of §§ 44 and 46.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
