# ZPO § 811a — Austauschpfändung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 811a, 918462, 920043, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Die Pfändung einer nach § 811 Absatz 1 Nummer 1 Buchstabe a und b und Nummer 2 unpfändbaren Sache kann zugelassen werden, wenn der Gläubiger dem Schuldner vor der Wegnahme der Sache ein Ersatzstück, das dem geschützten Verwendungszweck genügt, oder den zur Beschaffung eines solchen Ersatzstückes erforderlichen Geldbetrag überlässt; ist dem Gläubiger die rechtzeitige Ersatzbeschaffung nicht möglich oder nicht zuzumuten, so kann die Pfändung mit der Maßgabe zugelassen werden, dass dem Schuldner der zur Ersatzbeschaffung erforderliche Geldbetrag aus dem Vollstreckungserlös überlassen wird (Austauschpfändung).</P><P>(2) Über die Zulässigkeit der Austauschpfändung entscheidet das Vollstreckungsgericht auf Antrag des Gläubigers durch Beschluss. Das Gericht soll die Austauschpfändung nur zulassen, wenn sie nach Lage der Verhältnisse angemessen ist, insbesondere wenn zu erwarten ist, dass der Vollstreckungserlös den Wert des Ersatzstückes erheblich übersteigen werde. Das Gericht setzt den Wert eines vom Gläubiger angebotenen Ersatzstückes oder den zur Ersatzbeschaffung erforderlichen Betrag fest. Bei der Austauschpfändung nach Absatz 1 Halbsatz 1 ist der festgesetzte Betrag dem Gläubiger aus dem Vollstreckungserlös zu erstatten; er gehört zu den Kosten der Zwangsvollstreckung.</P><P>(3) Der dem Schuldner überlassene Geldbetrag ist unpfändbar.</P><P>(4) Bei der Austauschpfändung nach Absatz 1 Halbsatz 2 ist die Wegnahme der gepfändeten Sache erst nach Rechtskraft des Zulassungsbeschlusses zulässig.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 811a Abs. 1** (Zulassung der Pfändung einer unpfändbaren Sache gegen Austausch). Sentence 1 carries the conditions (`Die Pfändung einer nach § 811 Absatz 1 Nummer 1 Buchstabe a und b und Nummer 2 unpfändbaren Sache kann zugelassen werden, wenn der Gläubiger dem Schuldner vor der Wegnahme der Sache ein Ersatzstück … überlässt`) and the second half of the sentence (`ist dem Gläubiger die rechtzeitige Ersatzbeschaffung nicht möglich oder nicht zuzumuten`) as the alternative condition. Halbsatz 1 and Halbsatz 2 are the two alternatives of the same rule.

Out of scope: Abs. 2 (competence of the Vollstreckungsgericht, the Angemessenheit review and the valuation of the replacement item), Abs. 3 (Unpfändbarkeit of the money handed to the debtor) and Abs. 4 (timing of the seizure after the Zulassungsbeschluss). The Halbsatz 2 consequence (`mit der Maßgabe zugelassen … aus dem Vollstreckungserlös überlassen`) is not an input element.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `seized_item_811_protected` | BOOL | `einer nach § 811 Absatz 1 Nummer 1 Buchstabe a und b und Nummer 2 unpfändbaren Sache` | trigger |
| `creditor_replacement_before_seizure` | BOOL | `dem Schuldner vor der Wegnahme der Sache ein Ersatzstück, das dem geschützten Verwendungszweck genügt, oder den zur Beschaffung eines solchen Ersatzstückes erforderlichen Geldbetrag überlässt` | alternative 1 (Halbsatz 1) |
| `replacement_not_timely_or_unzumutbar` | BOOL | `ist dem Gläubiger die rechtzeitige Ersatzbeschaffung nicht möglich oder nicht zuzumuten` | alternative 2 (Halbsatz 2) |

No element is an integer: the slice states no amount, period or count that is used as a threshold in Abs. 1. The Wert-Verhältnis (`den Wert des Ersatzstückes erheblich übersteigen`) belongs to Abs. 2 and is out of scope.

## Verdict rule

- **`Holds`:** the trigger holds and at least one alternative holds: `creditor_replacement_before_seizure` or `replacement_not_timely_or_unzumutbar` (`holds` = `all` of the trigger and `any` of the two alternatives).
- **`Negated`:** the trigger holds but neither alternative holds.
- **`Silent`:** the trigger fails. The seized item is not one of the items named in § 811 Abs. 1 Nr. 1 Buchst. a und b and Nr. 2, so § 811a Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS811a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same protected item with the creditor's replacement handed over (`Holds`) versus without it (`Negated`), with the timely-procurement condition absent in both. Only `creditor_replacement_before_seizure` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one of the two alternatives.
- `silent_requires_no_protected_item`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger.json` (Gläubiger) and `seats/schuldner.json` (Schuldner). Each alternative of the Halbsatz 1 element (Ersatzstück and Geldbetrag) and of the Halbsatz 2 element (`nicht möglich` and `nicht zuzumuten`) is named in the seat question.

`tests/mirror_cases.json` holds eight cases, one for each of the eight distinct input vectors: three `Holds` vectors, one `Negated` vector, and four `Silent` vectors. The `Negated` vector (trigger true, both alternatives false) is also the isolated flip of `creditor_replacement_before_seizure` from the Holds vector with the replacement, and the isolated flip of `replacement_not_timely_or_unzumutbar` from the Holds vector with the timely-procurement condition: both flips yield the same input vector, so one case covers both. The trigger flip gives `Silent` (cases C6 and C7).

## Scope and limits

The verdict only states whether the conditions of § 811a Abs. 1 are met in the input facts. It does not model the court decision under Abs. 2 (Zulassung by Beschluss, Angemessenheit, valuation), the amount of the replacement, the protected purpose of the item in detail, or the enforcement steps after a Zulassung.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
