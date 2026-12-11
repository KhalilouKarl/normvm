# StBerG § 39a — Rücknahme von Entscheidungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 39a, 160034, 161643, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Die Zulassung zur Prüfung oder die Befreiung von der Prüfung ist von der zuständigen Steuerberaterkammer, die Prüfungsentscheidung ist von der für die Finanzverwaltung zuständigen obersten Landesbehörde, vertreten durch die zuständige Steuerberaterkammer, zurückzunehmen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">sie durch unlautere Mittel wie arglistige Täuschung, Drohung oder Bestechung erwirkt worden ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">sie der Begünstigte durch Angaben erwirkt hat, die in wesentlicher Beziehung unrichtig oder unvollständig waren,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">ihre Rechtswidrigkeit dem Begünstigten bekannt oder infolge grober Fahrlässigkeit nicht bekannt war.</LA></DD></DL>Erstrecken sich die Rücknahmegründe nach Satz 1 nur auf die Zulassung zur Prüfung, ist auch die Prüfungsentscheidung zurückzunehmen. Nach einer Rücknahme gemäß Satz 1 oder Satz 2 gilt die Steuerberaterprüfung als nicht bestanden.</P><P>(2) Die für die Finanzverwaltung zuständigen obersten Landesbehörden und die Steuerberaterkammern haben Tatsachen im Sinne des Absatzes 1 Satz 1 Nr. 1 bis 3 der zuständigen Steuerberaterkammer unverzüglich mitzuteilen. § 30 der Abgabenordnung steht diesen Mitteilungen nicht entgegen. Werden Tatsachen nach Absatz 1 Satz 1 Nr. 1 bis 3 während des Bestellungsverfahrens der zuständigen Steuerberaterkammer bekannt, so ruht dieses bis zum Ausgang des Verfahrens.</P><P>(3) Vor der Rücknahme ist der Betroffene zu hören.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 39a Abs. 1 Satz 1** (Rücknahme der Zulassung zur Prüfung oder der Befreiung von der Prüfung, wenn einer der Gründe Nr. 1 bis 3 vorliegt). The three grounds are alternatives (`wenn` followed by a numbered list), so they enter the rule as one `any`. Out of scope: Satz 2 (Rücknahme der Prüfungsentscheidung bei Erstreckung der Gründe auf die Zulassung), Satz 3 (Gilt-als-nicht-bestanden), Abs. 2 (Mitteilungspflichten, § 30 AO, Ruhen des Bestellungsverfahrens) and Abs. 3 (Anhörung vor der Rücknahme). Satz 2 and Abs. 3 are not modelled as elements.

| Element id | Kind | Words of the slice | Lean argument |
|---|---|---|---|
| `admission_or_exemption_granted` (trigger) | BOOL | `Die Zulassung zur Prüfung oder die Befreiung von der Prüfung ist ... zurückzunehmen` (subject of the withdrawal) | `admissionOrExemptionGranted` |
| `obtained_by_unlautere_mittel` | BOOL | `sie durch unlautere Mittel wie arglistige Täuschung, Drohung oder Bestechung erwirkt worden ist` (Nr. 1) | `obtainedByUnlautereMittel` |
| `obtained_by_unrichtige_angaben` | BOOL | `sie der Begünstigte durch Angaben erwirkt hat, die in wesentlicher Beziehung unrichtig oder unvollständig waren` (Nr. 2) | `obtainedByUnrichtigeAngaben` |
| `unlawfulness_known_or_negligent` | BOOL | `ihre Rechtswidrigkeit dem Begünstigten bekannt oder infolge grober Fahrlässigkeit nicht bekannt war` (Nr. 3) | `unlawfulnessKnownOrNegligent` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`zurückzunehmen`, `gilt ... als nicht bestanden`) is not an input element. `Holds` means that the withdrawal conditions of Abs. 1 Satz 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of the grounds Nr. 1, Nr. 2 or Nr. 3 holds (`holds` = `all` of the trigger and `any` of the three grounds).
- **`Negated`:** the trigger holds but none of the three grounds holds.
- **`Silent`:** the trigger fails. No admission to the examination and no exemption from it is present, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS39a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same decision with Nr. 1 (`factsHolds`, `Holds`) versus the same decision without any ground (`factsNoGround`, `Negated`). Only `obtained_by_unlautere_mittel` differs.
- `holds_requires_trigger_and_ground`: `Holds` forces the trigger and at least one of the three grounds.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/behoerde.json` (the examination authority) and `seats/beguenstigter.json` (the beneficiary). Each seat has one question per element and covers the three statutory grounds as separate questions.

`tests/mirror_cases.json` holds eight cases: four `Holds` cases (one per ground alone, and all grounds together), one `Negated` case (trigger present, no ground), two `Silent` cases (no trigger with and without grounds) and one isolated trigger flip from a `Holds` vector (`Silent`). Isolated flips of the grounds from their own `Holds` vectors all produce the same input vector (trigger present, no ground), so a single `Negated` case covers them.

## Scope and limits

The verdict only states whether the withdrawal conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, the hearing under Abs. 3, the notification duties under Abs. 2, or the consequences of the withdrawal for the examination result.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
