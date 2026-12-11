# StBerG § 74 — Mitgliedschaft

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 74, 246325, 247272, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Mitglieder der Steuerberaterkammer sind außer Steuerberatern und Steuerbevollmächtigten die anerkannten Berufsausübungsgesellschaften, die ihren Sitz im Kammerbezirk haben. Steuerberater und Steuerbevollmächtigte, die im Geltungsbereich dieses Gesetzes keine berufliche Niederlassung begründet haben, sind Mitglieder der Steuerberaterkammer, in deren Bezirk sie bestellt worden sind. § 46 Abs. 2 Nr. 6 bleibt unberührt.</P><P>(2) Mitglieder der Steuerberaterkammer sind außerdem, soweit sie nicht Steuerberater, Steuerbevollmächtigte, Mitglied einer Rechtsanwaltskammer oder Mitglied der Patentanwaltskammer sind, die Mitglieder des Geschäftsführungs- oder Aufsichtsorgans einer anerkannten Berufsausübungsgesellschaft, die ihren Sitz im Kammerbezirk hat.</P><P>(3) Anerkannte Berufsausübungsgesellschaften, die keinen Sitz im Inland haben, sind Mitglieder der Steuerberaterkammer, die sie anerkannt hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 74 Abs. 3** (Mitgliedschaft anerkannter Berufsausübungsgesellschaften ohne Sitz im Inland bei der Steuerberaterkammer, die sie anerkannt hat). The rule is stated in one sentence: `Anerkannte Berufsausübungsgesellschaften, die keinen Sitz im Inland haben, sind Mitglieder der Steuerberaterkammer, die sie anerkannt hat.`

Out of scope: Abs. 1 (Mitglieder der Steuerberaterkammer, including Steuerberater and Steuerbevollmächtigte without a berufliche Niederlassung and the Sitz-im-Kammerbezirk condition of Berufsausübungsgesellschaften), Abs. 2 (Mitglieder des Geschäftsführungs- oder Aufsichtsorgans), and the cross-reference `§ 46 Abs. 2 Nr. 6`, which appears only as a reference and is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `recognized_bag` (trigger) | BOOL | `Anerkannte Berufsausübungsgesellschaften` (the subject of Abs. 3) | `recognizedBag` |
| `has_inland_seat` | BOOL | `die keinen Sitz im Inland haben` (the negated condition; `holds` uses `not`) | `hasInlandSeat` |
| `recognized_by_this_chamber` | BOOL | `Steuerberaterkammer, die sie anerkannt hat` | `recognizedByThisChamber` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`sind Mitglieder der Steuerberaterkammer`) is not an input element. `Holds` means that the conditions of Abs. 3 are met and the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds, `has_inland_seat` does not hold, and `recognized_by_this_chamber` holds (`holds` = `all` of `recognized_bag`, `not has_inland_seat`, `recognized_by_this_chamber`).
- **`Negated`:** the trigger holds but the firm has a seat in Germany, or the chamber in question did not recognize the firm.
- **`Silent`:** the trigger fails. The input is not an anerkannte Berufsausübungsgesellschaft, so Abs. 3 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS74`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same recognized firm without a seat in Germany, `Holds`, versus the same firm with a seat in Germany, `Negated`. Only `has_inland_seat` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the absence of a seat in Germany, and recognition by this chamber.
- `silent_requires_no_recognized_bag`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/berufsausuebungsgesellschaft.json` (the recognized firm) and `seats/steuerberaterkammer.json` (the chamber). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (seat in Germany), `Negated` (other chamber), `Negated` (multiple failures), `Silent` (all false), and `Silent` (trigger absent, other elements true). The isolated flips of the `Holds` vector are the trigger flip (`Silent`), the seat flip (`Negated`) and the chamber flip (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 are met in the input facts. It does not model how the seat of a firm or its recognition is established, the content of the recognition decision, or the membership rules of Abs. 1 and Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
