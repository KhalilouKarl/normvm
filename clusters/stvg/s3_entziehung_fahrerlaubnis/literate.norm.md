# StVG § 3 — Entziehung der Fahrerlaubnis

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stvg, § 3, 74673, 78318, 9a48cadb30ae28793d7f0658422bedaeba03788517a90807d23977439c51e7c2) -->
```xml-slice
<Content><P>(1) Erweist sich jemand als ungeeignet oder nicht befähigt zum Führen von Kraftfahrzeugen, so hat ihm die Fahrerlaubnisbehörde die Fahrerlaubnis zu entziehen. Bei einer ausländischen Fahrerlaubnis hat die Entziehung - auch wenn sie nach anderen Vorschriften erfolgt - die Wirkung einer Aberkennung des Rechts, von der Fahrerlaubnis im Inland Gebrauch zu machen. § 2 Abs. 7 und 8 gilt entsprechend.</P><P>(2) Mit der Entziehung erlischt die Fahrerlaubnis. Bei einer ausländischen Fahrerlaubnis erlischt das Recht zum Führen von Kraftfahrzeugen im Inland. Nach der Entziehung ist der Führerschein der Fahrerlaubnisbehörde abzuliefern oder zur Eintragung der Entscheidung vorzulegen. Satz 3 gilt nicht, sofern es sich um einen Führerschein handelt, der in einem anderen Mitgliedstaat der Europäischen Union oder einem anderen Vertragsstaat des Abkommens über den Europäischen Wirtschaftsraum ausgestellt wurde und dessen Inhaber seinen ordentlichen Wohnsitz nicht im Inland hat. Die Sätze 1 bis 4 gelten auch, wenn die Fahrerlaubnisbehörde die Fahrerlaubnis auf Grund anderer Vorschriften entzieht.</P><P>(3) Solange gegen den Inhaber der Fahrerlaubnis ein Strafverfahren anhängig ist, in dem die Entziehung der Fahrerlaubnis nach § 69 des Strafgesetzbuchs in Betracht kommt, darf die Fahrerlaubnisbehörde den Sachverhalt, der Gegenstand des Strafverfahrens ist, in einem Entziehungsverfahren nicht berücksichtigen. Dies gilt nicht, wenn die Fahrerlaubnis von einer Dienststelle der Bundeswehr, der Bundespolizei oder der Polizei für Dienstfahrzeuge erteilt worden ist.</P><P>(4) Will die Fahrerlaubnisbehörde in einem Entziehungsverfahren einen Sachverhalt berücksichtigen, der Gegenstand der Urteilsfindung in einem Strafverfahren gegen den Inhaber der Fahrerlaubnis gewesen ist, so kann sie zu dessen Nachteil vom Inhalt des Urteils insoweit nicht abweichen, als es sich auf die Feststellung des Sachverhalts oder die Beurteilung der Schuldfrage oder der Eignung zum Führen von Kraftfahrzeugen bezieht. Der Strafbefehl und die gerichtliche Entscheidung, durch welche die Eröffnung des Hauptverfahrens oder der Antrag auf Erlass eines Strafbefehls abgelehnt wird, stehen einem Urteil gleich; dies gilt auch für Bußgeldentscheidungen, soweit sie sich auf die Feststellung des Sachverhalts und die Beurteilung der Schuldfrage beziehen.</P><P>(5) Die Fahrerlaubnisbehörde darf der Polizei die verwaltungsbehördliche oder gerichtliche Entziehung der Fahrerlaubnis oder das Bestehen eines Fahrverbots übermitteln, soweit dies im Einzelfall für die polizeiliche Überwachung im Straßenverkehr erforderlich ist.</P><P>(6) Für die Erteilung des Rechts, nach vorangegangener Entziehung oder vorangegangenem Verzicht von einer ausländischen Fahrerlaubnis im Inland wieder Gebrauch zu machen, an Personen mit ordentlichem Wohnsitz im Ausland gelten die Vorschriften über die Neuerteilung einer Fahrerlaubnis nach vorangegangener Entziehung oder vorangegangenem Verzicht entsprechend.</P><P>(7) Durch Rechtsverordnung auf Grund des § 6 Absatz 1 Satz 1 Nummer 1 können Fristen und Voraussetzungen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">für die Erteilung einer neuen Fahrerlaubnis nach vorangegangener Entziehung oder nach vorangegangenem Verzicht oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">für die Erteilung des Rechts, nach vorangegangener Entziehung oder vorangegangenem Verzicht von einer ausländischen Fahrerlaubnis im Inland wieder Gebrauch zu machen, an Personen mit ordentlichem Wohnsitz im Ausland</LA></DD></DL>bestimmt werden.</P></Content>
```

## Modelled subsection

This cluster models **§ 3 Abs. 3 Satz 1 und 2** only: the protection of a pending criminal proceeding in a withdrawal procedure (*Schutz laufender Strafverfahren*). Abs. 1 (unfitness and withdrawal), Abs. 2 (extinction of the licence), Abs. 4 (binding effect of criminal judgments), Abs. 5 (police transmission), Abs. 6 (re-issue for foreign licences) and Abs. 7 (regulation by ordinance) are out of scope.

## Tatbestand → elements

| Element | Statutory words (Abs. 3) | Manifest id |
|---|---|---|
| E1 | "Solange gegen den Inhaber der Fahrerlaubnis ein Strafverfahren anhängig ist" | `criminal_proceeding_pending` (trigger) |
| E2 | "in dem die Entziehung der Fahrerlaubnis nach § 69 des Strafgesetzbuchs in Betracht kommt" | `s69_withdrawal_in_consideration` |
| E3 | "Dies gilt nicht, wenn die Fahrerlaubnis von einer Dienststelle der Bundeswehr, der Bundespolizei oder der Polizei für Dienstfahrzeuge erteilt worden ist" (exception, entered negated in `holds`) | `service_licence_exception` |

The consequence in Satz 1 ("darf die Fahrerlaubnisbehörde den Sachverhalt ... nicht berücksichtigen") is not an element. `Holds` means that the Satz 1 prohibition applies to the facts at issue.

All three elements are BOOL. The slice states no number, so no integer element is used.

## Verdict rule

- **`Silent`:** E1 is false. No criminal proceeding is pending, so Abs. 3 is not engaged (trigger).
- **`Holds`:** E1 and E2 hold and E3 does not hold (`all: [E1, E2, not E3]`).
- **`Negated`:** E1 holds but E2 fails, or E3 holds (the exception applies).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness` (service-licence exception), `holds_witness`, all decided by kernel evaluation.
- `boundary_witness`: flipping E2 alone turns `Holds` into `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_proceeding` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/behoerde.json` (Fahrerlaubnisbehörde, withdrawal procedure) and `seats/inhaber.json` (holder of the licence) map the same three core fields. Each E3 question names all three alternatives of the statute: Bundeswehr, Bundespolizei and Polizei.

## Scope and limits

- Abs. 3 Satz 1 contains no time limit, so no period is modelled.
- The statute does not define when a proceeding is "anhängig". The seat questions use the ordinary meaning and do not decide it.
- Whether the Satz 1 prohibition extends to other facts or to other procedures is not part of this cluster.
- The consequence of an applicable prohibition on the withdrawal decision itself is not modelled.

## Contested doctrine (*Streitstand*)

No recognized split for Abs. 3 was checked in this cluster. `registers/forks.json` was not changed, because it is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
