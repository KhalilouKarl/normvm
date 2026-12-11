# ZPO § 850b — Bedingt pfändbare Bezüge

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 850b, 970880, 972476, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Unpfändbar sind ferner <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Renten, die wegen einer Verletzung des Körpers oder der Gesundheit zu entrichten sind;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Unterhaltsrenten, die auf gesetzlicher Vorschrift beruhen, sowie die wegen Entziehung einer solchen Forderung zu entrichtenden Renten;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">fortlaufende Einkünfte, die ein Schuldner aus Stiftungen oder sonst auf Grund der Fürsorge und Freigebigkeit eines Dritten oder auf Grund eines Altenteils oder Auszugsvertrags bezieht;</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Bezüge aus Witwen-, Waisen-, Hilfs- und Krankenkassen, die ausschließlich oder zu einem wesentlichen Teil zu Unterstützungszwecken gewährt werden, ferner Ansprüche aus Lebensversicherungen, die nur auf den Todesfall des Versicherungsnehmers abgeschlossen sind, wenn die Versicherungssumme 5 400 Euro nicht übersteigt.</LA></DD></DL></P><P>(2) Diese Bezüge können nach den für Arbeitseinkommen geltenden Vorschriften gepfändet werden, wenn die Vollstreckung in das sonstige bewegliche Vermögen des Schuldners zu einer vollständigen Befriedigung des Gläubigers nicht geführt hat oder voraussichtlich nicht führen wird und wenn nach den Umständen des Falles, insbesondere nach der Art des beizutreibenden Anspruchs und der Höhe der Bezüge, die Pfändung der Billigkeit entspricht.</P><P>(3) Das Vollstreckungsgericht soll vor seiner Entscheidung die Beteiligten hören.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 850b Abs. 2** (Pfändung der in Abs. 1 genannten Bezüge nach den für Arbeitseinkommen geltenden Vorschriften). Sentence 1 carries the conditions (`Diese Bezüge können nach den für Arbeitseinkommen geltenden Vorschriften gepfändet werden, wenn … und wenn …`). Abs. 1 Nr. 1 to 4 (the kinds of benefits and the 5 400 Euro threshold in Nr. 4) and Abs. 3 (hearing of the parties) are out of scope. Abs. 1 enters only as the Boolean trigger `income_listed_abs1`, because Abs. 2 refers to `Diese Bezüge`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `income_listed_abs1` (trigger) | BOOL | `Diese Bezüge` (Abs. 2), referring to the kinds in Abs. 1 Nr. 1 to 4 | `incomeListedAbs1` |
| `other_movables_insufficient` | BOOL | `wenn die Vollstreckung in das sonstige bewegliche Vermögen des Schuldners zu einer vollständigen Befriedigung des Gläubigers nicht geführt hat oder voraussichtlich nicht führen wird` | `otherMovablesInsufficient` |
| `pfaendung_billig` | BOOL | `wenn nach den Umständen des Falles, insbesondere nach der Art des beizutreibenden Anspruchs und der Höhe der Bezüge, die Pfändung der Billigkeit entspricht` | `pfaendungBillig` |

No element is an integer: Abs. 2 states no amount, period or count. The factors named after `insbesondere` (kind of claim, amount of the benefits) are considered inside the single equity element and are not separate inputs. The consequence (`gepfändet werden können`) is not an input element. `Holds` means that the conditions of Abs. 2 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `other_movables_insufficient` holds and `pfaendung_billig` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two conditions of Abs. 2 fails. Example: `Negated` with the equity condition failing.
- **`Silent`:** the trigger fails. The benefits are not of a kind listed in Abs. 1, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS850b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same benefits with both conditions met, `Holds`, versus the same benefits with the equity condition failing, `Negated`. Only `pfaendung_billig` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions.
- `silent_requires_trigger_absent`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger.json` (Gläubiger) and `seats/schuldner.json` (Schuldner). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (two failures), `Silent` (trigger absent, all other inputs false), `Silent` (trigger absent, other inputs true), and one isolated flip per condition from the `Holds` vector (`other_movables_insufficient` flipped gives `Negated`, `pfaendung_billig` flipped gives `Negated`). The trigger flip is the `Silent` case with the other inputs true.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model the Arbeitseinkommen rules that govern the garnishment, the kinds of benefits in Abs. 1, the hearing under Abs. 3, or how the facts are established.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
