# AktG § 123 — Frist, Anmeldung zur Hauptversammlung, Nachweis

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 123, 274228, 276194, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Hauptversammlung ist mindestens dreißig Tage vor dem Tage der Versammlung einzuberufen. Der Tag der Einberufung ist nicht mitzurechnen.</P><P>(2) Die Satzung kann die Teilnahme an der Hauptversammlung oder die Ausübung des Stimmrechts davon abhängig machen, dass die Aktionäre sich vor der Versammlung anmelden. Die Anmeldung muss der Gesellschaft unter der in der Einberufung hierfür mitgeteilten Adresse mindestens sechs Tage vor der Versammlung zugehen. In der Satzung oder in der Einberufung auf Grund einer Ermächtigung durch die Satzung kann eine kürzere, in Tagen zu bemessende Frist vorgesehen werden. Der Tag des Zugangs ist nicht mitzurechnen. Die Mindestfrist des Absatzes 1 verlängert sich um die Tage der Anmeldefrist.</P><P>(3) Die Satzung kann bestimmen, wie die Berechtigung zur Teilnahme an der Versammlung oder zur Ausübung des Stimmrechts nachzuweisen ist; Absatz 2 Satz 5 gilt in diesem Fall entsprechend.</P><P>(4) Bei Inhaberaktien börsennotierter Gesellschaften reicht ein Nachweis gemäß § 67c Absatz 3 aus. Der Nachweis des Anteilsbesitzes nach § 67c Absatz 3 hat sich bei börsennotierten Gesellschaften auf den Geschäftsschluss des 22. Tages vor der Versammlung zu beziehen und muss der Gesellschaft unter der in der Einberufung hierfür mitgeteilten Adresse mindestens sechs Tage vor der Versammlung zugehen. In der Satzung oder in der Einberufung auf Grund einer Ermächtigung durch die Satzung kann eine kürzere, in Tagen zu bemessende Frist vorgesehen werden. Der Tag des Zugangs ist nicht mitzurechnen. Im Verhältnis zur Gesellschaft gilt für die Teilnahme an der Versammlung oder für die Ausübung des Stimmrechts als Aktionär nur, wer den Nachweis erbracht hat.</P><P>(5) Bei Namensaktien börsennotierter Gesellschaften folgt die Berechtigung zur Teilnahme an der Versammlung oder zur Ausübung des Stimmrechts gemäß § 67 Absatz 2 Satz 1 aus der Eintragung im Aktienregister.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 123 Abs. 2 Satz 1 und 2** (Satzungsregelung über die Anmeldung zur Hauptversammlung und deren Zugang bei der Gesellschaft). Satz 1 carries the trigger (`Die Satzung kann die Teilnahme an der Hauptversammlung oder die Ausübung des Stimmrechts davon abhängig machen, dass die Aktionäre sich vor der Versammlung anmelden.`). Satz 2 carries the address and the six-day minimum (`Die Anmeldung muss der Gesellschaft unter der in der Einberufung hierfür mitgeteilten Adresse mindestens sechs Tage vor der Versammlung zugehen.`).

Out of scope: Abs. 1 (Einberufungsfrist von dreißig Tagen), Abs. 2 Satz 3 (Satzungs- oder Einberufungsregelung einer kürzeren Frist in Tagen), Abs. 2 Satz 5 (Verlängerung der Mindestfrist des Abs. 1), Abs. 3 (Nachweis nach Satzung), Abs. 4 (Inhaberaktien börsennotierter Gesellschaften, Nachweis nach § 67c Abs. 3) and Abs. 5 (Namensaktien, Aktienregister). The counting rule `Der Tag des Zugangs ist nicht mitzurechnen.` of Satz 4 is not computed by the verdict. The input `registration_days_before_meeting` is the count the user supplies after applying that rule.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `satzung_registration_required` (trigger) | BOOL | `Die Satzung kann die Teilnahme an der Hauptversammlung oder die Ausübung des Stimmrechts davon abhängig machen, dass die Aktionäre sich vor der Versammlung anmelden` (Abs. 2 Satz 1) | `satzungRegistrationRequired` |
| `registration_at_notified_address` | BOOL | `Die Anmeldung muss der Gesellschaft unter der in der Einberufung hierfür mitgeteilten Adresse` (Abs. 2 Satz 2) | `atNotifiedAddress` |
| `registration_days_before_meeting` | DAYS | `mindestens sechs Tage vor der Versammlung zugehen` (Abs. 2 Satz 2) | `daysBeforeMeeting` |

The DAYS element is an integer count of days. The threshold `6` is the statutory minimum in Abs. 2 Satz 2. The bounds `min 0` and `max 365` are the domain of the kernel sweep, not statutory values. The consequence of the rule is not an input element.

## Verdict rule

- **`Holds`:** the trigger holds, the registration reaches the notified address, and the day count is at least 6 (`holds` = `all` of the trigger, the address element and `ge(registration_days_before_meeting, 6)`).
- **`Negated`:** the trigger holds but the address element fails or the day count is below 6.
- **`Silent`:** the trigger fails. The articles do not make participation or voting conditional on prior registration, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS123`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same registration at the notified address with 6 days (`Holds`) versus 5 days (`Negated`). Only `registration_days_before_meeting` differs (x versus x - 1 at the threshold 6).
- `holds_requires_all_elements`: `Holds` forces the trigger, the notified address and at least 6 days.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/gesellschaft.json` (Gesellschaft) and `seats/aktionaer.json` (Aktionär). The trigger questions in both seats name both alternatives of Satz 1, Teilnahme and Ausübung des Stimmrechts. `tests/mirror_cases.json` holds eight cases: `Holds` (6 days and 30 days), `Negated` (multiple failures, 5 days, zero days, address flip), `Silent` (no registration requirement, and the trigger flip from the `Holds` vector), and the boundary flip at 5 days against the `Holds` vector.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 and 2 are met in the input facts. It does not model the Satzungsregelung of a shorter period in days (Satz 3), the extension of the minimum period by the registration period (Satz 5), the proof of share ownership (Abs. 3 and 4), or the rights that follow from a registration. It does not establish the facts (receipt, date, address) and does not check the content of a convocation.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
