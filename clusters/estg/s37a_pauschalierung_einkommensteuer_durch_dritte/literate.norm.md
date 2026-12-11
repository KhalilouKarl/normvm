# EStG § 37a — Pauschalierung der Einkommensteuer durch Dritte

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 37a, 809695, 811327, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Das Finanzamt kann auf Antrag zulassen, dass das Unternehmen, das Sachprämien im Sinne des § 3 Nummer 38 gewährt, die Einkommensteuer für den Teil der Prämien, der nicht steuerfrei ist, pauschal erhebt. <SUP class="Rec">2</SUP>Bemessungsgrundlage der pauschalen Einkommensteuer ist der gesamte Wert der Prämien, die den im Inland ansässigen Steuerpflichtigen zufließen. <SUP class="Rec">3</SUP>Der Pauschsteuersatz beträgt 2,25 Prozent.</P><P>(2) <SUP class="Rec">1</SUP>Auf die pauschale Einkommensteuer ist § 40 Absatz 3 und 4 sinngemäß anzuwenden. <SUP class="Rec">2</SUP>Das Unternehmen hat die Prämienempfänger von der Steuerübernahme zu unterrichten.</P><P>(3) <SUP class="Rec">1</SUP>Über den Antrag entscheidet das Betriebsstättenfinanzamt des Unternehmens (§ 41a Absatz 1 Satz 1 Nummer 1). <SUP class="Rec">2</SUP>Hat das Unternehmen mehrere Betriebsstättenfinanzämter, so ist das Finanzamt der Betriebsstätte zuständig, in der die für die pauschale Besteuerung maßgebenden Prämien ermittelt werden. <SUP class="Rec">3</SUP>Die Genehmigung zur Pauschalierung wird mit Wirkung für die Zukunft erteilt und kann zeitlich befristet werden; sie erstreckt sich auf alle im Geltungszeitraum ausgeschütteten Prämien.</P><P>(4) Die pauschale Einkommensteuer gilt als Lohnsteuer und ist von dem Unternehmen in der Lohnsteuer-Anmeldung der Betriebsstätte im Sinne des Absatzes 3 anzumelden und spätestens am zehnten Tag nach Ablauf des für die Betriebsstätte maßgebenden Lohnsteuer-Anmeldungszeitraums an das Betriebsstättenfinanzamt abzuführen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 37a Abs. 1 Satz 1** (Zulassung der pauschalen Erhebung der Einkommensteuer auf Antrag durch das Finanzamt). Its words: `Das Finanzamt kann auf Antrag zulassen, dass das Unternehmen, das Sachprämien im Sinne des § 3 Nummer 38 gewährt, die Einkommensteuer für den Teil der Prämien, der nicht steuerfrei ist, pauschal erhebt.` The reference to § 3 Nummer 38 is not modelled; it is taken as given in the factual element `sachpraemien_gewaehrt`.

Out of scope: Abs. 1 Satz 2 (Bemessungsgrundlage) and Satz 3 (Pauschsteuersatz), which state a measure and a rate of the consequence; Abs. 2 (Anwendung von § 40 Abs. 3 und 4, Unterrichtung der Empfänger); Abs. 3 (Zuständigkeit, Wirkung und Befristung der Genehmigung); Abs. 4 (Anmeldung und Abführung). The Finanzamt's discretion expressed by `kann` is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `sachpraemien_gewaehrt` (trigger) | BOOL | `das Unternehmen, das Sachprämien im Sinne des § 3 Nummer 38 gewährt` | `sachpraemienGewaehrt` |
| `auf_antrag` | BOOL | `auf Antrag` | `aufAntrag` |
| `teil_nicht_steuerfrei` | BOOL | `für den Teil der Prämien, der nicht steuerfrei ist` | `teilNichtSteuerfrei` |

No element is an integer: the modelled sentence states no amount, period or count. The consequence (`zulassen`, `pauschal erhebt`) is not an input element. `Holds` means that the conditions of Satz 1 are met, not that a permission has been granted.

## Verdict rule

- **`Holds`:** `sachpraemien_gewaehrt`, `auf_antrag` and `teil_nicht_steuerfrei` all hold.
- **`Negated`:** the trigger holds but `auf_antrag` or `teil_nicht_steuerfrei` does not hold.
- **`Silent`:** the trigger fails. The company grants no Sachprämien, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS37a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with an application filed, `Holds`, versus the same facts without an application, `Negated`. Only `auf_antrag` differs.
- `holds_requires_all_elements`: `Holds` forces every element to hold.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/unternehmen.json` (Unternehmen) and `seats/finanzamt.json` (Finanzamt). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (no application and no taxable part), `Silent` (no premiums, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not decide whether the Finanzamt grants the application, does not compute the flat-rate tax, and does not model the procedure of Abs. 3 or the reporting duties of Abs. 2 and Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
