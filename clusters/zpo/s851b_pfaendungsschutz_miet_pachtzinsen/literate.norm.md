# ZPO § 851b — Pfändungsschutz bei Miet- und Pachtzinsen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 851b, 995362, 996947, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Die Pfändung von Miete und Pacht ist auf Antrag des Schuldners vom Vollstreckungsgericht insoweit aufzuheben, als diese Einkünfte für den Schuldner zur laufenden Unterhaltung des Grundstücks, zur Vornahme notwendiger Instandsetzungsarbeiten und zur Befriedigung von Ansprüchen unentbehrlich sind, die bei einer Zwangsvollstreckung in das Grundstück dem Anspruch des Gläubigers nach § 10 des Gesetzes über die Zwangsversteigerung und die Zwangsverwaltung vorgehen würden. Das Gleiche gilt von der Pfändung von Barmitteln und Guthaben, die aus Miet- oder Pachtzahlungen herrühren und zu den in Satz 1 bezeichneten Zwecken unentbehrlich sind.</P><P>(2) Wird der Antrag nicht binnen einer Frist von zwei Wochen gestellt, so ist er ohne sachliche Prüfung zurückzuweisen, wenn das Vollstreckungsgericht der Überzeugung ist, dass der Schuldner den Antrag in der Absicht der Verschleppung oder aus grober Nachlässigkeit nicht früher gestellt hat. Die Frist beginnt mit der Pfändung.</P><P>(3) Anordnungen nach Absatz 1 können mehrmals ergehen und, soweit es nach Lage der Verhältnisse geboten ist, auf Antrag aufgehoben oder abgeändert werden.</P><P>(4) Vor den in den Absätzen 1 und 3 bezeichneten Entscheidungen ist, soweit dies ohne erhebliche Verzögerung möglich ist, der Gläubiger zu hören. Die für die Entscheidung wesentlichen tatsächlichen Verhältnisse sind glaubhaft zu machen. Die Pfändung soll unterbleiben, wenn offenkundig ist, dass die Voraussetzungen für die Aufhebung der Zwangsvollstreckung nach Absatz 1 vorliegen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 851b Abs. 1 Satz 1 and Satz 2** (Aufhebung der Pfändung von Miet- und Pachtzinsen auf Antrag des Schuldners). Satz 1 carries the conditions for the Aufhebung of an attachment of rent and lease; Satz 2 extends the rule to Barmittel und Guthaben aus Miet- oder Pachtzahlungen, which are covered by the trigger element and by the same purpose condition.

Out of scope: Abs. 2 (two-week period and rejection without examination), Abs. 3 (repeated orders and their modification), Abs. 4 (hearing of the creditor and the proof of the facts). The Vollstreckungsgericht as decision-maker is not modelled as an element. The meaning of § 10 ZVG is not modelled; it appears only as a reference in the purpose condition.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `rent_attachment` (trigger) | BOOL | `Die Pfändung von Miete und Pacht` (Satz 1); `Die Pfändung von Barmitteln und Guthaben, die aus Miet- oder Pachtzahlungen herrühren` (Satz 2) | `rentAttachment` |
| `debtor_application` | BOOL | `auf Antrag des Schuldners` | `debtorApplication` |
| `indispensable_for_purposes` | BOOL | `insoweit ... unentbehrlich sind` with the purposes `zur laufenden Unterhaltung des Grundstücks`, `zur Vornahme notwendiger Instandsetzungsarbeiten` and `zur Befriedigung von Ansprüchen ... nach § 10 des Gesetzes über die Zwangsversteigerung und die Zwangsverwaltung vorgehen würden`; Satz 2 `zu den in Satz 1 bezeichneten Zwecken unentbehrlich` | `indispensableForPurposes` |

No element is an integer: the slice states no amount, period or count for this subsection. The `insoweit` partial lifting is the legal consequence and is not an input. The consequence (`aufzuheben`) is not an input element. `Holds` means that the conditions of Abs. 1 are met and the Aufhebung applies.

Reading note: the three named purposes are modelled as one BOOL condition (`indispensable_for_purposes`), read as "unentbehrlich for the stated purposes" without deciding whether one purpose suffices or all are needed. This reading is not settled in the slice text and is recorded as an open point in the report, not as a fork.

## Verdict rule

- **`Holds`:** `rent_attachment` holds, `debtor_application` holds and `indispensable_for_purposes` holds (`holds` = `all` of the three elements).
- **`Negated`:** `rent_attachment` holds but the debtor application or the indispensability fails.
- **`Silent`:** `rent_attachment` fails. The attachment does not concern rent, lease or their payments, so § 851b Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS851b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same attachment with the debtor application present and the income indispensable, `Holds`, versus the same attachment with the income not indispensable, `Negated`. Only `indispensable_for_purposes` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_no_rent_attachment`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/schuldner.json` (Schuldner) and `seats/glaeubiger.json` (Gläubiger). Each seat question for `indispensable_for_purposes` names all three purposes. `tests/mirror_cases.json` lists all eight Boolean vectors once: `Holds`, three `Negated` vectors (one or both failing conditions), and four `Silent` vectors (trigger absent). The isolated flips from the `Holds` vector are `ZPO851B-C2` (indispensability, Negated) and `ZPO851B-C5` (trigger, Silent). The debtor-application flip is `ZPO851B-C3` (Negated).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, the amount that is released (`insoweit`), the procedure before the Vollstreckungsgericht, or the rules of Abs. 2 to Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
