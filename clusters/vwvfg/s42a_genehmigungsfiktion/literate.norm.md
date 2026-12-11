# VwVfG § 42a — Genehmigungsfiktion

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 42a, 118220, 119144, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Eine beantragte Genehmigung gilt nach Ablauf einer für die Entscheidung festgelegten Frist als erteilt (Genehmigungsfiktion), wenn dies durch Rechtsvorschrift angeordnet und der Antrag hinreichend bestimmt ist. Die Vorschriften über die Bestandskraft von Verwaltungsakten und über das Rechtsbehelfsverfahren gelten entsprechend.</P><P>(2) Die Frist nach Absatz 1 Satz 1 beträgt drei Monate, soweit durch Rechtsvorschrift nichts Abweichendes bestimmt ist. Die Frist beginnt mit Eingang der vollständigen Unterlagen. Sie kann einmal angemessen verlängert werden, wenn dies wegen der Schwierigkeit der Angelegenheit gerechtfertigt ist. Die Fristverlängerung ist zu begründen und rechtzeitig mitzuteilen.</P><P>(3) Auf Verlangen ist demjenigen, dem der Verwaltungsakt nach § 41 Abs. 1 hätte bekannt gegeben werden müssen, der Eintritt der Genehmigungsfiktion schriftlich zu bescheinigen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 42a Abs. 1 Satz 1** (Genehmigungsfiktion: eine beantragte Genehmigung gilt nach Ablauf einer für die Entscheidung festgelegten Frist als erteilt, wenn dies durch Rechtsvorschrift angeordnet und der Antrag hinreichend bestimmt ist). Abs. 1 Satz 2 (entsprechende Geltung der Vorschriften über die Bestandskraft und das Rechtsbehelfsverfahren) is a legal-effect cross-reference and is not modelled. Out of scope: Abs. 2 (three-month period, start of the period, one extension, reasons for the extension) and Abs. 3 (written certificate on request). Abs. 1 states no number, so no integer element is used.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `genehmigung_beantragt` (trigger) | BOOL | `Eine beantragte Genehmigung` | `genehmigungBeantragt` |
| `frist_abgelaufen` | BOOL | `nach Ablauf einer für die Entscheidung festgelegten Frist` | `fristAbgelaufen` |
| `durch_rechtsvorschrift_angeordnet` | BOOL | `wenn dies durch Rechtsvorschrift angeordnet` | `durchRechtsvorschriftAngeordnet` |
| `antrag_hinreichend_bestimmt` | BOOL | `der Antrag hinreichend bestimmt ist` | `antragHinreichendBestimmt` |

The consequence (`gilt ... als erteilt`) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met and the fiction applies.

## Verdict rule

- **`Holds`:** the trigger holds and `frist_abgelaufen`, `durch_rechtsvorschrift_angeordnet` and `antrag_hinreichend_bestimmt` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three conditions fails.
- **`Silent`:** the trigger fails. No approval has been applied for, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS42a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application with all conditions met, `Holds`, versus the same application without a legal provision ordering the fiction, `Negated`. Only `durch_rechtsvorschrift_angeordnet` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and all three conditions.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller.json` (Antragsteller) and `seats/behoerde.json` (Behörde). `tests/mirror_cases.json` holds seven cases: `Holds` (all conditions met), `Negated` (multiple failures), `Silent` (no application, all false), `Silent` (trigger flipped, others held as in `Holds`), and one isolated flip per condition from the `Holds` vector (each gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model the deadline calculation under Abs. 2, the extension of the deadline, the reasons for an extension, the certificate under Abs. 3, or the legal consequences of the fiction under Abs. 1 Satz 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
