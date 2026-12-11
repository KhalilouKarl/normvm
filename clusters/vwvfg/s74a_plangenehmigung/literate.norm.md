# VwVfG § 74a — Plangenehmigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 74a, 185670, 187728, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Anstelle eines Planfeststellungsbeschlusses kann eine Plangenehmigung erteilt werden, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Rechte anderer nicht oder nur unwesentlich beeinträchtigt werden oder die Betroffenen sich mit der Inanspruchnahme ihres Eigentums oder eines anderen Rechts einverstanden erklärt haben,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">mit den Trägern öffentlicher Belange, deren Aufgabenbereich berührt wird, das Benehmen hergestellt worden ist und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">nicht andere Rechtsvorschriften eine Öffentlichkeitsbeteiligung vorschreiben, die den Anforderungen des § 73 Absatz 1 Satz 1 und 2, Absatz 2 und 3 sowie des § 73b entsprechen muss.</LA></DD></DL></P><P>(2) Auf die Erteilung einer Plangenehmigung sind die Vorschriften über das Planfeststellungsverfahren nicht anzuwenden. Die Plangenehmigung soll in elektronischer Form ergehen; § 69 Absatz 2 Satz 2 gilt entsprechend. Die Plangenehmigung ist dem Träger des Vorhabens, denjenigen, über deren Einwendungen entschieden worden ist, und den Vereinigungen, über deren Stellungnahmen entschieden worden ist, zuzustellen. Sind außer an den Träger des Vorhabens mehr als 50 Zustellungen vorzunehmen, so gilt § 74 Absatz 4 Satz 1 bis 3 und Absatz 5 entsprechend.</P><P>(3) Die Plangenehmigung hat die Rechtswirkungen der Planfeststellung. Vor Erhebung einer verwaltungsgerichtlichen Klage bedarf es keiner Nachprüfung in einem Vorverfahren. § 75a Absatz 1 und 2 gilt entsprechend.</P><P>(4) Abweichend von Absatz 1 Nummer 3 kann für ein Vorhaben, für das nach dem Gesetz über die Umweltverträglichkeitsprüfung eine Umweltverträglichkeitsprüfung durchzuführen ist, an Stelle eines Planfeststellungsbeschlusses eine Plangenehmigung erteilt werden. Die §§ 73 bis 73b gelten entsprechend mit Ausnahme von § 73 Absatz 2 Satz 4 und 5. Im Übrigen findet das Gesetz über die Umweltverträglichkeitsprüfung Anwendung.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 74a Abs. 1** (Anstelle eines Planfeststellungsbeschlusses kann eine Plangenehmigung erteilt werden, wenn ...). The three numbered conditions Nr. 1 to 3 are conjunctive, joined by the sentence structure of the subsection. The Eingangssatz supplies the trigger element.

Out of scope: Abs. 2 (inapplicability of the Planfeststellungsverfahren rules, electronic form, service and the count of more than 50 service acts), Abs. 3 (legal effects of the Planfeststellung and the absence of a preliminary review procedure before an action), and Abs. 4 (Vorhaben subject to an environmental impact assessment). The cross-references to § 69, § 73, § 73b, § 74 and § 75a appear only as references and are not modelled. Abs. 1 Nr. 1 contains two alternatives in one condition (unwesentliche Beeinträchtigung or Einverständnis); they form one element with both alternatives. The slice states no amount, period or count for Abs. 1, so no integer element is used.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `anstelle_planfeststellungsbeschluss` (trigger) | BOOL | `Anstelle eines Planfeststellungsbeschlusses kann eine Plangenehmigung erteilt werden` | `anstellePlanfeststellung` |
| `rechte_unberuehrt_oder_einverstanden` | BOOL | `Rechte anderer nicht oder nur unwesentlich beeinträchtigt werden oder die Betroffenen sich mit der Inanspruchnahme ihres Eigentums oder eines anderen Rechts einverstanden erklärt haben` (Nr. 1) | `rechteUnberuehrtOderEinverstanden` |
| `benehmen_mit_traegern_hergestellt` | BOOL | `mit den Trägern öffentlicher Belange, deren Aufgabenbereich berührt wird, das Benehmen hergestellt worden ist` (Nr. 2) | `benehmenHergestellt` |
| `keine_andere_oeffentlichkeitsbeteiligung` | BOOL | `nicht andere Rechtsvorschriften eine Öffentlichkeitsbeteiligung vorschreiben, die den Anforderungen des § 73 Absatz 1 Satz 1 und 2, Absatz 2 und 3 sowie des § 73b entsprechen muss` (Nr. 3) | `keineAndereOeffentlichkeitsbeteiligung` |

The consequence (`kann ... erteilt werden`, `Rechtswirkungen der Planfeststellung`) is not an input element. `Holds` means that the conditions of Abs. 1 are met and the Plangenehmigung may be granted.

## Verdict rule

- **`Holds`:** the trigger holds, and `rechte_unberuehrt_oder_einverstanden`, `benehmen_mit_traegern_hergestellt` and `keine_andere_oeffentlichkeitsbeteiligung` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three conditions fails.
- **`Silent`:** the trigger fails. No Plangenehmigung in place of a Planfeststellungsbeschluss is considered, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS74a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same matter with all conditions met, `Holds`, versus the same matter with another legal provision prescribing a public participation, `Negated`. Only `keine_andere_oeffentlichkeitsbeteiligung` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and all three conditions.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/vorhabentraeger.json` (Träger des Vorhabens) and `seats/betroffener.json` (Betroffene oder Einwender). `tests/mirror_cases.json` holds seven cases: `Holds` (all conditions met), `Negated` (multiple failures), `Silent` (trigger false, all other elements false), and one isolated flip per element from the `Holds` vector (`PG74A-C4` trigger flip gives `Silent`; `PG74A-C5`, `PG74A-C6` and `PG74A-C7` give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, whether an environmental impact assessment is required, the content of the cross-referenced provisions, or the procedural consequences of a Plangenehmigung.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
