# EStG § 6c — Übertragung stiller Reserven bei der Veräußerung bestimmter Anlagegüter bei der Ermittlung des Gewinns nach § 4 Absatz 3 oder nach Durchschnittssätzen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 6c, 290128, 291414, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>§ 6b mit Ausnahme des § 6b Absatz 4 Nummer 1 ist entsprechend anzuwenden, wenn der Gewinn nach § 4 Absatz 3 oder die Einkünfte aus Land- und Forstwirtschaft nach Durchschnittssätzen ermittelt werden. <SUP class="Rec">2</SUP>Soweit nach § 6b Absatz 3 eine Rücklage gebildet werden kann, ist ihre Bildung als Betriebsausgabe (Abzug) und ihre Auflösung als Betriebseinnahme (Zuschlag) zu behandeln; der Zeitraum zwischen Abzug und Zuschlag gilt als Zeitraum, in dem die Rücklage bestanden hat.</P><P>(2) <SUP class="Rec">1</SUP>Voraussetzung für die Anwendung des Absatzes 1 ist, dass die Wirtschaftsgüter, bei denen ein Abzug von den Anschaffungs- oder Herstellungskosten oder von dem Wert nach § 6b Absatz 5 vorgenommen worden ist, in besondere, laufend zu führende Verzeichnisse aufgenommen werden. <SUP class="Rec">2</SUP>In den Verzeichnissen sind der Tag der Anschaffung oder Herstellung, die Anschaffungs- oder Herstellungskosten, der Abzug nach § 6b Absatz 1 und 3 in Verbindung mit Absatz 1, die Absetzungen für Abnutzung, die Abschreibungen sowie die Beträge nachzuweisen, die nach § 6b Absatz 3 in Verbindung mit Absatz 1 als Betriebsausgaben (Abzug) oder Betriebseinnahmen (Zuschlag) behandelt worden sind.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 6c Abs. 2 Satz 1** (Voraussetzung für die Anwendung des Absatzes 1: Aufnahme der Wirtschaftsgüter mit Abzug in besondere, laufend zu führende Verzeichnisse). The Abs. 1 premise (Gewinnermittlung nach § 4 Abs. 3 oder Durchschnittssätze) is modelled as one element because Abs. 2 Satz 1 makes the register requirement a condition of applying Abs. 1.

Out of scope: Abs. 1 Satz 2 (Behandlung von Bildung und Auflösung der Rücklage als Betriebsausgabe und Betriebseinnahme), Abs. 2 Satz 2 (Inhalt der Verzeichnisse, the list of records to be kept), the content of § 6b Abs. 4 Nr. 1 and § 6b Abs. 1, 3 and 5 (cross-references only), and the Rechtsfolge of § 6b being applied entsprechend. The consequence is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `abzug_vorgenommen` (trigger) | BOOL | `bei denen ein Abzug von den Anschaffungs- oder Herstellungskosten oder von dem Wert nach § 6b Absatz 5 vorgenommen worden ist` (Abs. 2 Satz 1) | `abzugVorgenommen` |
| `gewinnermittlung_abs3_oder_durchschnitt` | BOOL | `wenn der Gewinn nach § 4 Absatz 3 oder die Einkünfte aus Land- und Forstwirtschaft nach Durchschnittssätzen ermittelt werden` (Abs. 1 Satz 1, referred to by `Voraussetzung für die Anwendung des Absatzes 1`) | `gewinnermittlungAbs3OderDurchschnitt` |
| `verzeichnis_aufgenommen` | BOOL | `in besondere, laufend zu führende Verzeichnisse aufgenommen werden` (Abs. 2 Satz 1) | `verzeichnisAufgenommen` |

Both alternatives of the profit-method element (`§ 4 Absatz 3` and `Durchschnittssätzen` for Land- und Forstwirtschaft) are covered by one element and by both seat questions. Both alternatives of the trigger (`Anschaffungs- oder Herstellungskosten` and `Wert nach § 6b Absatz 5`) are covered by the trigger element and its seat questions.

No element is an integer: the slice states no amount, period or count that is modelled. The Verzeichnis content of Abs. 2 Satz 2 (dates, costs, Absetzungen) is not modelled.

## Verdict rule

- **`Holds`:** the trigger holds, `gewinnermittlung_abs3_oder_durchschnitt` holds and `verzeichnis_aufgenommen` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the profit-method premise or the register requirement fails. Examples: `Negated` with the asset not recorded (`factsNoRecord`), and `Negated` with the profit method absent (`factsNoMethod`).
- **`Silent`:** the trigger fails. No deduction was made for the asset, so Abs. 2 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS6c`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same asset with the profit-method premise met and the register requirement met, `Holds`, versus the same asset with the register requirement absent, `Negated`. Only `verzeichnis_aufgenommen` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the profit-method premise and the register requirement.
- `silent_requires_no_deduction`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtige_person.json` (Steuerpflichtige Person) and `seats/finanzbehoerde.json` (Finanzbehörde). `tests/mirror_cases.json` holds eight cases, which are all eight distinct Boolean vectors over the three elements: `Holds` (all true), one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the two others give `Negated`), and the remaining combinations.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 (with the Abs. 1 premise) are met in the input facts. It does not model whether the register is kept in the required form, the content of the records under Abs. 2 Satz 2, the amounts of the deduction, or the later Zuschlag under § 6b Abs. 3 or the Rücklage rules of Abs. 1 Satz 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
