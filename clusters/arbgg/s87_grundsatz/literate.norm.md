# ArbGG § 87 — Grundsatz

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(arbgg, § 87, 160935, 162643, 50e6cb2e74891b81469a2c2cb370d1ac5eda662313436f10939fba74425c21a8) -->
```xml-slice
<Content><P>(1) Gegen die das Verfahren beendenden Beschlüsse der Arbeitsgerichte findet die Beschwerde an das Landesarbeitsgericht statt.</P><P>(2) Für das Beschwerdeverfahren gelten die für das Berufungsverfahren maßgebenden Vorschriften sowie die Vorschrift des § 85 über die Zwangsvollstreckung entsprechend, soweit sich aus den §§ 88 bis 91 nichts anderes ergibt. Für die Vertretung der Beteiligten gilt § 11 Abs. 1 bis 3 und 5 entsprechend. Der Antrag kann jederzeit mit Zustimmung der anderen Beteiligten zurückgenommen werden; § 81 Abs. 2 Satz 2 und 3 und Absatz 3 ist entsprechend anzuwenden.</P><P>(3) In erster Instanz zu Recht zurückgewiesenes Vorbringen bleibt ausgeschlossen. Neues Vorbringen, das im ersten Rechtszug entgegen einer hierfür nach § 83 Abs. 1a gesetzten Frist nicht vorgebracht wurde, kann zurückgewiesen werden, wenn seine Zulassung nach der freien Überzeugung des Landesarbeitsgerichts die Erledigung des Beschlussverfahrens verzögern würde und der Beteiligte die Verzögerung nicht genügend entschuldigt. Soweit neues Vorbringen nach Satz 2 zulässig ist, muss es der Beschwerdeführer in der Beschwerdebegründung, der Beschwerdegegner in der Beschwerdebeantwortung vortragen. Wird es später vorgebracht, kann es zurückgewiesen werden, wenn die Möglichkeit es vorzutragen vor der Beschwerdebegründung oder der Beschwerdebeantwortung entstanden ist und das verspätete Vorbringen nach der freien Überzeugung des Landesarbeitsgerichts die Erledigung des Rechtsstreits verzögern würde und auf dem Verschulden des Beteiligten beruht.</P><P>(4) Die Einlegung der Beschwerde hat aufschiebende Wirkung; § 85 Abs. 1 Satz 2 bleibt unberührt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 87 Abs. 3 Satz 2** (Zurückweisung neuen Vorbringens, das im ersten Rechtszug entgegen einer Frist nach § 83 Abs. 1a nicht vorgebracht wurde). Out of scope: § 87 Abs. 1 (Beschwerde gegen Beschlüsse), Abs. 2 (entsprechende Anwendung des Berufungsrechts), Abs. 3 Satz 1, Satz 3 und Satz 4 (spätes Vorbringen), and Abs. 4 (aufschiebende Wirkung).

| Element id | Kind | Words of the slice | Statutory role |
|---|---|---|---|
| `new_submission_missed_deadline` | BOOL | "Neues Vorbringen, das im ersten Rechtszug entgegen einer hierfür nach § 83 Abs. 1a gesetzten Frist nicht vorgebracht wurde" | trigger (E1) |
| `delays_proceedings` | BOOL | "wenn seine Zulassung nach der freien Überzeugung des Landesarbeitsgerichts die Erledigung des Beschlussverfahrens verzögern würde" | condition (E2) |
| `not_excused` | BOOL | "und der Beteiligte die Verzögerung nicht genügend entschuldigt" | condition (E3) |

The consequence "kann zurückgewiesen werden" is not an element. `Holds` means that the rejection under Satz 2 is permitted.

## Verdict rule

- **Silent:** `new_submission_missed_deadline` is false. § 87 Abs. 3 Satz 2 is not engaged.
- **Holds:** `new_submission_missed_deadline`, `delays_proceedings` and `not_excused` are all true.
- **Negated:** `new_submission_missed_deadline` is true and at least one of `delays_proceedings` and `not_excused` is false.

Manifest encoding: `trigger` = `new_submission_missed_deadline`; `holds` = `all` of the three elements.

## Witnesses (core.lean)

- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: 2 of 3 elements (delay not established, `Negated`) versus 3 of 3 elements (`Holds`), with the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_late_submission` as general lemmas.

`export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/beschwerdefuehrer.json` (appellant) and `seats/beschwerdegegner.json` (respondent to the appeal). `tests/mirror_cases.json` holds six cases. C1 is the Holds vector. C2, C3 and C4 each flip exactly one element from it. C5 and C6 are further distinct vectors.

## Scope limits

No integer element is modelled: the slice states no number of days, months or amounts. The evaluative terms "freie Überzeugung des Landesarbeitsgerichts" and "nicht genügend entschuldigt" are Boolean inputs. The cluster does not decide them.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
