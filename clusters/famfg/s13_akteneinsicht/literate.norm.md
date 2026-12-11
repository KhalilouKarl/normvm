# FamFG § 13 — Akteneinsicht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 13, 130626, 132114, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Die Beteiligten können die Gerichtsakten auf der Geschäftsstelle einsehen, soweit nicht schwerwiegende Interessen eines Beteiligten oder eines Dritten entgegenstehen.</P><P>(2) Personen, die an dem Verfahren nicht beteiligt sind, kann Einsicht nur gestattet werden, soweit sie ein berechtigtes Interesse glaubhaft machen und schutzwürdige Interessen eines Beteiligten oder eines Dritten nicht entgegenstehen. Die Einsicht ist zu versagen, wenn ein Fall des § 1758 des Bürgerlichen Gesetzbuchs vorliegt.</P><P>(3) Soweit Akteneinsicht gewährt wird, können die Berechtigten sich auf ihre Kosten durch die Geschäftsstelle Ausfertigungen, Auszüge und Abschriften erteilen lassen. Die Abschrift ist auf Verlangen zu beglaubigen.</P><P>(4) Einem Rechtsanwalt, einem Notar oder einer beteiligten Behörde kann das Gericht die Akten in die Amts- oder Geschäftsräume überlassen. Ein Recht auf Überlassung von Beweisstücken in die Amts- oder Geschäftsräume besteht nicht. Die Entscheidung nach Satz 1 ist nicht anfechtbar.</P><P>(5) Werden die Gerichtsakten elektronisch geführt, gilt § 299 Absatz 3 und 4 der Zivilprozessordnung entsprechend.</P><P>(6) Die Entwürfe zu Beschlüssen und Verfügungen, die zu ihrer Vorbereitung gelieferten Arbeiten sowie die Dokumente, die Abstimmungen betreffen, werden weder vorgelegt noch abschriftlich mitgeteilt.</P><P>(7) Über die Akteneinsicht entscheidet das Gericht, bei Kollegialgerichten der Vorsitzende.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 13 Abs. 2** (Einsicht durch Personen, die an dem Verfahren nicht beteiligt sind). Sentence 1 carries the conditions of the rule (`Personen, die an dem Verfahren nicht beteiligt sind, kann Einsicht nur gestattet werden, soweit sie ein berechtigtes Interesse glaubhaft machen und schutzwürdige Interessen eines Beteiligten oder eines Dritten nicht entgegenstehen.`). Sentence 2 (`Die Einsicht ist zu versagen, wenn ein Fall des § 1758 des Bürgerlichen Gesetzbuchs vorliegt.`) is modelled as one further Boolean condition. The content of § 1758 BGB is not part of the pinned slice and is not modelled.

Abs. 1 (inspection by parties, `soweit nicht schwerwiegende Interessen ... entgegenstehen`) is out of scope: it offers only two genuine conditions, so it does not meet the three-element minimum. Also out of scope: Abs. 3 (copies and certified copies), Abs. 4 (transfer of files to offices), Abs. 5 (electronic files), Abs. 6 (drafts and internal documents), Abs. 7 (competence to decide).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `non_party_requester` (trigger) | BOOL | `Personen, die an dem Verfahren nicht beteiligt sind` (Abs. 2 Satz 1) | `nonPartyRequester` |
| `legitimate_interest_credible` | BOOL | `ein berechtigtes Interesse glaubhaft machen` | `legitimateInterestCredible` |
| `protected_interests_opposed` | BOOL | `schutzwürdige Interessen eines Beteiligten oder eines Dritten nicht entgegenstehen` (used negated in `holds`) | `protectedInterestsOpposed` |
| `case_1758_bgb` | BOOL | `ein Fall des § 1758 des Bürgerlichen Gesetzbuchs vorliegt` (Abs. 2 Satz 2, used negated in `holds`) | `case1758Bgb` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`Einsicht ... gestattet` or `zu versagen`) is not an input element. `Holds` means that the conditions for permitting inspection under Abs. 2 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `legitimate_interest_credible` holds, `protected_interests_opposed` does not hold and `case_1758_bgb` does not hold.
- **`Negated`:** the trigger holds but the credible legitimate interest is absent, or protected interests oppose, or a § 1758 BGB case applies.
- **`Silent`:** the trigger fails. The requester is a party, so Abs. 2 is not engaged (Abs. 1 governs).

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS13`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same non-party requester with all conditions met, `Holds`, versus the same requester with a § 1758 BGB case present, `Negated`. Only `case_1758_bgb` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the legitimate interest, and the absence of both opposing factors.
- `silent_requires_non_party`: `Silent` is reached only when the requester is not a non-party.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/einsichtsbegehrender.json` (the person requesting inspection) and `seats/verfahrensbeteiligter.json` (a party to the proceedings opposing the inspection). The question for `protected_interests_opposed` covers both statutory alternatives (`eines Beteiligten oder eines Dritten`). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (all false), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the other three give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, how the credibility of the interest is assessed, the content of § 1758 BGB, or the decision on inspection under Abs. 7.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
