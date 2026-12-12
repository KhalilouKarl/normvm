# ZPO § 586 — Klagefrist

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 586, 700372, 701157, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Die Klagen sind vor Ablauf der Notfrist eines Monats zu erheben.</P><P>(2) Die Frist beginnt mit dem Tag, an dem die Partei von dem Anfechtungsgrund Kenntnis erhalten hat, jedoch nicht vor eingetretener Rechtskraft des Urteils. Nach Ablauf von fünf Jahren, von dem Tag der Rechtskraft des Urteils an gerechnet, sind die Klagen unstatthaft.</P><P>(3) Die Vorschriften des vorstehenden Absatzes sind auf die Nichtigkeitsklage wegen mangelnder Vertretung nicht anzuwenden; die Frist für die Erhebung der Klage läuft von dem Tag, an dem der Partei und bei mangelnder Prozessfähigkeit ihrem gesetzlichen Vertreter das Urteil zugestellt ist.</P><P>(4) Die Vorschrift des Absatzes 2 Satz 2 ist auf die Restitutionsklage nach § 580 Nummer 8 nicht anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 586 Abs. 2 Satz 1** (Beginn der Klagefrist bei einem Anfechtungsgrund). Sentence 1 carries the conditions: `Die Frist beginnt mit dem Tag, an dem die Partei von dem Anfechtungsgrund Kenntnis erhalten hat, jedoch nicht vor eingetretener Rechtskraft des Urteils.` The consequence (the start of the Frist) is not an input element; `Holds` means that the consequence applies.

Out of scope: Abs. 1 (Notfrist eines Monats, a single condition), Abs. 2 Satz 2 (fünf-Jahres-Ausschluss; only two conditions, which cannot give six distinct test vectors), Abs. 3 (Nichtigkeitsklage wegen mangelnder Vertretung) and Abs. 4 (Restitutionsklage nach § 580 Nummer 8).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `anfechtungsgrund_vorliegend` (trigger) | BOOL | `von dem Anfechtungsgrund` (Abs. 2 Satz 1) | `anfechtungsgrundVorliegend` |
| `partei_kenntnis` | BOOL | `die Partei von dem Anfechtungsgrund Kenntnis erhalten hat` | `parteiKenntnis` |
| `rechtskraft_eingetreten` | BOOL | `jedoch nicht vor eingetretener Rechtskraft des Urteils` | `rechtskraftEingetreten` |

No element is an integer: the period of Satz 1 is not stated in days, euros or counts (`Monat` and `fünf Jahren` are periods in months and years and are not modelled here).

## Verdict rule

- **`Holds`:** the trigger holds, `partei_kenntnis` holds and `rechtskraft_eingetreten` holds (`holds` = `all` of the two conditions).
- **`Negated`:** the trigger holds but the Partei's Kenntnis or the eingetretene Rechtskraft is missing.
- **`Silent`:** the trigger fails. No Anfechtungsgrund is present, so Abs. 2 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS586`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same Anfechtungsgrund and Kenntnis with Rechtskraft present, `Holds`, versus Rechtskraft absent, `Negated`. Only `rechtskraft_eingetreten` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, Kenntnis and Rechtskraft.
- `silent_requires_no_grund`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds six distinct input vectors: `Holds`, three `Negated` vectors (the isolated flips of Kenntnis and Rechtskraft from the `Holds` vector, plus both missing), and two `Silent` vectors (the trigger absent, with the other elements present or absent).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts. It does not decide whether an Anfechtungsgrund exists, when knowledge was obtained, or whether a Urteil is rechtskräftig; those facts are inputs. It does not model the Fristberechnung (§§ 221 ff. ZPO), the five-year bar of Satz 2 or the exceptions in Abs. 3 and Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
