# FamFG § 57 — Rechtsmittel

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 57, 186570, 187498, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>Entscheidungen in Verfahren der einstweiligen Anordnung in Familiensachen sind nicht anfechtbar. Dies gilt nicht in Verfahren nach § 151 Nummer 6 und 7 und auch nicht, wenn das Gericht des ersten Rechtszugs auf Grund mündlicher Erörterung <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">über die elterliche Sorge für ein Kind,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">über die Herausgabe des Kindes an den anderen Elternteil,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">über einen Antrag auf Verbleiben eines Kindes bei einer Pflege- oder Bezugsperson,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">über einen Antrag nach den §§ 1 und 2 des Gewaltschutzgesetzes oder</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">in einer Ehewohnungssache über einen Antrag auf Zuweisung der Wohnung</LA></DD></DL>entschieden hat.</P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 57 Abs. 1** (the slice is the single paragraph of § 57 with the non-appealability rule in sentence 1 and the exceptions in sentence 2). Only the rule of sentence 1 and its two exception clauses of sentence 2 are modelled. The slice carries no other subsection.

Out of scope: the content of § 151 Nummer 6 and 7, which appears only as a cross-reference and enters solely as the Boolean `verfahren_151_nr_6_7`. The five subject matters of the oral-discussion exception are not separate elements; they are carried by the single element `muendliche_erorterung_entscheidung`, which asks whether the decision was made on one of them.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `ea_family_decision` (trigger) | BOOL | `Entscheidungen in Verfahren der einstweiligen Anordnung in Familiensachen` | `eaFamilyDecision` |
| `verfahren_151_nr_6_7` | BOOL | `Dies gilt nicht in Verfahren nach § 151 Nummer 6 und 7` (exception 1) | `verfahren151Nr67` |
| `muendliche_erorterung_entscheidung` | BOOL | `auch nicht, wenn das Gericht des ersten Rechtszugs auf Grund mündlicher Erörterung … entschieden hat` with the subject matters Nummer 1 bis 5 (exception 2) | `muendlicheErorterungEntscheidung` |

No element is an integer: the slice states no period, amount or count. The consequence (`sind nicht anfechtbar`) is not an input element. `Holds` means that the consequence applies, that is, that the decision is not appealable under the rule of sentence 1 with neither exception present.

## Verdict rule

- **`Holds`:** `ea_family_decision` holds, `verfahren_151_nr_6_7` does not hold and `muendliche_erorterung_entscheidung` does not hold (`holds` = `all` of the trigger and `not` of both exceptions).
- **`Negated`:** the trigger holds but one of the two exceptions applies. Example: `factsMultiFail` with both exceptions present.
- **`Silent`:** the trigger fails. The decision is not made in an interim-order proceeding in family matters, so § 57 Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS57`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same decision with neither exception, `Holds`, versus the same decision with the oral-discussion exception present, `Negated`. Only `muendliche_erorterung_entscheidung` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and the absence of both exceptions.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/party_a.json` (Antragsteller) and `seats/party_b.json` (Antragsgegner). The seat question for `muendliche_erorterung_entscheidung` lists all five alternatives of sentence 2. `tests/mirror_cases.json` holds eight cases, one for each of the eight distinct input vectors: `Holds` (base vector), `Silent` (trigger flipped from the base vector, and the remaining vectors without the trigger), and `Negated` (each exception flipped alone from the base vector, and both exceptions together).

## Scope and limits

The verdict only states whether the conditions of § 57 Abs. 1 are met in the input facts. It does not model how the facts are established, the content of § 151, the reasons of a decision, or any procedural consequence of a decision that is or is not appealable.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
