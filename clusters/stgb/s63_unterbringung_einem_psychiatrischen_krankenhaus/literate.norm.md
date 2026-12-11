# StGB § 63 — Unterbringung in einem psychiatrischen Krankenhaus

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 63, 183621, 184527, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>Hat jemand eine rechtswidrige Tat im Zustand der Schuldunfähigkeit (§ 20) oder der verminderten Schuldfähigkeit (§ 21) begangen, so ordnet das Gericht die Unterbringung in einem psychiatrischen Krankenhaus an, wenn die Gesamtwürdigung des Täters und seiner Tat ergibt, daß von ihm infolge seines Zustandes erhebliche rechtswidrige Taten, durch welche die Opfer seelisch oder körperlich erheblich geschädigt oder erheblich gefährdet werden oder schwerer wirtschaftlicher Schaden angerichtet wird, zu erwarten sind und er deshalb für die Allgemeinheit gefährlich ist. Handelt es sich bei der begangenen rechtswidrigen Tat nicht um eine im Sinne von Satz 1 erhebliche Tat, so trifft das Gericht eine solche Anordnung nur, wenn besondere Umstände die Erwartung rechtfertigen, dass der Täter infolge seines Zustandes derartige erhebliche rechtswidrige Taten begehen wird.</P></Content>
```

## Modelled subsection

Modelled: § 63 **Satz 1** (the first sentence of the slice above). It is the operative rule: an unlawful act committed in a state of Schuldunfähigkeit or verminderter Schuldfähigkeit leads to the court ordering Unterbringung when the listed conditions hold.

Out of scope: § 63 **Satz 2** (the sentence on a Tat that is not erheblich in the sense of Satz 1, and the requirement of besondere Umstände). It is not modelled here.

The slice states no numbers (no days, euro amounts, rates or counts). All elements are therefore BOOL.

## Tatbestand → elements

Elements are conditions only. The consequence (the court orders the Unterbringung) is not an element; `holds` means that the consequence applies.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `unlawful_act_diminished_capacity` | BOOL | "Hat jemand eine rechtswidrige Tat im Zustand der Schuldunfähigkeit (§ 20) oder der verminderten Schuldfähigkeit (§ 21) begangen" | trigger |
| `serious_offences_expected` | BOOL | "wenn die Gesamtwürdigung des Täters und seiner Tat ergibt, daß von ihm infolge seines Zustandes erhebliche rechtswidrige Taten … zu erwarten sind" | holds |
| `offences_harm_victims_or_economy` | BOOL | "durch welche die Opfer seelisch oder körperlich erheblich geschädigt oder erheblich gefährdet werden oder schwerer wirtschaftlicher Schaden angerichtet wird" | holds |
| `dangerous_to_public` | BOOL | "und er deshalb für die Allgemeinheit gefährlich ist" | holds |

The alternatives inside `offences_harm_victims_or_economy` (seelisch oder körperlich geschädigt; erheblich gefährdet; schwerer wirtschaftlicher Schaden) are all covered by one element. The seat questions in `seats/` cover each of them.

## Verdict rule

- `trigger` = `unlawful_act_diminished_capacity`. When it is false, the verdict is `Silent`.
- `holds` = all four elements. When the trigger is true and all four hold, the verdict is `Holds`.
- Otherwise (trigger true, at least one further element false) the verdict is `Negated`.

Lean: `evalVerdict` in `export.lean` and `stgbS63Verdict` in `core.lean` implement this rule.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no trigger, `Silent`.
- `negated_witness`: trigger present, no expected serious offences, `Negated`.
- `holds_witness`: all four elements, `Holds`.
- `boundary_witness`: all four elements (`Holds`) versus the same case with only `dangerous_to_public` false (`Negated`). The two inputs differ in one element.
- `holds_requires_all_elements` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures: the Holds, Negated and Silent cases, and one isolated boundary case per element (the Holds vector with exactly one element flipped; expected `Negated`, or `Silent` for the trigger).

## Opposing seats

- `seats/antragsteller.json` (applicant side, prosecution)
- `seats/betroffener.json` (affected-person side, defence)

Both seats map the same four core fields under distinct wording.

## Scope limits

- Only § 63 Satz 1 is modelled. Satz 2 is out of scope.
- The evaluative terms of the slice (erhebliche Taten, erheblich geschädigt oder gefährdet, schwerer wirtschaftlicher Schaden, Gesamtwürdigung, gefährlich für die Allgemeinheit) are taken as Boolean inputs. The model does not decide them.
- The definitions of Schuldunfähigkeit (§ 20) and verminderte Schuldfähigkeit (§ 21) are referenced in the slice and are taken as the trigger input. They are not modelled.
- The model does not compute the duration or any other consequence of an Unterbringung.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
