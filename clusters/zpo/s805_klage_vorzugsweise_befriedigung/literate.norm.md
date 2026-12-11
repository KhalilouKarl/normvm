# ZPO § 805 — Klage auf vorzugsweise Befriedigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 805, 906986, 907872, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Der Pfändung einer Sache kann ein Dritter, der sich nicht im Besitz der Sache befindet, auf Grund eines Pfand- oder Vorzugsrechts nicht widersprechen; er kann jedoch seinen Anspruch auf vorzugsweise Befriedigung aus dem Erlös im Wege der Klage geltend machen, ohne Rücksicht darauf, ob seine Forderung fällig ist oder nicht.</P><P>(2) Die Klage ist bei dem Vollstreckungsgericht und, wenn der Streitgegenstand zur Zuständigkeit der Amtsgerichte nicht gehört, bei dem Landgericht zu erheben, in dessen Bezirk das Vollstreckungsgericht seinen Sitz hat.</P><P>(3) Wird die Klage gegen den Gläubiger und den Schuldner gerichtet, so sind diese als Streitgenossen anzusehen.</P><P>(4) Wird der Anspruch glaubhaft gemacht, so hat das Gericht die Hinterlegung des Erlöses anzuordnen. Die Vorschriften der §§ 769, 770 sind hierbei entsprechend anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 805 Abs. 1 Satz 1** (Widerspruch des Dritten gegen die Pfändung einer Sache). The first sentence of Abs. 1 carries the conditions of the rule: `Der Pfändung einer Sache kann ein Dritter, der sich nicht im Besitz der Sache befindet, auf Grund eines Pfand- oder Vorzugsrechts nicht widersprechen`. The second half of Abs. 1 (`er kann jedoch seinen Anspruch auf vorzugsweise Befriedigung aus dem Erlös im Wege der Klage geltend machen, ohne Rücksicht darauf, ob seine Forderung fällig ist oder nicht`) is the legal consequence and is not an input element.

Out of scope: Abs. 1 Satz 2 (the claim to preferential satisfaction and the phrase `ohne Rücksicht darauf, ob seine Forderung fällig ist oder nicht`, which is a consequence and not a condition), Abs. 2 (venue of the Klage), Abs. 3 (joinder of creditor and debtor as Streitgenossen), and Abs. 4 (deposit of the proceeds). The cross-references to §§ 769, 770 in Abs. 4 are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `seizure_of_chattel` (trigger) | BOOL | `Der Pfändung einer Sache` | `seizureOfChattel` |
| `third_party_not_possessor` | BOOL | `ein Dritter, der sich nicht im Besitz der Sache befindet` | `thirdPartyNotPossessor` |
| `pfand_or_vorzugsrecht` | BOOL | `auf Grund eines Pfand- oder Vorzugsrechts` | `pfandOrVorzugsrecht` |

No element is an integer: the slice states no amount, period or count for this sentence. The seizure is the trigger because the rule addresses only the Pfändung einer Sache. `Holds` means that the third party's objection is excluded (the consequence `nicht widersprechen` applies).

## Verdict rule

- **`Holds`:** the trigger holds, `third_party_not_possessor` holds and `pfand_or_vorzugsrecht` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the third party is in possession of the chattel, or the third party's right does not rest on a Pfand- or Vorzugsrecht.
- **`Silent`:** the trigger fails. No chattel is seized, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS805`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same seizure with a third party not in possession and a Pfand- or Vorzugsrecht, `Holds`, versus the same seizure without the Pfand- or Vorzugsrecht, `Negated`. Only `pfand_or_vorzugsrecht` differs.
- `holds_requires_all_elements`: `Holds` forces every condition of Abs. 1 Satz 1.
- `silent_requires_no_seizure`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger_dritter.json` (Kläger, the third party) and `seats/beklagter_glaeubiger.json` (Beklagter, the creditor). The Pfand- or Vorzugsrecht alternative is covered by a single seat question naming both alternatives (`Pfandrecht` and `Vorzugsrecht`). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no seizure, all false), `Silent` (no seizure, other elements true), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model the Erlös, the amount or due date of the third party's claim, the Vollstreckungsgericht's venue, the joinder under Abs. 3, the deposit under Abs. 4, or the content of the Pfand- or Vorzugsrecht itself.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
