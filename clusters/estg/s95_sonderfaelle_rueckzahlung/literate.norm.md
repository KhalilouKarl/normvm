# EStG § 95 — Sonderfälle der Rückzahlung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 95, 1434590, 1435517, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P><SUP class="Rec">1</SUP>Die §§ 93 und 94 gelten entsprechend, wenn sich der Wohnsitz oder gewöhnliche Aufenthalt des Zulageberechtigten ab Beginn der Auszahlungsphase außerhalb der Mitgliedstaaten der Europäischen Union und der Staaten befindet, auf die das Abkommen über den Europäischen Wirtschaftsraum (EWR-Abkommen) anwendbar ist, oder wenn der Zulageberechtigte ungeachtet eines Wohnsitzes oder gewöhnlichen Aufenthaltes in einem dieser Staaten nach einem Abkommen zur Vermeidung der Doppelbesteuerung mit einem dritten Staat als außerhalb des Hoheitsgebiets dieser Staaten ansässig gilt. <SUP class="Rec">2</SUP>Satz 1 gilt nicht, sofern sich der Wohnsitz oder gewöhnliche Aufenthalt des Zulageberechtigten bereits seit dem 22. Juni 2016 ununterbrochen im Vereinigten Königreich Großbritannien und Nordirland befindet und der Vertrag vor dem 23. Juni 2016 abgeschlossen worden ist.</P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 95** in full. The pinned slice is a single paragraph without an Absatz number; its two sentences are cited here as **Satz 1** (`Die §§ 93 und 94 gelten entsprechend, wenn …`) and **Satz 2** (`Satz 1 gilt nicht, sofern …`). No other subsection is in the slice, so none is out of scope. The consequence of Satz 1 (the entsprechende Geltung of §§ 93 and 94) is not an input element; `Holds` means that this consequence applies.

Satz 1 is an if-then rule with one trigger alternative pair: residence or habitual abode outside the EU/EWR states from the start of the payout phase, or, despite a residence in one of those states, treated as resident outside under a double taxation agreement with a third state. Both alternatives are one element. Satz 2 is an exception to Satz 1 that requires two conditions together.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `residence_outside_eu_ewr` (trigger) | BOOL | `wenn sich der Wohnsitz oder gewöhnliche Aufenthalt des Zulageberechtigten ab Beginn der Auszahlungsphase außerhalb der Mitgliedstaaten der Europäischen Union und der Staaten … befindet` or `oder wenn der Zulageberechtigte ungeachtet eines Wohnsitzes oder gewöhnlichen Aufenthaltes in einem dieser Staaten … als außerhalb … ansässig gilt` (Satz 1) | `residenceOutsideEuEwr` |
| `uk_residence_since_2016_06_22` | BOOL | `sich der Wohnsitz oder gewöhnliche Aufenthalt … bereits seit dem 22. Juni 2016 ununterbrochen im Vereinigten Königreich Großbritannien und Nordirland befindet` (Satz 2) | `ukResidenceSince20160622` |
| `contract_before_2016_06_23` | BOOL | `der Vertrag vor dem 23. Juni 2016 abgeschlossen worden ist` (Satz 2) | `contractBefore20160623` |

No element is an integer: the slice states no amount, rate or day count. The two dates are carried inside the BOOL elements, so no date arithmetic is modelled.

## Verdict rule

- **`Holds`:** the trigger holds and not both `uk_residence_since_2016_06_22` and `contract_before_2016_06_23` hold (`holds` = `all` of the trigger and `not` of the conjunction of the two Satz 2 elements).
- **`Negated`:** the trigger holds and both Satz 2 conditions hold, so the exception `Satz 1 gilt nicht` applies.
- **`Silent`:** the trigger fails, so Satz 1 is not engaged. Satz 2 is only an exception to Satz 1 and has no effect on its own.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS95`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same trigger and UK residence with the contract concluded before 23 June 2016 (`Negated`) versus the contract not concluded before that date (`Holds`). Only `contract_before_2016_06_23` differs.
- `holds_requires_trigger_and_no_exception`: `Holds` forces the trigger and the absence of at least one Satz 2 condition.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/zulageberechtigter.json` (Zulageberechtigter) and `seats/finanzverwaltung.json` (Finanzverwaltung). Each seat question for the trigger names both statutory alternatives.

`tests/mirror_cases.json` holds six cases: one `Holds` (trigger, no Satz 2 condition), one `Negated` (both Satz 2 conditions), two `Silent` (trigger absent, one with both Satz 2 conditions present so that the trigger alone decides), and two boundary cases that flip one Satz 2 condition from the `Negated` vector (each gives `Holds`). The isolated flip of a Satz 2 condition from the `Holds` vector would stay `Holds`, because the other Satz 2 condition is then also absent; the boundary for those elements is therefore shown from the `Negated` vector.

## Scope and limits

The verdict only states whether the conditions of Satz 1 and Satz 2 are met in the input facts. It does not model the determination of the Wohnsitz or gewöhnlicher Aufenthalt, the content of the cited §§ 93 and 94, the content of any double taxation agreement, the list of EU and EWR states, or the dates beyond the two fixed statutory dates in Satz 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
