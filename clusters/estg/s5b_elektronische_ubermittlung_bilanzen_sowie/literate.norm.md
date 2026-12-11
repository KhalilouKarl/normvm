# EStG § 5b — Elektronische Übermittlung von Bilanzen sowie Gewinn- und Verlustrechnungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 5b, 236993, 238814, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Wird der Gewinn nach § 4 Absatz 1, § 5 oder § 5a ermittelt, so ist der Inhalt der Bilanz, der Gewinn- und Verlustrechnung jeweils einschließlich der unverdichteten Kontennachweise mit Kontensalden sowie der Anlagenspiegel und das diesem zugrundeliegende Anlagenverzeichnis nach amtlich vorgeschriebenem Datensatz durch Datenfernübertragung zu übermitteln. <SUP class="Rec">2</SUP>Enthält die Bilanz Ansätze oder Beträge, die den steuerlichen Vorschriften nicht entsprechen, so sind diese Ansätze oder Beträge durch Zusätze oder Anmerkungen den steuerlichen Vorschriften anzupassen und nach amtlich vorgeschriebenem Datensatz durch Datenfernübertragung zu übermitteln. <SUP class="Rec">3</SUP>Der Steuerpflichtige kann auch eine den steuerlichen Vorschriften entsprechende Bilanz nach amtlich vorgeschriebenem Datensatz durch Datenfernübertragung übermitteln; Satz 1 gilt insoweit entsprechend. <SUP class="Rec">4</SUP>Im Fall der Eröffnung des Betriebs sind die Sätze 1 bis 3 entsprechend anzuwenden; dies gilt auch für solche Bilanzen, die für andere steuerliche Zwecke zu erstellen sind. <SUP class="Rec">5</SUP>Liegt ein Anhang, ein Lagebericht, ein Prüfungsbericht oder ein Verzeichnis nach § 5 Absatz 1 Satz 2 vor, so sind diese nach amtlich vorgeschriebenem Datensatz durch Datenfernübertragung zu übermitteln. <SUP class="Rec">6</SUP>Bei der Gewinnermittlung nach § 5a ist das besondere Verzeichnis nach § 5a Absatz 4 nach amtlich vorgeschriebenem Datensatz durch Datenfernübertragung zu übermitteln.</P><P>(2) <SUP class="Rec">1</SUP>Auf Antrag kann die Finanzbehörde zur Vermeidung unbilliger Härten auf eine elektronische Übermittlung verzichten. <SUP class="Rec">2</SUP>§ 150 Absatz 8 der Abgabenordnung gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 5b Abs. 2** (Verzicht auf die elektronische Übermittlung auf Antrag, zur Vermeidung unbilliger Härten). Satz 1 carries the conditions (`Auf Antrag kann die Finanzbehörde zur Vermeidung unbilliger Härten auf eine elektronische Übermittlung verzichten.`). Satz 2 (`§ 150 Absatz 8 der Abgabenordnung gilt entsprechend.`) is a cross-reference and is not modelled.

Out of scope: Abs. 1 (the transmission duty itself, including its Satz 2 to Satz 6 content rules, which are consequences rather than conditions). The trigger `profit_determined_4_1_5_5a` takes over the scope of Abs. 1 Satz 1 (`Wird der Gewinn nach § 4 Absatz 1, § 5 oder § 5a ermittelt`), because Abs. 2 waives a transmission that Abs. 1 requires.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `profit_determined_4_1_5_5a` (trigger) | BOOL | `Wird der Gewinn nach § 4 Absatz 1, § 5 oder § 5a ermittelt` (Abs. 1 Satz 1, scope) | `profit_determined_4_1_5_5a` |
| `request_filed` | BOOL | `Auf Antrag` (Abs. 2 Satz 1) | `request_filed` |
| `hardship_avoidance` | BOOL | `zur Vermeidung unbilliger Härten` (Abs. 2 Satz 1) | `hardship_avoidance` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`kann ... verzichten`) is not an input element. `Holds` means that the conditions of the waiver are met. The discretion of the Finanzbehörde (`kann`) is not modelled.

## Verdict rule

- **`Holds`:** the trigger holds, an application has been filed and the waiver is needed to avoid unfair hardship (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the application or the hardship condition is absent.
- **`Silent`:** the trigger fails. The profit is not determined under § 4 Abs. 1, § 5 or § 5a, so § 5b Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS5b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same profit determination and hardship condition with the application present, `Holds`, versus the application absent, `Negated`. Only `request_filed` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the application and the hardship condition.
- `silent_requires_no_scope`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzbehoerde.json` (Finanzbehörde). The trigger seat questions name all three statutory alternatives of § 4 Abs. 1, § 5 and § 5a.

`tests/mirror_cases.json` holds six cases with distinct input vectors: `Holds` (all conditions), `Negated` (application absent), `Negated` (hardship absent), `Negated` (both absent), `Silent` (trigger absent) and `Silent` (all false). Isolated flips from the `Holds` vector are covered: the application flip and the hardship flip give `Negated`, and the trigger flip gives `Silent`.

## Scope and limits

The verdict only states whether the conditions of § 5b Abs. 2 Satz 1 are met in the input facts. It does not model the discretionary decision of the Finanzbehörde, how the hardship is established, the content of the transmission under Abs. 1, or the procedure referred to in the cross-reference of Satz 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
