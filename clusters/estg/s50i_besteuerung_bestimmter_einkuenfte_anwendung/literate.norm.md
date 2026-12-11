# EStG § 50i — Besteuerung bestimmter Einkünfte und Anwendung von Doppelbesteuerungsabkommen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 50i, 1151074, 1155000, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Sind Wirtschaftsgüter des Betriebsvermögens oder sind Anteile im Sinne des § 17 <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">vor dem 29. Juni 2013 in das Betriebsvermögen einer Personengesellschaft im Sinne des § 15 Absatz 3 übertragen oder überführt worden,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">ist eine Besteuerung der stillen Reserven im Zeitpunkt der Übertragung oder Überführung unterblieben, und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">ist das Recht der Bundesrepublik Deutschland hinsichtlich der Besteuerung des Gewinns aus der Veräußerung oder Entnahme dieser Wirtschaftsgüter oder Anteile ungeachtet der Anwendung dieses Absatzes vor dem 1. Januar 2017 ausgeschlossen oder beschränkt worden,</LA></DD></DL>so ist der Gewinn, den ein Steuerpflichtiger, der im Sinne eines Abkommens zur Vermeidung der Doppelbesteuerung im anderen Vertragsstaat ansässig ist, aus der späteren Veräußerung oder Entnahme dieser Wirtschaftsgüter oder Anteile erzielt, ungeachtet entgegenstehender Bestimmungen des Abkommens zur Vermeidung der Doppelbesteuerung zu versteuern. <SUP class="Rec">2</SUP>Als Übertragung oder Überführung von Anteilen im Sinne des § 17 in das Betriebsvermögen einer Personengesellschaft gilt auch die Gewährung neuer Anteile an eine Personengesellschaft, die bisher auch eine Tätigkeit im Sinne des § 15 Absatz 1 Satz 1 Nummer 1 ausgeübt hat oder gewerbliche Einkünfte im Sinne des § 15 Absatz 1 Satz 1 Nummer 2 bezogen hat, im Rahmen der Einbringung eines Betriebs oder Teilbetriebs oder eines Mitunternehmeranteils dieser Personengesellschaft in eine Körperschaft nach § 20 des Umwandlungssteuergesetzes, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Einbringungszeitpunkt vor dem 29. Juni 2013 liegt,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Personengesellschaft nach der Einbringung als Personengesellschaft im Sinne des § 15 Absatz 3 fortbesteht und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">das Recht der Bundesrepublik Deutschland hinsichtlich der Besteuerung des Gewinns aus der Veräußerung oder Entnahme der neuen Anteile ungeachtet der Anwendung dieses Absatzes bereits im Einbringungszeitpunkt ausgeschlossen oder beschränkt ist oder vor dem 1. Januar 2017 ausgeschlossen oder beschränkt worden ist.</LA></DD></DL> <SUP class="Rec">3</SUP>Auch die laufenden Einkünfte aus der Beteiligung an der Personengesellschaft, auf die die in Satz 1 genannten Wirtschaftsgüter oder Anteile übertragen oder überführt oder der im Sinne des Satzes 2 neue Anteile gewährt wurden, sind ungeachtet entgegenstehender Bestimmungen des Abkommens zur Vermeidung der Doppelbesteuerung zu versteuern. <SUP class="Rec">4</SUP>Die Sätze 1 und 3 gelten sinngemäß, wenn Wirtschaftsgüter vor dem 29. Juni 2013 Betriebsvermögen eines Einzelunternehmens oder einer Personengesellschaft geworden sind, die deswegen Einkünfte aus Gewerbebetrieb erzielen, weil der Steuerpflichtige sowohl im überlassenden Betrieb als auch im nutzenden Betrieb allein oder zusammen mit anderen Gesellschaftern einen einheitlichen geschäftlichen Betätigungswillen durchsetzen kann und dem nutzenden Betrieb eine wesentliche Betriebsgrundlage zur Nutzung überlässt.</P><P>(2) Bei Einbringung nach § 20 des Umwandlungssteuergesetzes sind die Wirtschaftsgüter und Anteile im Sinne des Absatzes 1 abweichend von § 20 Absatz 2 Satz 2 des Umwandlungssteuergesetzes stets mit dem gemeinen Wert anzusetzen, soweit das Recht der Bundesrepublik Deutschland hinsichtlich der Besteuerung des Gewinns aus der Veräußerung der erhaltenen Anteile oder hinsichtlich der mit diesen im Zusammenhang stehenden Anteile im Sinne des § 22 Absatz 7 des Umwandlungssteuergesetzes ausgeschlossen oder beschränkt ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 50i Abs. 1 Satz 1** (Nr. 1 bis 3). The conditions are the words `Sind ... so` with the three numbered conditions Nr. 1 to 3 of Satz 1 (quoted in the table below). The consequence after `so` is not modelled as an element.

Out of scope: Abs. 1 Satz 2 (Gewährung neuer Anteile an eine Personengesellschaft), Abs. 1 Satz 3 (laufende Einkünfte), Abs. 1 Satz 4 (Wirtschaftsgüter eines Einzelunternehmens oder einer Personengesellschaft mit Überlassung), and Abs. 2 (Ansatz mit dem gemeinen Wert bei Einbringung nach § 20 UmwStG). The consequence sentence itself (the taxation "zu versteuern") is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `transferred_to_partnership_before_2013` (trigger) | BOOL | `Sind Wirtschaftsgüter des Betriebsvermögens oder sind Anteile im Sinne des § 17` ... `vor dem 29. Juni 2013 in das Betriebsvermögen einer Personengesellschaft im Sinne des § 15 Absatz 3 übertragen oder überführt worden` (Nr. 1) | `transferredToPartnershipBefore2013` |
| `untaxed_at_transfer` | BOOL | `ist eine Besteuerung der stillen Reserven im Zeitpunkt der Übertragung oder Überführung unterblieben` (Nr. 2) | `untaxedAtTransfer` |
| `german_right_restricted_before_2017` | BOOL | `ist das Recht der Bundesrepublik Deutschland hinsichtlich der Besteuerung des Gewinns aus der Veräußerung oder Entnahme dieser Wirtschaftsgüter oder Anteile ungeachtet der Anwendung dieses Absatzes vor dem 1. Januar 2017 ausgeschlossen oder beschränkt worden` (Nr. 3) | `germanRightRestricted2017` |

No element is an integer: the modelled sentence states dates, not day, euro or rate thresholds. The dates are carried inside the Boolean facts, so the boundary is tested by flipping the element. The "Satz 1 Nr. 1" date window (before 29 June 2013) is one element together with the transfer, and the "ausgeschlossen oder beschränkt" alternatives of Nr. 3 are one element.

## Verdict rule

- **`Holds`:** the trigger holds, `untaxed_at_transfer` holds and `german_right_restricted_before_2017` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two conditions fails. Example: `Negated` with the reserves taxed at transfer (`factsTaxedAtTransfer`).
- **`Silent`:** the trigger fails. No qualifying transfer is present, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS50i`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same transfer with all conditions met, `Holds`, versus the same transfer with `untaxed_at_transfer` false, `Negated`. Only `untaxed_at_transfer` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions.
- `silent_requires_no_transfer`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzamt.json` (Finanzamt). `tests/mirror_cases.json` holds six cases with six distinct input vectors: `Holds` (all true), `Silent` (trigger false with the other two true), `Silent` (all false), and `Negated` for each single flip of a condition from the `Holds` vector and for the double failure.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 Nr. 1 to 3 are met in the input facts. It does not establish the facts, does not model the calculation of the taxable gain, and does not model the treaty provisions that the consequence overrides.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
