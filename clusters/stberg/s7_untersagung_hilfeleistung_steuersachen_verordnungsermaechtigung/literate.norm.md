# StBerG § 7 — Untersagung der Hilfeleistung in Steuersachen; Verordnungsermächtigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 7, 87737, 89635, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Das für den Sitz einer Person oder Vereinigung zuständige Finanzamt kann Personen und Vereinigungen, die nach § 4a Absatz 1 Satz 1, § 4b Absatz 1 Satz 1 oder 3, § 4c Absatz 1 Nummer 4, § 4d oder § 6 Absatz 1 geschäftsmäßig Hilfe in Steuersachen leisten, die weitere Erbringung dieser Hilfeleistung für längstens fünf Jahre untersagen, wenn begründete Tatsachen die Annahme dauerhaft unsachgemäßer Tätigkeit zum Nachteil der Rechtsuchenden oder des Rechtsverkehrs rechtfertigen. Das ist insbesondere der Fall, wenn erhebliche Verstöße gegen die Vorgaben des § 4a Absatz 1 Satz 1 Nummer 3, des § 4b Absatz 2 oder des § 6 Absatz 2 vorliegen. Besteht in den Fällen des Satzes 1 kein Sitz im Inland, so kann ein Finanzamt, in dessen Zuständigkeitsbereich eine Hilfeleistung erbracht wurde, die Untersagung aussprechen.</P><P>(2) Die bestandskräftige Untersagung ist dem Bundesamt für Justiz mitzuteilen und von diesem öffentlich bekanntzumachen. § 16 Absatz 2 Nummer 2 und Absatz 3 sowie § 17 des Rechtsdienstleistungsgesetzes gelten entsprechend. § 30 der Abgabenordnung steht dem nicht entgegen.</P><P>(3) Von der Untersagung bleibt die Befugnis, unentgeltliche geschäftsmäßige Hilfe in Steuersachen an Angehörige im Sinne des § 15 der Abgabenordnung zu leisten, unberührt.</P><P>(4) Die Landesregierungen werden ermächtigt, durch Rechtsverordnung die den Finanzämtern nach Absatz 1 Satz 1 und 3 zugewiesene Aufgabe auf eine andere Landesfinanzbehörde oder auf ein Finanzamt für die Bezirke mehrerer Finanzämter zu übertragen. Die Aufgabe kann mit Zustimmung des anderen Landes auch auf eine Landesfinanzbehörde eines anderen Landes übertragen werden. Die Landesregierungen können die Ermächtigungen nach den Sätzen 1 und 2 durch Rechtsverordnung auf die jeweils für die Finanzverwaltung oberste Landesbehörde übertragen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 7 Abs. 3** (Befugnis zur unentgeltlichen geschäftsmäßigen Hilfe an Angehörige, die von der Untersagung unberührt bleibt). Sentence 1 of Abs. 3 carries the conditions: `unentgeltliche geschäftsmäßige Hilfe in Steuersachen an Angehörige im Sinne des § 15 der Abgabenordnung`.

Out of scope: Abs. 1 (the Untersagung by the Finanzamt, its requirements and its duration), Abs. 2 (notification to the Bundesamt für Justiz), and Abs. 4 (authorization of the Landesregierungen). Abs. 1 was considered first, but its slice states only the trigger and one further condition (`begründete Tatsachen`), which is too few for six distinct test vectors without adding elements the text does not state. Abs. 1 Satz 2 (`insbesondere der Fall, wenn`) is an example and not a required condition, so it is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `geschaeftsmaessige_hilfe_in_steuersachen` (trigger) | BOOL | `geschäftsmäßige Hilfe in Steuersachen` (Abs. 3, presupposed by `unentgeltliche geschäftsmäßige Hilfe`) | `geschaeftsmaessig` |
| `unentgeltlich` | BOOL | `unentgeltliche` | `unentgeltlich` |
| `an_angehoerige_15_ao` | BOOL | `an Angehörige im Sinne des § 15 der Abgabenordnung` | `angehoerige` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`Befugnis ... bleibt ... unberührt`) is not an input element. `Holds` means that the conditions of Abs. 3 are met, so the carve-out applies.

## Verdict rule

- **`Holds`:** the trigger holds, `unentgeltlich` holds and `an_angehoerige_15_ao` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the help is not free of charge or is not provided to relatives within the meaning of § 15 AO. Example: `Negated` with `unentgeltlich` absent (`factsPaid`).
- **`Silent`:** the trigger fails. No commercial help in tax matters is provided, so Abs. 3 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS7`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same help to relatives, free of charge, `Holds`, versus the same help charged for, `Negated`. Only `unentgeltlich` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/finanzamt.json` (Finanzamt, the authority that may issue the Untersagung) and `seats/hilfeleistende.json` (the person or association providing the help). `tests/mirror_cases.json` holds seven cases: `Holds`, `Silent` (no commercial help, all false), `Silent` (trigger flip from the `Holds` vector), `Negated` (one isolated flip per condition), and `Negated` (both conditions failing).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 are met in the input facts. It does not model the Untersagung under Abs. 1, the content of § 15 AO, how the facts are established, or any procedural consequence.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
