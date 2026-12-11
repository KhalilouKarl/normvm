# StrEG § 12 — Ausschluß der Geltendmachung der Entschädigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(streg, § 12, 15086, 15368, 20074440838e0afbead91097f581e544964df21a69a8a57aa796e4f2fc58b0b3) -->
```xml-slice
<Content><P>Der Anspruch auf Entschädigung kann nicht mehr geltend gemacht werden, wenn seit dem Ablauf des Tages, an dem die Entschädigungspflicht rechtskräftig festgestellt ist, ein Jahr verstrichen ist, ohne daß ein Antrag nach § 10 Abs. 1 gestellt worden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 12 Satz 1** (the single sentence of the pinned slice). The slice has no further Absätze, so nothing else is out of scope. The legal consequence („kann nicht mehr geltend gemacht werden“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `entschaedigungspflicht_rechtskraeftig` | „an dem die Entschädigungspflicht rechtskräftig festgestellt ist“ | BOOL | `trigger` and condition in `holds` |
| `ein_jahr_verstrichen` | „seit dem Ablauf des Tages … ein Jahr verstrichen ist“ | BOOL | condition in `holds` |
| `antrag_nach_10_abs1_gestellt` | „ohne daß ein Antrag nach § 10 Abs. 1 gestellt worden ist“ | BOOL | negated condition in `holds` |

The one-year period is a period in years, so it is modelled as one Boolean element (`ein_jahr_verstrichen`), not as an integer. No number is used.

## Verdict rule

- **`Silent`:** `entschaedigungspflicht_rechtskraeftig` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `ein_jahr_verstrichen` is true, and `antrag_nach_10_abs1_gestellt` is false.
- **`Negated`:** the trigger is true, but the year has not elapsed or an application under § 10 Abs. 1 was filed.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: one Holds, three Negated, three Silent, and one isolated flip per element from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `ein_jahr_verstrichen` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/anspruchsteller.json` (Person, die den Anspruch geltend machen will) and `seats/beklagte_stelle.json` (Stelle, gegen die der Anspruch gerichtet ist) map the same three core fields. Each seat question covers the single statutory alternative of its element; the application element names „§ 10 Abs. 1“ explicitly.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
