# ZPO § 850h — Verschleiertes Arbeitseinkommen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 850h, 986470, 987862, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Hat sich der Empfänger der vom Schuldner geleisteten Arbeiten oder Dienste verpflichtet, Leistungen an einen Dritten zu bewirken, die nach Lage der Verhältnisse ganz oder teilweise eine Vergütung für die Leistung des Schuldners darstellen, so kann der Anspruch des Drittberechtigten insoweit auf Grund des Schuldtitels gegen den Schuldner gepfändet werden, wie wenn der Anspruch dem Schuldner zustände. Die Pfändung des Vergütungsanspruchs des Schuldners umfasst ohne weiteres den Anspruch des Drittberechtigten. Der Pfändungsbeschluss ist dem Drittberechtigten ebenso wie dem Schuldner zuzustellen.</P><P>(2) Leistet der Schuldner einem Dritten in einem ständigen Verhältnis Arbeiten oder Dienste, die nach Art und Umfang üblicherweise vergütet werden, unentgeltlich oder gegen eine unverhältnismäßig geringe Vergütung, so gilt im Verhältnis des Gläubigers zu dem Empfänger der Arbeits- und Dienstleistungen eine angemessene Vergütung als geschuldet. Bei der Prüfung, ob diese Voraussetzungen vorliegen, sowie bei der Bemessung der Vergütung ist auf alle Umstände des Einzelfalles, insbesondere die Art der Arbeits- und Dienstleistung, die verwandtschaftlichen oder sonstigen Beziehungen zwischen dem Dienstberechtigten und dem Dienstverpflichteten und die wirtschaftliche Leistungsfähigkeit des Dienstberechtigten Rücksicht zu nehmen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 850h Abs. 2 Satz 1** (Vergütung für Arbeiten oder Dienste, die in einem ständigen Verhältnis unentgeltlich oder gegen eine unverhältnismäßig geringe Vergütung geleistet werden). The rule's subject is the debtor's performance of work or services for a third party (`Leistet der Schuldner einem Dritten … Arbeiten oder Dienste`); that is the subject of the norm and is not an input element. The legal consequence (`so gilt … eine angemessene Vergütung als geschuldet`) is not an input element either; `Holds` means that the consequence applies.

Out of scope: Abs. 1 (Pfändung of the claim of the third-party beneficiary), Abs. 2 Satz 2 (the rules on weighing all circumstances of the individual case, including the kind of service, the family or other relationships and the economic capacity of the recipient), and the rules on the amount of the deemed remuneration (`Bemessung der Vergütung`). No element is an integer: the slice states no amount, period or count for this subsection.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `standing_relationship` (trigger) | BOOL | `in einem ständigen Verhältnis` | `standingRelationship` |
| `usually_remunerated_work` | BOOL | `Arbeiten oder Dienste, die nach Art und Umfang üblicherweise vergütet werden` | `usuallyRemuneratedWork` |
| `no_or_disproportionately_low_pay` | BOOL | `unentgeltlich oder gegen eine unverhältnismäßig geringe Vergütung` | `noOrDisproportionatelyLowPay` |

The alternatives `unentgeltlich` and `gegen eine unverhältnismäßig geringe Vergütung` are carried by one Boolean element, because the statute joins them as alternatives of the same condition. Both seats ask about both alternatives.

## Verdict rule

- **`Holds`:** the trigger holds, the work is usually remunerated and the work is gratuitous or for a disproportionately low remuneration (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two further conditions fails.
- **`Silent`:** the trigger fails. Without a standing relationship, Abs. 2 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS850h`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same service relationship with usually remunerated work and gratuitous or low-pay performance, `Holds`, versus the same facts where the remuneration is neither gratuitous nor disproportionately low, `Negated`. Only `no_or_disproportionately_low_pay` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_no_standing_relationship`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger.json` (Gläubiger) and `seats/empfaenger_der_leistung.json` (Empfänger der Arbeits- und Dienstleistungen). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (several failures), `Silent` (no standing relationship), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the two other flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts. It does not model how the facts are established, the weighing of circumstances under Abs. 2 Satz 2, the amount of the deemed remuneration, or the enforcement consequences under Abs. 1.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
