# AVBFernwärmeV § 30 — Zahlungsverweigerung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(avbfernw_rmev, § 30, 47287, 47834, 564b2c397659d2cc94ec1ab766c33c10afe7af5596e1a47dfa70aaac6c211d45) -->
```xml-slice
<Content><P>Einwände gegen Rechnungen und Abschlagsberechnungen berechtigen zum Zahlungsaufschub oder zur Zahlungsverweigerung nur, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">soweit sich aus den Umständen ergibt, daß offensichtliche Fehler vorliegen, und</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">wenn der Zahlungsaufschub oder die Zahlungsverweigerung innerhalb von zwei Jahren nach Zugang der fehlerhaften Rechnung oder Abschlagsberechnung geltend gemacht wird.</LA></DD> </DL></P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 30**, the single sentence with its Nummern 1 and 2 (the slice has no further Absatz). Its legal consequence („berechtigen zum Zahlungsaufschub oder zur Zahlungsverweigerung“) is not an element; `Holds` means that the consequence applies. The words „Zahlungsaufschub oder Zahlungsverweigerung“ appear only as the object of the time-limit element below. No other provision of AVBFernwärmeV is modelled.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `einwand_erhoben` | „Einwände gegen Rechnungen und Abschlagsberechnungen“ | BOOL | `trigger` (and condition in `holds`) |
| `offensichtlicher_fehler` | „soweit sich aus den Umständen ergibt, daß offensichtliche Fehler vorliegen“ (Nr. 1) | BOOL | condition in `holds` |
| `frist_eingehalten` | „wenn der Zahlungsaufschub oder die Zahlungsverweigerung innerhalb von zwei Jahren nach Zugang der fehlerhaften Rechnung oder Abschlagsberechnung geltend gemacht wird“ (Nr. 2) | BOOL | condition in `holds` |

No integer element is used. The statute states no euro amount or day count. The period of „zwei Jahren“ is a period in years, so it is modelled as the Boolean element `frist_eingehalten` and not as an integer.

## Verdict rule

- **`Silent`:** `einwand_erhoben` is false. The rule is not engaged.
- **`Holds`:** `einwand_erhoben`, `offensichtlicher_fehler` and `frist_eingehalten` are all true.
- **`Negated`:** the objection is raised, but at least one of `offensichtlicher_fehler` and `frist_eingehalten` is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds eight cases with eight distinct input vectors: one Holds case (C1), four Silent cases (C2, C4, C5, C6) and three Negated cases (C3, C7, C8). C6, C7 and C8 are the isolated flips of each element from the Holds vector (trigger, obvious error, time limit).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `frist_eingehalten` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/abnehmer.json` (Abnehmer, who raises the objection) and `seats/versorger.json` (Versorgungsunternehmen, which issued the invoice or calculation) map the same three core fields. The objection question on each seat names both alternatives, Rechnungen and Abschlagsberechnungen. The time-limit question names both alternatives of the asserted consequence, Zahlungsaufschub and Zahlungsverweigerung, and both alternatives of the faulty document, Rechnung and Abschlagsberechnung.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
