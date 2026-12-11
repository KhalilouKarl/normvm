# GewStG § 7 — Gewerbeertrag

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(gewstg, § 7, 43995, 46955, 1f4e7ee6607f51658062302ae3837bb486f144b7b148df540529427ce2b1f2a9) -->
```xml-slice
<Content><P><SUP class="Rec">1</SUP>Gewerbeertrag ist der nach den Vorschriften des Einkommensteuergesetzes oder des Körperschaftsteuergesetzes zu ermittelnde Gewinn aus dem Gewerbebetrieb, der bei der Ermittlung des Einkommens für den dem Erhebungszeitraum (§ 14) entsprechenden Veranlagungszeitraum zu berücksichtigen ist, vermehrt und vermindert um die in den §§ 8 und 9 bezeichneten Beträge. <SUP class="Rec">2</SUP>Zum Gewerbeertrag gehört auch der Gewinn aus der Veräußerung oder Aufgabe <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">des Betriebs oder eines Teilbetriebs einer Mitunternehmerschaft,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">des Anteils eines Gesellschafters, der als Unternehmer (Mitunternehmer) des Betriebs einer Mitunternehmerschaft anzusehen ist,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">des Anteils eines persönlich haftenden Gesellschafters einer Kommanditgesellschaft auf Aktien,</LA></DD></DL>soweit er nicht auf eine natürliche Person als unmittelbar beteiligter Mitunternehmer entfällt. <SUP class="Rec">3</SUP>Der nach § 5a des Einkommensteuergesetzes ermittelte Gewinn einschließlich der Hinzurechnungen nach § 5a Absatz 4 und 4a des Einkommensteuergesetzes und das nach § 8 Absatz 1 Satz 3 des Körperschaftsteuergesetzes ermittelte Einkommen gelten als Gewerbeertrag nach Satz 1. <SUP class="Rec">4</SUP>§ 3 Nr. 40 und § 3c Abs. 2 des Einkommensteuergesetzes sind bei der Ermittlung des Gewerbeertrags einer Mitunternehmerschaft anzuwenden, soweit an der Mitunternehmerschaft natürliche Personen unmittelbar oder mittelbar über eine oder mehrere Personengesellschaften beteiligt sind; im Übrigen ist § 8b des Körperschaftsteuergesetzes anzuwenden. <SUP class="Rec">5</SUP>Bei der Ermittlung des Gewerbeertrags einer Kapitalgesellschaft, auf die § 8 Abs. 7 Satz 1 Nr. 2 des Körperschaftsteuergesetzes anzuwenden ist, ist § 8 Abs. 9 Satz 1 bis 3 des Körperschaftsteuergesetzes entsprechend anzuwenden; ein sich danach bei der jeweiligen Sparte im Sinne des § 8 Abs. 9 Satz 1 des Körperschaftsteuergesetzes ergebender negativer Gewerbeertrag darf nicht mit einem positiven Gewerbeertrag aus einer anderen Sparte im Sinne des § 8 Abs. 9 Satz 1 des Körperschaftsteuergesetzes ausgeglichen werden. <SUP class="Rec">6</SUP>§ 50d Abs. 10 des Einkommensteuergesetzes ist bei der Ermittlung des Gewerbeertrags entsprechend anzuwenden. <SUP class="Rec">7</SUP>Hinzurechnungsbeträge im Sinne des § 10 Absatz 1 des Außensteuergesetzes sind Einkünfte, die in einer inländischen Betriebsstätte anfallen. <SUP class="Rec">8</SUP>Einkünfte, die in einer ausländischen Betriebsstätte anfallen und nach den §§ 7 bis 13 des Außensteuergesetzes steuerpflichtig wären, falls diese Betriebsstätte eine ausländische Gesellschaft im Sinne dieser Vorschriften wäre, gelten als in einer inländischen Betriebsstätte erzielt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 7 Satz 2** (Gewinn aus der Veräußerung oder Aufgabe, Nr. 1 bis 3, soweit er nicht auf eine natürliche Person als unmittelbar beteiligter Mitunternehmer entfällt). The other subsections are out of scope: § 7 Satz 1 (Definition by reference to EStG/KStG and §§ 8, 9), Satz 3 to 8 (deeming and cross-references to §§ 5a, 8b KStG, 3 Nr. 40 EStG, 50d Abs. 10 EStG, AStG).

| Element id | Statutory words (verbatim slice) | Kind |
|---|---|---|
| `disposal_or_abandonment` | "Zum Gewerbeertrag gehört auch der Gewinn aus der Veräußerung oder Aufgabe" (Satz 2) | BOOL (trigger) |
| `listed_object` | "des Betriebs oder eines Teilbetriebs einer Mitunternehmerschaft" (Nr. 1), "des Anteils eines Gesellschafters, der als Unternehmer (Mitunternehmer) des Betriebs einer Mitunternehmerschaft anzusehen ist" (Nr. 2), "des Anteils eines persönlich haftenden Gesellschafters einer Kommanditgesellschaft auf Aktien" (Nr. 3) | BOOL |
| `natural_person_share` | "soweit er nicht auf eine natürliche Person als unmittelbar beteiligter Mitunternehmer entfällt" | BOOL |

### Verdict rule

- `trigger` = `disposal_or_abandonment`. If false, the verdict is **Silent** (sentence 2 is not engaged).
- `holds` = `disposal_or_abandonment` AND `listed_object` AND NOT `natural_person_share`. If true, the verdict is **Holds**.
- Otherwise the verdict is **Negated**.

### Scope and simplifications

- The word "soweit" (partial inclusion) is modelled as a single Boolean condition `natural_person_share`, which means the whole gain is attributed to a natural person or it is not. A proportional split is not modelled.
- The consequence "gehört zum Gewerbeertrag" is not an element; `Holds` already means that the consequence applies.
- No integer element is used, because Satz 2 states no numeric threshold.
- Contested points of reading, if any, are not recorded in `registers/forks.json`.

### Witnesses

`core.lean`: `silent_witness`, `negated_witness` (natural-person share), `holds_witness`, `boundary_witness` (flipping only `natural_person_share` from false to true turns Holds into Negated), `holds_requires_all_elements`, `silent_requires_no_disposal`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

### Opposing seats

`seats/gemeinde.json` (levying municipality) and `seats/mitunternehmer.json` (co-entrepreneur). Both map exactly the three element ids and cover every alternative of Nr. 1 to 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
