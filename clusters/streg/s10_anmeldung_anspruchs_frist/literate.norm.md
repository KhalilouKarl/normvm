# StrEG § 10 — Anmeldung des Anspruchs, Frist

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(streg, § 10, 13239, 13972, 20074440838e0afbead91097f581e544964df21a69a8a57aa796e4f2fc58b0b3) -->
```xml-slice
<Content><P>(1) Ist die Entschädigungspflicht der Staatskasse rechtskräftig festgestellt, so ist der Anspruch auf Entschädigung innerhalb von sechs Monaten bei der Staatsanwaltschaft geltend zu machen, welche die Ermittlungen im ersten Rechtszug zuletzt geführt hat. Der Anspruch ist ausgeschlossen, wenn der Berechtigte es schuldhaft versäumt hat, ihn innerhalb der Frist zu stellen. Die Staatsanwaltschaft hat den Berechtigten über sein Antragsrecht und die Frist zu belehren. Die Frist beginnt mit der Zustellung der Belehrung.</P><P>(2) Über den Antrag entscheidet die Landesjustizverwaltung. Eine Ausfertigung der Entscheidung ist dem Antragsteller nach den Vorschriften der Zivilprozeßordnung zuzustellen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 10 Abs. 1** (Anspruch nach rechtskräftiger Feststellung der Entschädigungspflicht, Anmeldung innerhalb der Frist und Ausschluss bei schuldhaftem Versäumnis). Out of scope: § 10 Abs. 1 Satz 3 (Belehrungspflicht der Staatsanwaltschaft), the sentence on the start of the period („Die Frist beginnt mit der Zustellung der Belehrung“), the venue sentence (Staatsanwaltschaft, welche die Ermittlungen zuletzt geführt hat) and § 10 Abs. 2 (Entscheidung der Landesjustizverwaltung). The legal consequence („Der Anspruch ist ausgeschlossen“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `entschaedigungspflicht_festgestellt` | „Ist die Entschädigungspflicht der Staatskasse rechtskräftig festgestellt“ | BOOL | `trigger` |
| `innerhalb_frist_geltend_gemacht` | „der Anspruch auf Entschädigung innerhalb von sechs Monaten bei der Staatsanwaltschaft geltend zu machen“ | BOOL | negated in `holds` |
| `schuldhaft_versaeumt` | „wenn der Berechtigte es schuldhaft versäumt hat, ihn innerhalb der Frist zu stellen“ | BOOL | condition in `holds` |

The period of six months is a period in months, so it is modelled as the Boolean `innerhalb_frist_geltend_gemacht` (filed within the period or not), not as an integer. No integer element is used.

## Verdict rule

- **`Silent`:** `entschaedigungspflicht_festgestellt` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `innerhalb_frist_geltend_gemacht` is false, and `schuldhaft_versaeumt` is true. The claim is excluded.
- **`Negated`:** the trigger is true, but the claim was filed within the period, or the failure is not culpable.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: one Holds, three Negated and two Silent, with a single-flip boundary case for each element of the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `schuldhaft_versaeumt` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/berechtigte_person.json` (Antragsteller auf Entschädigung) and `seats/staatskasse.json` (entschädigungspflichtige Stelle) map the same three core fields. Each element has one seat question, because the statute gives one alternative per element: the rechtskräftige Feststellung, the filing within six months, and the culpable failure („schuldhaft“).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
