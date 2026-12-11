# StrEG § 3 — Entschädigung bei Einstellung nach Ermessensvorschrift

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(streg, § 3, 4416, 4742, 20074440838e0afbead91097f581e544964df21a69a8a57aa796e4f2fc58b0b3) -->
```xml-slice
<Content><P>Wird das Verfahren nach einer Vorschrift eingestellt, die dies nach dem Ermessen des Gerichts oder der Staatsanwaltschaft zuläßt, so kann für die in § 2 genannten Strafverfolgungsmaßnahmen eine Entschädigung gewährt werden, soweit dies nach den Umständen des Falles der Billigkeit entspricht.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 3 Satz 1** (Entschädigung für die in § 2 genannten Strafverfolgungsmaßnahmen, wenn das Verfahren nach einer Ermessensvorschrift eingestellt wird, nach Maßgabe der Billigkeit). The slice contains only Satz 1, so no other subsection is in scope. The legal consequence (eine Entschädigung kann gewährt werden) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Satz 1) | Kind | Role |
|---|---|---|---|
| `verfahren_nach_ermessensvorschrift_eingestellt` | „Wird das Verfahren nach einer Vorschrift eingestellt, die dies nach dem Ermessen des Gerichts oder der Staatsanwaltschaft zuläßt“ | BOOL | `trigger` and condition in `holds` |
| `massnahme_in_par2_genannt` | „für die in § 2 genannten Strafverfolgungsmaßnahmen“ | BOOL | condition in `holds` |
| `billigkeit_entspricht` | „soweit dies nach den Umständen des Falles der Billigkeit entspricht“ | BOOL | condition in `holds` |

The slice states no number, so no integer element is used. The alternatives „des Gerichts oder der Staatsanwaltschaft“ are one Boolean fact (the discontinuation was made under a discretionary provision), not two elements.

## Verdict rule

- **`Silent`:** `verfahren_nach_ermessensvorschrift_eingestellt` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `massnahme_in_par2_genannt` and `billigkeit_entspricht` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six distinct vectors: one Holds, one Silent without trigger, one Negated with both conditions false, and one isolated flip per element from the Holds vector (trigger → Silent, measure → Negated, equity → Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `billigkeit_entspricht` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/antragsteller.json` (Antragsteller, entschädigungsberechtigte Person) and `seats/entscheidende_stelle.json` (entscheidende Stelle über den Antrag) map the same three core fields. The trigger question on each seat names both alternatives of the discretionary authority, „Gericht“ and „Staatsanwaltschaft“. The measure question refers to the measures named in § 2. The equity question refers to the circumstances of the case.

## Scope limits

- Not modelled: the content of the measures listed in § 2 (the slice refers to them by reference only), the amount of any compensation, and the procedure for claims. The slice does not contain these.
- The discretionary nature of the consequence („kann … gewährt werden“) is not an element; the verdict records only whether the stated conditions are met.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
