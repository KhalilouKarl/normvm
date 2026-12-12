# GewStG § 11 — Steuermesszahl und Steuermessbetrag

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(gewstg, § 11, 81680, 83331, 1f4e7ee6607f51658062302ae3837bb486f144b7b148df540529427ce2b1f2a9) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Bei der Berechnung der Gewerbesteuer ist von einem Steuermessbetrag auszugehen. <SUP class="Rec">2</SUP>Dieser ist durch Anwendung eines Prozentsatzes (Steuermesszahl) auf den Gewerbeertrag zu ermitteln. <SUP class="Rec">3</SUP>Der Gewerbeertrag ist auf volle 100 Euro nach unten abzurunden und <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei natürlichen Personen sowie bei Personengesellschaften um einen Freibetrag in Höhe von 24 500 Euro,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">bei Unternehmen im Sinne des § 2 Abs. 3 und des § 3 Nr. 5, 6, 8, 9, 15, 17, 21, 26, 27, 28 und 29 sowie bei Unternehmen von juristischen Personen des öffentlichen Rechts um einen Freibetrag in Höhe von 5 000 Euro,</LA></DD></DL>höchstens jedoch in Höhe des abgerundeten Gewerbeertrags, zu kürzen.</P><P>(2) Die Steuermesszahl für den Gewerbeertrag beträgt 3,5 Prozent.</P><P>(3) <SUP class="Rec">1</SUP>Die Steuermesszahl ermäßigt sich auf 56 Prozent bei Hausgewerbetreibenden und ihnen nach § 1 Abs. 2 Buchstabe b und d des Heimarbeitsgesetzes in der im Bundesgesetzblatt Teil III, Gliederungsnummer 804-1, veröffentlichten bereinigten Fassung, zuletzt geändert durch Artikel 4 des Gesetzes vom 13. Juli 1988 (BGBl. I S. 1034), gleichgestellten Personen. <SUP class="Rec">2</SUP>Das Gleiche gilt für die nach § 1 Abs. 2 Buchstabe c des Heimarbeitsgesetzes gleichgestellten Personen, deren Entgelte (§ 10 Abs. 1 des Umsatzsteuergesetzes) aus der Tätigkeit unmittelbar für den Absatzmarkt im Erhebungszeitraum 25 000 Euro nicht übersteigen.</P></Content>
```

## Modelled subsection

This cluster models **§ 11 Abs. 3 Satz 1 and 2**: the Steuermesszahl is reduced to 56 percent for Hausgewerbetreibende and persons equated under Buchstabe b and d of the Heimarbeitsgesetz, and likewise for persons equated under Buchstabe c whose remuneration from work directly for the market does not exceed EUR 25 000. Abs. 1 and 2 are left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("ermäßigt sich auf 56 Prozent") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `hausgewerbetreibende` (trigger) | BOOL | "Hausgewerbetreibenden und ihnen nach § 1 Abs. 2 Buchstabe b und d des Heimarbeitsgesetzes" | Satz 1 status. If true the reduction applies regardless of the remuneration. |
| `gleichgestellt_buchstabe_c` (trigger) | BOOL | "die nach § 1 Abs. 2 Buchstabe c des Heimarbeitsgesetzes gleichgestellten Personen" | Satz 2 status. Together with the first element it forms the trigger; if both are false the verdict is `Silent`. |
| `entgelte_cents` | EUR_CENTS (0 to 100000000000) | "deren Entgelte (§ 10 Abs. 1 des Umsatzsteuergesetzes) aus der Tätigkeit unmittelbar für den Absatzmarkt im Erhebungszeitraum 25 000 Euro nicht übersteigen" | Remuneration in cents. Threshold `le 2500000`; it matters only for lit. c persons. |

## Verdict rule

- **`Silent`:** the trigger (`hausgewerbetreibende` or `gleichgestellt_buchstabe_c`) is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`hausgewerbetreibende` or `entgelte_cents` ≤ 2500000) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 8 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/steuerpflichtiger.json` (Taxpayer) and `seats/finanzamt.json` (Tax office) map the same 3 core fields.

## Scope limits

- Only Abs. 3 Satz 1 and 2 are modelled.
- Abs. 1 and 2 (Freibetrag, base rate) are out of scope.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
