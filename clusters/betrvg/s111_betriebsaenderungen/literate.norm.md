# BetrVG § 111 — Betriebsänderungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 111, 196887, 198247, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>In Unternehmen mit in der Regel mehr als zwanzig wahlberechtigten Arbeitnehmern hat der Unternehmer den Betriebsrat über geplante Betriebsänderungen, die wesentliche Nachteile für die Belegschaft oder erhebliche Teile der Belegschaft zur Folge haben können, rechtzeitig und umfassend zu unterrichten und die geplanten Betriebsänderungen mit dem Betriebsrat zu beraten. Der Betriebsrat kann in Unternehmen mit mehr als 300 Arbeitnehmern zu seiner Unterstützung einen Berater hinzuziehen; § 80 Abs. 4 gilt entsprechend; im Übrigen bleibt § 80 Abs. 3 unberührt. Als Betriebsänderungen im Sinne des Satzes 1 gelten <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Einschränkung und Stilllegung des ganzen Betriebs oder von wesentlichen Betriebsteilen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Verlegung des ganzen Betriebs oder von wesentlichen Betriebsteilen,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Zusammenschluss mit anderen Betrieben oder die Spaltung von Betrieben,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">grundlegende Änderungen der Betriebsorganisation, des Betriebszwecks oder der Betriebsanlagen,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Einführung grundlegend neuer Arbeitsmethoden und Fertigungsverfahren.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 111 Satz 1** (the sentence beginning „In Unternehmen mit in der Regel mehr als zwanzig wahlberechtigten Arbeitnehmern“, together with the catalogue of Betriebsänderungen Nr. 1 bis 5 that the same provision refers to as „Betriebsänderungen im Sinne des Satzes 1“). Out of scope: the second sentence (Berater, more than 300 employees, references to § 80 Abs. 3 and Abs. 4) and the legal consequence of the provision (duty to inform and to consult). The slice carries no Absatz number; the Satz numbering follows the reading stated here.

### Element mapping

| Element id | Kind | Statutory words in the slice | Role |
|---|---|---|---|
| `geplante_betriebsaenderung` | BOOL | „geplante Betriebsänderungen“ and the catalogue „Als Betriebsänderungen im Sinne des Satzes 1 gelten“ Nr. 1 bis 5 | trigger |
| `nachteile_moeglich` | BOOL | „die wesentliche Nachteile für die Belegschaft oder erhebliche Teile der Belegschaft zur Folge haben können“ | condition |
| `wahlberechtigte_arbeitnehmer` | ENUM (integer 0 to 100000) | „In Unternehmen mit in der Regel mehr als zwanzig wahlberechtigten Arbeitnehmern“ | condition (threshold `gt` 20) |

Notes on the mapping:
- `geplante_betriebsaenderung` is true when the planned measure is one of the five catalogue items: (1) Einschränkung und Stilllegung des ganzen Betriebs oder von wesentlichen Betriebsteilen; (2) Verlegung des ganzen Betriebs oder von wesentlichen Betriebsteilen; (3) Zusammenschluss mit anderen Betrieben oder die Spaltung von Betrieben; (4) grundlegende Änderungen der Betriebsorganisation, des Betriebszwecks oder der Betriebsanlagen; (5) Einführung grundlegend neuer Arbeitsmethoden und Fertigungsverfahren.
- `nachteile_moeglich` is true when the planned change may have the stated significant effect. The word „können“ makes it a possibility test, so the element is not a finding that a disadvantage occurs.
- `wahlberechtigte_arbeitnehmer` carries the integer the slice states („mehr als zwanzig“). The protocol has no plain count kind; ENUM is used here as a bounded integer and never to count months or years. The slice says „in der Regel“; the element takes the count as given and does not model the reference period.

### Verdict rule

- **Silent:** `geplante_betriebsaenderung` is false. § 111 Satz 1 is not engaged.
- **Holds:** `geplante_betriebsaenderung` and `nachteile_moeglich` are true and `wahlberechtigte_arbeitnehmer` is greater than 20.
- **Negated:** the trigger is true, but `nachteile_moeglich` is false or `wahlberechtigte_arbeitnehmer` is 20 or less.

`holds` = all(trigger, `nachteile_moeglich`, `wahlberechtigte_arbeitnehmer > 20`). `Holds` states only that the listed conditions of the provision are met. It does not state what follows from them.

### Witnesses (core.lean)

- `silent_witness`: no planned change, `Silent`.
- `negated_witness`: exactly 20 eligible employees, `Negated`.
- `holds_witness`: 21 eligible employees, planned change, possible disadvantage, `Holds`.
- `boundary_witness`: 20 versus 21 eligible employees with all other facts fixed, `Negated` versus `Holds`.
- `holds_requires_trigger` and `holds_requires_nachteil`: structural lemmas that `Holds` forces the trigger and the disadvantage element.

`export.lean` restates the verdict as `evalVerdict` with the same witnesses.

### Scope limits and open points

- Only the three conditions above are modelled. Facts such as the content of the planned measure beyond the catalogue, the timing („rechtzeitig“), the scope of the information („umfassend“) and the consultation are not inputs.
- The headcount is modelled as one number per undertaking. The slice does not define „wahlberechtigt“ or „in der Regel“; those terms are not decided here.
- Whether a planned change falls under which catalogue item in a given case is not decided by the element; the element takes that answer as input.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
