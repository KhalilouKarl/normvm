# AktG § 20 — Mitteilungspflichten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 20, 46821, 49462, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Sobald einem Unternehmen mehr als der vierte Teil der Aktien einer Aktiengesellschaft mit Sitz im Inland gehört, hat es dies der Gesellschaft unverzüglich in Textform mitzuteilen. Für die Feststellung, ob dem Unternehmen mehr als der vierte Teil der Aktien gehört, gilt § 16 Abs. 2 Satz 1, Abs. 4.</P><P>(2) Für die Mitteilungspflicht nach Absatz 1 rechnen zu den Aktien, die dem Unternehmen gehören, auch Aktien, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">deren Übereignung das Unternehmen, ein von ihm abhängiges Unternehmen oder ein anderer für Rechnung des Unternehmens oder eines von diesem abhängigen Unternehmens verlangen kann;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">zu deren Abnahme das Unternehmen, ein von ihm abhängiges Unternehmen oder ein anderer für Rechnung des Unternehmens oder eines von diesem abhängigen Unternehmens verpflichtet ist.</LA></DD></DL></P><P>(3) Ist das Unternehmen eine Kapitalgesellschaft, so hat es, sobald ihm ohne Hinzurechnung der Aktien nach Absatz 2 mehr als der vierte Teil der Aktien gehört, auch dies der Gesellschaft unverzüglich in Textform mitzuteilen.</P><P>(4) Sobald dem Unternehmen eine Mehrheitsbeteiligung (§ 16 Abs. 1) gehört, hat es auch dies der Gesellschaft unverzüglich in Textform mitzuteilen.</P><P>(5) Besteht die Beteiligung in der nach Absatz 1, 3 oder 4 mitteilungspflichtigen Höhe nicht mehr, so ist dies der Gesellschaft unverzüglich in Textform mitzuteilen.</P><P>(6) Die Gesellschaft hat das Bestehen einer Beteiligung, die ihr nach Absatz 1 oder 4 mitgeteilt worden ist, unverzüglich in den Gesellschaftsblättern bekanntzumachen; dabei ist das Unternehmen anzugeben, dem die Beteiligung gehört. Wird der Gesellschaft mitgeteilt, daß die Beteiligung in der nach Absatz 1 oder 4 mitteilungspflichtigen Höhe nicht mehr besteht, so ist auch dies unverzüglich in den Gesellschaftsblättern bekanntzumachen.</P><P>(7) Rechte aus Aktien, die einem nach Absatz 1 oder 4 mitteilungspflichtigen Unternehmen gehören, bestehen für die Zeit, für die das Unternehmen die Mitteilungspflicht nicht erfüllt, weder für das Unternehmen noch für ein von ihm abhängiges Unternehmen oder für einen anderen, der für Rechnung des Unternehmens oder eines von diesem abhängigen Unternehmens handelt. Dies gilt nicht für Ansprüche nach § 58 Abs. 4 und § 271, wenn die Mitteilung nicht vorsätzlich unterlassen wurde und nachgeholt worden ist.</P><P>(8) Die Absätze 1 bis 7 gelten nicht für Aktien eines Emittenten im Sinne des § 33 Absatz 4 des Wertpapierhandelsgesetzes.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 20 Abs. 7** (Ruhen der Rechte aus Aktien, die einem mitteilungspflichtigen Unternehmen gehören). Sentence 1 carries the conditions of the rule (`für die Zeit, für die das Unternehmen die Mitteilungspflicht nicht erfüllt`, with the holding by a company subject to a disclosure duty under Abs. 1 or 4). Sentence 2 carries the exception (`wenn die Mitteilung nicht vorsätzlich unterlassen wurde und nachgeholt worden ist`).

Out of scope: Abs. 1 (the one-quarter disclosure duty, which is used only as the trigger's reference and is not modelled as a count), Abs. 2 and 3 (counting of shares), Abs. 4 (majority holding, referenced only inside the trigger), Abs. 5 and 6 (disclosure of ceasing holdings and publication in the Gesellschaftsblätter), and Abs. 8 (exemption for issuers under § 33 Abs. 4 WpHG). The cross-reference `§ 16 Abs. 2 Satz 1, Abs. 4` in Abs. 1 is not modelled. The claims named in Satz 2 (`§ 58 Abs. 4` and `§ 271`) are not modelled either; the verdict does not identify which rights are affected.

Abs. 1 was not chosen because its only conditions are the seat of the company and the share threshold, which give too few distinct test vectors for the protocol.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `held_by_disclosure_subject` (trigger) | BOOL | `Rechte aus Aktien, die einem nach Absatz 1 oder 4 mitteilungspflichtigen Unternehmen gehören` | `heldByDisclosureSubject` |
| `disclosure_duty_unfulfilled` | BOOL | `für die Zeit, für die das Unternehmen die Mitteilungspflicht nicht erfüllt` | `disclosureDutyUnfulfilled` |
| `exception_late_disclosure` | BOOL | `Dies gilt nicht ... wenn die Mitteilung nicht vorsätzlich unterlassen wurde und nachgeholt worden ist` (Satz 2) | `exceptionLateDisclosure` |

No element is an integer: the slice states no amount, count, day or threshold in this subsection. The legal consequence (`bestehen ... weder für das Unternehmen noch ...`, the suspension of rights) is not an input element. `Holds` means that the suspension of Satz 1 applies.

## Verdict rule

- **`Holds`:** the trigger holds, the disclosure duty is unfulfilled, and the Satz 2 exception does not hold (`holds` = `all` of the two positive elements and `not` of the exception).
- **`Negated`:** the trigger holds but the duty is fulfilled, or the Satz 2 exception holds.
- **`Silent`:** the trigger fails. The shares do not belong to a company subject to a disclosure duty under Abs. 1 or 4, so Abs. 7 is not engaged.

Reading note: the Satz 2 exception is applied as removing the Satz 1 suspension as a whole. The statute limits it to claims under § 58 Abs. 4 and § 271. This is a simplification that the model does not resolve; the verdict `Negated` with the exception present means only that the general Satz 1 condition set is not met.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS20`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same holding with the duty unfulfilled and no exception, `Holds`, versus the same holding with the Satz 2 exception present, `Negated`. Only `exception_late_disclosure` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the unfulfilled duty and the absence of the exception.
- `silent_requires_no_subject`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/aktiengesellschaft.json` (the company whose shares are held) and `seats/meldepflichtiges_unternehmen.json` (the disclosing company). The trigger's seat questions name both statutory alternatives (Abs. 1 and Abs. 4). `tests/mirror_cases.json` holds seven cases with distinct input vectors: `Holds`, two `Negated` base cases, two `Silent` base cases, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; duty flip and exception flip give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 7 Satz 1 are met in the input facts, and whether the Satz 2 exception is absent. It does not model how the facts are established, the calculation of share holdings under § 16 or Abs. 2, or the procedural effect of the disclosure.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
