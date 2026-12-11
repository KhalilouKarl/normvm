# AO 1977 § 164 — Steuerfestsetzung unter Vorbehalt der Nachprüfung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ao_1977, § 164, 667557, 668809, 01215acde0a41fa75fe49924f03ef2d69f217f69e699f48668562076d0c8c597) -->
```xml-slice
<Content><P>(1) Die Steuern können, solange der Steuerfall nicht abschließend geprüft ist, allgemein oder im Einzelfall unter dem Vorbehalt der Nachprüfung festgesetzt werden, ohne dass dies einer Begründung bedarf. Die Festsetzung einer Vorauszahlung ist stets eine Steuerfestsetzung unter Vorbehalt der Nachprüfung.</P><P>(2) Solange der Vorbehalt wirksam ist, kann die Steuerfestsetzung aufgehoben oder geändert werden. Der Steuerpflichtige kann die Aufhebung oder Änderung der Steuerfestsetzung jederzeit beantragen. Die Entscheidung hierüber kann jedoch bis zur abschließenden Prüfung des Steuerfalls, die innerhalb angemessener Frist vorzunehmen ist, hinausgeschoben werden.</P><P>(3) Der Vorbehalt der Nachprüfung kann jederzeit aufgehoben werden. Die Aufhebung steht einer Steuerfestsetzung ohne Vorbehalt der Nachprüfung gleich; § 157 Absatz 1 Satz 1 und 3 gilt sinngemäß. Nach einer Außenprüfung ist der Vorbehalt aufzuheben, wenn sich Änderungen gegenüber der Steuerfestsetzung unter Vorbehalt der Nachprüfung nicht ergeben.</P><P>(4) Der Vorbehalt der Nachprüfung entfällt, wenn die Festsetzungsfrist abläuft. § 169 Absatz 2 Satz 2, § 170 Absatz 6 und § 171 Absatz 7, 8 und 10 sind nicht anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 164 Abs. 3 Satz 3 AO** (the sentence "Nach einer Außenprüfung ist der Vorbehalt aufzuheben, wenn sich Änderungen gegenüber der Steuerfestsetzung unter Vorbehalt der Nachprüfung nicht ergeben."). Abs. 1, Abs. 2, Abs. 3 Satz 1 and 2, and Abs. 4 are out of scope for this cluster.

| Element id | Kind | Statutory words in the modelled sentence | Role |
|---|---|---|---|
| `vorbehalt_besteht` | BOOL | "der Vorbehalt" (a reservation of review exists) | trigger |
| `aussenpruefung_erfolgt` | BOOL | "Nach einer Außenprüfung" | condition |
| `aenderungen_ergeben_sich` | BOOL | "Änderungen gegenüber der Steuerfestsetzung … ergeben" (enters the holds-combination negated, from "nicht ergeben") | condition |

The consequence "ist aufzuheben" is not an element. `Holds` means that the consequence applies, so the reservation is to be lifted.

## Verdict rule

- **`Silent`:** `vorbehalt_besteht` is false. No reservation of review exists, so the sentence is not engaged.
- **`Holds`:** `vorbehalt_besteht` and `aussenpruefung_erfolgt` hold and `aenderungen_ergeben_sich` does not hold.
- **`Negated`:** the reservation exists, but no external audit took place, or changes arise from it.

The `holds` combination in `manifest.json` is `all` of `vorbehalt_besteht`, `aussenpruefung_erfolgt` and `not aenderungen_ergeben_sich`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by `decide`).
- `boundary_witness`: the same facts with only `aussenpruefung_erfolgt` flipped give `Holds` versus `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_reservation` as general lemmas.

`export.lean`: the verdict function `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six fixtures: the base cases for Holds, Negated and Silent, plus one isolated flip per element (`C2` flips the audit element, `C3` flips the trigger, `C4` flips the changes element). `C5` and `C6` are further distinct vectors.

## Opposing seats

- `seats/finanzamt.json` (assessing tax office) and `seats/steuerpflichtiger.json` (taxpayer) map the same three core fields onto their own questions.

## Scope and limits

- Only the subsection Abs. 3 Satz 3 is modelled. The discretionary option in Abs. 3 Satz 1 ("kann jederzeit aufgehoben werden") is not modelled.
- The Festsetzungsfrist in Abs. 4 and the time limit in Abs. 2 are not modelled.
- The integer thresholds of the wider norm are not present in the modelled sentence, so the cluster has no integer elements.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
