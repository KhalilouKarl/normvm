# RVG § 14 — Rahmengebühren

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(rvg, § 14, 37771, 38903, be5571d1735031133f154071b08a77ccdb89f3e047330ed057a494dfd128f5d1) -->
```xml-slice
<Content><P>(1) Bei Rahmengebühren bestimmt der Rechtsanwalt die Gebühr im Einzelfall unter Berücksichtigung aller Umstände, vor allem des Umfangs und der Schwierigkeit der anwaltlichen Tätigkeit, der Bedeutung der Angelegenheit sowie der Einkommens- und Vermögensverhältnisse des Auftraggebers, nach billigem Ermessen. Ein besonderes Haftungsrisiko des Rechtsanwalts kann bei der Bemessung herangezogen werden. Bei Rahmengebühren, die sich nicht nach dem Gegenstandswert richten, ist das Haftungsrisiko zu berücksichtigen. Ist die Gebühr von einem Dritten zu ersetzen, ist die von dem Rechtsanwalt getroffene Bestimmung nicht verbindlich, wenn sie unbillig ist.</P><P>(2) Ist eine Rahmengebühr auf eine andere Rahmengebühr anzurechnen, ist die Gebühr, auf die angerechnet wird, so zu bestimmen, als sei der Rechtsanwalt zuvor nicht tätig gewesen.</P><P>(3) Im Rechtsstreit hat das Gericht ein Gutachten des Vorstands der Rechtsanwaltskammer einzuholen, soweit die Höhe der Gebühr streitig ist; dies gilt auch im Verfahren nach § 495a der Zivilprozessordnung. Das Gutachten ist kostenlos zu erstatten.</P></Content>
```

## Modelled subsection

Modelled: **§ 14 Abs. 1 Satz 4 und 5** (Ist die Gebühr von einem Dritten zu ersetzen, ist die vom Rechtsanwalt getroffene Bestimmung nicht verbindlich, wenn sie unbillig ist). Out of scope: § 14 Abs. 1 Satz 1-3 (Bestimmung im Einzelfall nach billigem Ermessen, Haftungsrisiko), § 14 Abs. 2 (Anrechnung) and § 14 Abs. 3 (Gutachten der Rechtsanwaltskammer). These are not modelled in this cluster.

## Tatbestand → elements

| Element id | Statutory words (verbatim slice) | Kind |
|---|---|---|
| `third_party_reimbursable` | „Ist die Gebühr von einem Dritten zu ersetzen" (Satz 4) | BOOL (trigger) |
| `framework_fee` | „Bei Rahmengebühren" (Satz 1, opening clause that frames Abs. 1) | BOOL |
| `determination_unreasonable` | „wenn sie unbillig ist" (Satz 5) | BOOL |

All three elements are conditions. The legal consequence (the determination is not binding) is not an element; it is the meaning of `Holds`.

## Verdict rule

- **`Silent`:** `third_party_reimbursable` is false. The fee is not reimbursed by a third party, so the rule is not engaged (trigger).
- **`Holds`:** `third_party_reimbursable`, `framework_fee` and `determination_unreasonable` are all true. The determination is not binding.
- **`Negated`:** the trigger is true, but at least one of `framework_fee` or `determination_unreasonable` is false.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: 2 of 3 elements (reasonable determination, `Negated`) versus 3 of 3 elements (unreasonable determination, `Holds`), with the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_reimbursement` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and mirror cases

Two seats: `seats/rechtsanwalt.json` (party determining the fee) and `seats/erstattungspflichtiger_dritter.json` (third party obliged to reimburse). Both map exactly the three core fields. `tests/mirror_cases.json` holds six fixtures: the Holds base vector, one isolated flip per element (trigger flip gives Silent, the other two give Negated), one all-absent Silent vector and one Negated vector with both conditions false.

## Scope and limits

No numeric thresholds appear in the modelled sentences, so no integer elements are used. The concept „unbillig" (Satz 5) is a qualitative BOOL input; this cluster does not decide when a determination is unreasonable.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
