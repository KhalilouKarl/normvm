# ZPO § 269 — Klagerücknahme

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 269, 400312, 402564, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Die Klage kann ohne Einwilligung des Beklagten nur bis zum Beginn der mündlichen Verhandlung des Beklagten zur Hauptsache zurückgenommen werden.</P><P>(2) Die Zurücknahme der Klage und, soweit sie zur Wirksamkeit der Zurücknahme erforderlich ist, auch die Einwilligung des Beklagten sind dem Gericht gegenüber zu erklären. Die Zurücknahme der Klage erfolgt, wenn sie nicht bei der mündlichen Verhandlung erklärt wird, durch Einreichung eines Schriftsatzes. Der Schriftsatz ist dem Beklagten zuzustellen, wenn seine Einwilligung zur Wirksamkeit der Zurücknahme der Klage erforderlich ist. Widerspricht der Beklagte der Zurücknahme der Klage nicht innerhalb einer Notfrist von zwei Wochen seit der Zustellung des Schriftsatzes, so gilt seine Einwilligung als erteilt, wenn der Beklagte zuvor auf diese Folge hingewiesen worden ist.</P><P>(3) Wird die Klage zurückgenommen, so ist der Rechtsstreit als nicht anhängig geworden anzusehen; ein bereits ergangenes, noch nicht rechtskräftiges Urteil wird wirkungslos, ohne dass es seiner ausdrücklichen Aufhebung bedarf. Der Kläger ist verpflichtet, die Kosten des Rechtsstreits zu tragen, soweit nicht bereits rechtskräftig über sie erkannt ist oder sie dem Beklagten aus einem anderen Grund aufzuerlegen sind. Ist der Anlass zur Einreichung der Klage vor Rechtshängigkeit weggefallen und wird die Klage daraufhin zurückgenommen, so bestimmt sich die Kostentragungspflicht unter Berücksichtigung des bisherigen Sach- und Streitstandes nach billigem Ermessen; dies gilt auch, wenn die Klage nicht zugestellt wurde.</P><P>(4) Das Gericht entscheidet auf Antrag über die nach Absatz 3 eintretenden Wirkungen durch Beschluss. Ist einem Beklagten Prozesskostenhilfe bewilligt worden, hat das Gericht über die Kosten von Amts wegen zu entscheiden.</P><P>(5) Gegen den Beschluss findet die sofortige Beschwerde statt, wenn der Streitwert der Hauptsache den in § 511 genannten Betrag übersteigt. Die Beschwerde ist unzulässig, wenn gegen die Entscheidung über den Festsetzungsantrag (§ 104) ein Rechtsmittel nicht mehr zulässig ist.</P><P>(6) Wird die Klage von neuem angestellt, so kann der Beklagte die Einlassung verweigern, bis die Kosten erstattet sind.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 269 Abs. 3 Satz 2** (Kostentragungspflicht des Klägers nach Zurücknahme der Klage). The trigger `claim_withdrawn` is the condition `Wird die Klage zurückgenommen` stated in Abs. 3 Satz 1, which the Satz 2 cost rule presupposes; it is modelled as the trigger so that Satz 2 is engaged only when the action is withdrawn.

Out of scope: Abs. 1 and Abs. 2 (withdrawal without consent and its form), Abs. 3 Satz 1 (effect of withdrawal on the action and on the judgment), Abs. 3 Satz 3 (discretionary cost rule where the reason for filing ceased before Rechtshängigkeit), Abs. 4 (decision by order and Prozesskostenhilfe), Abs. 5 (sofortige Beschwerde) and Abs. 6 (refusal of defence on renewed filing). The Satz 3 cost rule is a different condition set and is not merged into this cluster.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `claim_withdrawn` (trigger) | BOOL | `Wird die Klage zurückgenommen` (Abs. 3 Satz 1, presupposed by Satz 2) | `claimWithdrawn` |
| `costs_already_final` | BOOL | `soweit nicht bereits rechtskräftig über sie erkannt ist` | `costsAlreadyFinal` |
| `costs_imposed_on_defendant_other_ground` | BOOL | `oder sie dem Beklagten aus einem anderen Grund aufzuerlegen sind` | `costsImposedOnDefendantOtherGround` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`Der Kläger ist verpflichtet, die Kosten des Rechtsstreits zu tragen`) is not an input element. `Holds` means that the cost obligation of Satz 2 applies.

## Verdict rule

- **`Holds`:** `claim_withdrawn` holds, and neither `costs_already_final` nor `costs_imposed_on_defendant_other_ground` holds (`holds` = `all` of the trigger and two `not` terms).
- **`Negated`:** the action is withdrawn but one of the two exceptions applies.
- **`Silent`:** the action is not withdrawn. Abs. 3 Satz 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS269`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the withdrawn action with no exception, `Holds`, versus the same action with the rechtskräftige Kostenentscheidung present, `Negated`. Only `costs_already_final` differs.
- `holds_requires_all_elements`: `Holds` forces the withdrawal and the absence of both exceptions.
- `silent_requires_no_withdrawal`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds six cases with distinct input vectors: `Holds` (C1), `Negated` with both exceptions (C2), `Silent` from the isolated trigger flip of the `Holds` vector (C3), `Silent` with both exceptions present but no withdrawal (C4), and `Negated` from the isolated flip of each exception from the `Holds` vector (C5, C6).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 Satz 2 are met in the input facts. It does not model how the amount of costs is fixed, the reasons for a discretionary allocation, the procedural form of the withdrawal, or the decision under Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
