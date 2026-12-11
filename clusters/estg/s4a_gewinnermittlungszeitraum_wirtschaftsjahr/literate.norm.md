# EStG § 4a — Gewinnermittlungszeitraum, Wirtschaftsjahr

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 4a, 175299, 177523, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Bei Land- und Forstwirten und bei Gewerbetreibenden ist der Gewinn nach dem Wirtschaftsjahr zu ermitteln. <SUP class="Rec">2</SUP>Wirtschaftsjahr ist <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>bei Land- und Forstwirten der Zeitraum vom 1. Juli bis zum 30. Juni. <SUP class="Rec">2</SUP>Durch Rechtsverordnung kann für einzelne Gruppen von Land- und Forstwirten ein anderer Zeitraum bestimmt werden, wenn das aus wirtschaftlichen Gründen erforderlich ist;</LA></DD><DT>2.</DT><DD Font="normal"><LA>bei Gewerbetreibenden, deren Firma im Handelsregister eingetragen ist, der Zeitraum, für den sie regelmäßig Abschlüsse machen. <SUP class="Rec">2</SUP>Die Umstellung des Wirtschaftsjahres auf einen vom Kalenderjahr abweichenden Zeitraum ist steuerlich nur wirksam, wenn sie im Einvernehmen mit dem Finanzamt vorgenommen wird;</LA></DD><DT>3.</DT><DD Font="normal"><LA>bei anderen Gewerbetreibenden das Kalenderjahr. <SUP class="Rec">2</SUP>Sind sie gleichzeitig buchführende Land- und Forstwirte, so können sie mit Zustimmung des Finanzamts den nach Nummer 1 maßgebenden Zeitraum als Wirtschaftsjahr für den Gewerbebetrieb bestimmen, wenn sie für den Gewerbebetrieb Bücher führen und für diesen Zeitraum regelmäßig Abschlüsse machen.</LA></DD></DL></P><P>(2) Bei Land- und Forstwirten und bei Gewerbetreibenden, deren Wirtschaftsjahr vom Kalenderjahr abweicht, ist der Gewinn aus Land- und Forstwirtschaft oder aus Gewerbebetrieb bei der Ermittlung des Einkommens in folgender Weise zu berücksichtigen: <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Bei Land- und Forstwirten ist der Gewinn des Wirtschaftsjahres auf das Kalenderjahr, in dem das Wirtschaftsjahr beginnt, und auf das Kalenderjahr, in dem das Wirtschaftsjahr endet, entsprechend dem zeitlichen Anteil aufzuteilen. <SUP class="Rec">2</SUP>Bei der Aufteilung sind Veräußerungsgewinne im Sinne des § 14 auszuscheiden und dem Gewinn des Kalenderjahres hinzuzurechnen, in dem sie entstanden sind;</LA></DD><DT>2.</DT><DD Font="normal"><LA>bei Gewerbetreibenden gilt der Gewinn des Wirtschaftsjahres als in dem Kalenderjahr bezogen, in dem das Wirtschaftsjahr endet.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 4a Abs. 1 Satz 2 Nr. 2, zweiter Satz** (the sentence `Die Umstellung des Wirtschaftsjahres auf einen vom Kalenderjahr abweichenden Zeitraum ist steuerlich nur wirksam, wenn sie im Einvernehmen mit dem Finanzamt vorgenommen wird;`). The scope of Nr. 2 is set by `bei Gewerbetreibenden, deren Firma im Handelsregister eingetragen ist`.

Out of scope: Abs. 1 Satz 1 (profit by Wirtschaftsjahr), Abs. 1 Satz 2 Nr. 1 (Land- und Forstwirte, including the Rechtsverordnung) and Nr. 3 (other Gewerbetreibende, calendar year), Abs. 1 Satz 3 (Gewerbebetrieb with Zustimmung des Finanzamts), and Abs. 2 (attribution of profit in the income determination). The consequence `steuerlich nur wirksam` is not an input element; `Holds` means that the change is effective under this sentence.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `umstellung_wirtschaftsjahr` (trigger) | BOOL | `Die Umstellung des Wirtschaftsjahres auf einen vom Kalenderjahr abweichenden Zeitraum` | `umstellungWirtschaftsjahr` |
| `firma_im_handelsregister` | BOOL | `bei Gewerbetreibenden, deren Firma im Handelsregister eingetragen ist` (Nr. 2 scope) | `firmaImHandelsregister` |
| `einvernehmen_finanzamt` | BOOL | `wenn sie im Einvernehmen mit dem Finanzamt vorgenommen wird` | `einvernehmenFinanzamt` |

No element is an integer: the slice states no amount, period in days or rate for this sentence. The period in Nr. 2 (`der Zeitraum, für den sie regelmäßig Abschlüsse machen`) is not a threshold and is not modelled.

## Verdict rule

- **`Holds`:** the trigger holds, the Firma is registered in the Handelsregister and the change is made in agreement with the Finanzamt (`holds` = `all` of the three elements).
- **`Negated`:** the change is made but a condition fails (no Einvernehmen, or no registered Firma).
- **`Silent`:** the trigger fails. No change of the Wirtschaftsjahr occurs, so the sentence is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS4a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same change with a registered Firma, `Holds`, versus the same change without the Einvernehmen, `Negated`. Only `einvernehmen_finanzamt` differs.
- `holds_requires_all_elements`: `Holds` forces all three elements.
- `silent_requires_no_change`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger, Gewerbetreibender) and `seats/finanzamt.json` (Finanzamt). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (multiple failures), `Silent` (no change, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; the Firma flip and the Einvernehmen flip give `Negated`).

## Scope and limits

The verdict only states whether the conditions of the second sentence of Nr. 2 are met in the input facts. Nr. 2 is read as the scope of the sentence, so a trader without a registered Firma is reported as `Negated` for this sentence, meaning the sentence does not yield an effective change. The model does not decide how the Einvernehmen is established or documented, nor the tax consequences of an effective or ineffective change in any given year.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
