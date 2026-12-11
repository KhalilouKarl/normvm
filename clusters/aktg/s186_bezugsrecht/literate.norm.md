# AktG § 186 — Bezugsrecht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 186, 411898, 414495, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Jedem Aktionär muß auf sein Verlangen ein seinem Anteil an dem bisherigen Grundkapital entsprechender Teil der neuen Aktien zugeteilt werden. Für die Ausübung des Bezugsrechts ist eine Frist von mindestens zwei Wochen zu bestimmen.</P><P>(2) Der Vorstand hat den Ausgabebetrag oder die Grundlagen für seine Festlegung und zugleich eine Bezugsfrist gemäß Absatz 1 in den Gesellschaftsblättern bekannt zu machen und gemäß § 67a zu übermitteln. Sind nur die Grundlagen der Festlegung angegeben, so hat er spätestens drei Tage vor Ablauf der Bezugsfrist den Ausgabebetrag in den Gesellschaftsblättern und über ein elektronisches Informationsmedium bekannt zu machen.</P><P>(3) Das Bezugsrecht kann ganz oder zum Teil nur im Beschluß über die Erhöhung des Grundkapitals ausgeschlossen werden. In diesem Fall bedarf der Beschluß neben den in Gesetz oder Satzung für die Kapitalerhöhung aufgestellten Erfordernissen einer Mehrheit, die mindestens drei Viertel des bei der Beschlußfassung vertretenen Grundkapitals umfaßt. Die Satzung kann eine größere Kapitalmehrheit und weitere Erfordernisse bestimmen. Ein Ausschluß des Bezugsrechts ist insbesondere dann zulässig, wenn die Kapitalerhöhung gegen Bareinlagen zwanzig vom Hundert des Grundkapitals nicht übersteigt und der Ausgabebetrag den Börsenpreis nicht wesentlich unterschreitet.</P><P>(4) Ein Beschluß, durch den das Bezugsrecht ganz oder zum Teil ausgeschlossen wird, darf nur gefaßt werden, wenn die Ausschließung ausdrücklich und ordnungsgemäß bekanntgemacht worden ist. Der Vorstand hat der Hauptversammlung einen schriftlichen Bericht über den Grund für den teilweisen oder vollständigen Ausschluß des Bezugsrechts zugänglich zu machen; in dem Bericht ist der vorgeschlagene Ausgabebetrag zu begründen.</P><P>(5) Als Ausschluß des Bezugsrechts ist es nicht anzusehen, wenn nach dem Beschluß die neuen Aktien von einem Kreditinstitut, einem Wertpapierinstitut oder einem nach § 53 Abs. 1 Satz 1 oder § 53b Abs. 1 Satz 1 oder Abs. 7 des Gesetzes über das Kreditwesen tätigen Unternehmen mit der Verpflichtung übernommen werden sollen, sie den Aktionären zum Bezug anzubieten. Der Vorstand hat dieses Bezugsangebot mit den Angaben gemäß Absatz 2 Satz 1 und einen endgültigen Ausgabebetrag gemäß Absatz 2 Satz 2 bekannt zu machen; gleiches gilt, wenn die neuen Aktien von einem anderen als einem Kreditinstitut, Wertpapierinstitut oder Unternehmen im Sinne des Satzes 1 mit der Verpflichtung übernommen werden sollen, sie den Aktionären zum Bezug anzubieten.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 186 Abs. 3 Satz 1 and Satz 2** (Ausschluss des Bezugsrechts durch Beschluss über die Erhöhung des Grundkapitals, mit qualifizierter Mehrheit). The other subsections are out of scope: Abs. 1 (entitlement and two-week period), Abs. 2 (announcement of the issue price), Abs. 3 Satz 3 and 4 (Satzung may set a larger majority and further requirements; the "insbesondere" example for cash capital increases up to 20 % is not modelled as a condition), Abs. 4 (prior announcement and written report to the Hauptversammlung), and Abs. 5 (bank-offer exception, which is stated as a non-exclusion rule).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `exclusion_resolved` (trigger) | BOOL | `Das Bezugsrecht kann ganz oder zum Teil … ausgeschlossen werden` (Satz 1) | `exclusionResolved` |
| `in_capital_increase_resolution` | BOOL | `nur im Beschluß über die Erhöhung des Grundkapitals` (Satz 1) | `inCapitalIncreaseResolution` |
| `majority_share_bps` | BPS (0 to 10000) | `eine Mehrheit, die mindestens drei Viertel des bei der Beschlußfassung vertretenen Grundkapitals umfaßt` (Satz 2) | `majorityShareBps` |

The integer element uses basis points because the slice states a rate (three quarters). The threshold 7500 bps is the conversion of "drei Viertel" (75 %). It is not a number taken from another source.

## Verdict rule

- **`Holds`:** the trigger holds, the exclusion is made in the capital-increase resolution, and the majority covers at least 7500 bps of the represented share capital (`holds` = `all` of the trigger, the BOOL condition and `ge(majority_share_bps, 7500)`).
- **`Negated`:** the trigger holds but the location condition fails or the majority is below 7500 bps.
- **`Silent`:** the trigger fails. No resolution excludes the subscription right, so Abs. 3 is not engaged.

The consequence (the exclusion being permissible) is not an input element. `Holds` means the conditions of Abs. 3 Satz 1 and 2 are met.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS186`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same resolution with a majority of 7500 bps (`Holds`) versus 7499 bps (`Negated`). Only `majority_share_bps` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the capital-increase condition and the threshold.
- `silent_requires_no_exclusion`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/aktionaer.json` (Aktionär, subscription right holder) and `seats/vorstand.json` (Vorstand, for the company). `tests/mirror_cases.json` holds seven cases: `Holds` at and above the threshold, `Silent` (no exclusion), `Negated` (multiple failures), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the location flip and the 7499 bps boundary give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 Satz 1 and 2 are met in the input facts. A `Holds` verdict does not establish that a Satzung-based higher majority or the further requirements of Satz 3 are met, and it does not establish the Abs. 4 announcement and report requirements. The verdict does not model how the facts are established or the legal consequences of an exclusion.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
