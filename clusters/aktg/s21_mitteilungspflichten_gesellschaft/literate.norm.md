# AktG § 21 — Mitteilungspflichten der Gesellschaft

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 21, 49728, 50892, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Sobald der Gesellschaft mehr als der vierte Teil der Anteile einer anderen Kapitalgesellschaft mit Sitz im Inland gehört, hat sie dies dem Unternehmen, an dem die Beteiligung besteht, unverzüglich in Textform mitzuteilen. Für die Feststellung, ob der Gesellschaft mehr als der vierte Teil der Anteile gehört, gilt § 16 Abs. 2 Satz 1, Abs. 4 sinngemäß.</P><P>(2) Sobald der Gesellschaft eine Mehrheitsbeteiligung (§ 16 Abs. 1) an einem anderen Unternehmen gehört, hat sie dies dem Unternehmen, an dem die Mehrheitsbeteiligung besteht, unverzüglich in Textform mitzuteilen.</P><P>(3) Besteht die Beteiligung in der nach Absatz 1 oder 2 mitteilungspflichtigen Höhe nicht mehr, hat die Gesellschaft dies dem anderen Unternehmen unverzüglich in Textform mitzuteilen.</P><P>(4) Rechte aus Anteilen, die einer nach Absatz 1 oder 2 mitteilungspflichtigen Gesellschaft gehören, bestehen nicht für die Zeit, für die sie die Mitteilungspflicht nicht erfüllt. § 20 Abs. 7 Satz 2 gilt entsprechend.</P><P>(5) Die Absätze 1 bis 4 gelten nicht für Aktien eines Emittenten im Sinne des § 33 Absatz 4 des Wertpapierhandelsgesetzes.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 21 Abs. 1** (Mitteilung an das Unternehmen, an dem eine Beteiligung von mehr als dem vierten Teil der Anteile an einer inländischen Kapitalgesellschaft besteht), together with the exception in **Abs. 5** (`Die Absätze 1 bis 4 gelten nicht für Aktien eines Emittenten im Sinne des § 33 Absatz 4 des Wertpapierhandelsgesetzes.`), which is modelled as a Boolean exception of the same rule. Out of scope: Abs. 2 (Mehrheitsbeteiligung), Abs. 3 (Wegfall der Beteiligung in der mitteilungspflichtigen Höhe) and Abs. 4 (Ruhen der Rechte). The cross-references to § 16 Abs. 2 Satz 1 and Abs. 4 (Feststellung der Beteiligung) and to § 20 Abs. 7 Satz 2 are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `share_over_quarter` (trigger) | BOOL | `mehr als der vierte Teil der Anteile` (Abs. 1 Satz 1) | `shareOverQuarter` |
| `target_domestic_kapitalgesellschaft` | BOOL | `einer anderen Kapitalgesellschaft mit Sitz im Inland` (Abs. 1 Satz 1) | `targetDomesticKapitalgesellschaft` |
| `excluded_wphg_33_4_issuer` | BOOL | `Die Absätze 1 bis 4 gelten nicht für Aktien eines Emittenten im Sinne des § 33 Absatz 4 des Wertpapierhandelsgesetzes.` (Abs. 5) | `excludedWphg334Issuer` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`hat sie dies dem Unternehmen ... mitzuteilen`) is not an input element. `Holds` means that the conditions of Abs. 1 are met and the Abs. 5 exception does not apply.

## Verdict rule

- **`Holds`:** the trigger holds, the other company is a domestic Kapitalgesellschaft, and the Abs. 5 exception does not apply (`holds` = `all` of the trigger and the domestic condition, and `not` of the exception).
- **`Negated`:** the trigger holds but the other company is not a domestic Kapitalgesellschaft, or the Abs. 5 exception applies.
- **`Silent`:** the trigger fails. The shareholding does not exceed the quarter, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS21`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same holding in a domestic Kapitalgesellschaft, `Holds`, versus the same holding with the Abs. 5 exception present, `Negated`. Only `excluded_wphg_33_4_issuer` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the domestic condition and the absence of the exception.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/mitteilungspflichtige_gesellschaft.json` (the notifying company) and `seats/beteiligungsunternehmen.json` (the company in which the stake is held). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (single and multiple failures), and `Silent` (trigger absent). The isolated flips from the `Holds` vector are: trigger flipped gives `Silent` (C5), domestic condition flipped gives `Negated` (C3), exception flipped gives `Negated` (C2).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts, including the Abs. 5 exception. It does not model how the shareholding is calculated, the time at which the notification is due, the form of the notification beyond the words `in Textform`, or the rights that Abs. 4 suspends.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
