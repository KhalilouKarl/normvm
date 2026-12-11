# BauNVO § 21a — Stellplätze, Garagen und Gemeinschaftsanlagen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 21a, 60983, 62956, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Garagengeschosse oder ihre Baumasse sind in sonst anders genutzten Gebäuden auf die Zahl der zulässigen Vollgeschosse oder auf die zulässige Baumasse nicht anzurechnen, wenn der Bebauungsplan dies festsetzt oder als Ausnahme vorsieht.</P><P>(2) Der Grundstücksfläche im Sinne des § 19 Absatz 3 sind Flächenanteile an außerhalb des Baugrundstücks festgesetzten Gemeinschaftsanlagen im Sinne des § 9 Absatz 1 Nummer 22 des Baugesetzbuchs hinzuzurechnen, wenn der Bebauungsplan dies festsetzt oder als Ausnahme vorsieht.</P><P>(3) Soweit § 19 Absatz 4 nicht entgegensteht, ist eine Überschreitung der zulässigen Grundfläche durch überdachte Stellplätze und Garagen bis zu 0,1 der Fläche des Baugrundstücks zulässig; eine weitergehende Überschreitung kann ausnahmsweise zugelassen werden <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>in Kerngebieten, Gewerbegebieten und Industriegebieten,</LA></DD><DT>2.</DT><DD Font="normal"><LA>in anderen Baugebieten, soweit solche Anlagen nach § 9 Absatz 1 Nummer 4 des Baugesetzbuchs im Bebauungsplan festgesetzt sind.</LA></DD></DL></P><P>(4) Bei der Ermittlung der Geschossfläche oder der Baumasse bleiben unberücksichtigt die Flächen oder Baumassen von <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Garagengeschossen, die nach Absatz 1 nicht angerechnet werden,</LA></DD><DT>2.</DT><DD Font="normal"><LA>Stellplätzen und Garagen, deren Grundflächen die zulässige Grundfläche unter den Voraussetzungen des Absatzes 3 überschreiten,</LA></DD><DT>3.</DT><DD Font="normal"><LA>Stellplätzen und Garagen in Vollgeschossen, wenn der Bebauungsplan dies festsetzt oder als Ausnahme vorsieht.</LA></DD></DL></P><P>(5) Die zulässige Geschossfläche oder die zulässige Baumasse ist um die Flächen oder Baumassen notwendiger Garagen, die unter der Geländeoberfläche hergestellt werden, insoweit zu erhöhen, als der Bebauungsplan dies festsetzt oder als Ausnahme vorsieht.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 21a Abs. 3 Satz 1** (Überschreitung der zulässigen Grundfläche durch überdachte Stellplätze und Garagen bis zu 0,1 der Fläche des Baugrundstücks, soweit § 19 Absatz 4 nicht entgegensteht). The other subsections are out of scope: Abs. 1 (Garagengeschosse), Abs. 2 (Gemeinschaftsanlagen), Abs. 3 Satz 2 (ausnahmsweise weitergehende Überschreitung, Nummern 1 und 2) and Abs. 4 and 5 (Anrechnung und Geschossfläche). A `Negated` verdict here means only that the Satz 1 conditions are not all met. It does not evaluate the Ausnahme route of Satz 2.

The legal consequence of Satz 1 (die Überschreitung ist zulässig) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 3 Satz 1) | Kind | Role |
|---|---|---|---|
| `ueberdachte_stellplaetze_ueberschreitung` | „eine Überschreitung der zulässigen Grundfläche durch überdachte Stellplätze und Garagen“ | BOOL | `trigger` |
| `s19_abs4_nicht_entgegen` | „Soweit § 19 Absatz 4 nicht entgegensteht“ | BOOL | condition in `holds` |
| `ueberschreitung_anteil_bps` | „bis zu 0,1 der Fläche des Baugrundstücks“ (1000 basis points) | BPS, 0 to 10000 | condition in `holds`, `le` against 1000 |

The threshold 0,1 is the only number in Abs. 3 Satz 1. It is modelled as 1000 basis points (BPS, scale 10000), with the boundary witness at 1000 (Holds) and 1001 (Negated). No other threshold is used.

## Verdict rule

- **`Silent`:** `ueberdachte_stellplaetze_ueberschreitung` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `s19_abs4_nicht_entgegen` is true, and `ueberschreitung_anteil_bps` is at most 1000.
- **`Negated`:** the trigger is true, but `s19_abs4_nicht_entgegen` is false or `ueberschreitung_anteil_bps` is above 1000.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: one Holds at the bound (C1), one Holds at zero (C7), one Silent base case (C2), and isolated boundary cases: the BPS threshold at 1001 (C4), the trigger flipped (C5), and § 19 Absatz 4 flipped (C6). C3 is a Negated case with § 19 Absatz 4 in the way at 500 basis points.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case at 1000 basis points, and the same case at 1001 basis points, which gives Negated.
- `holds_requires_all_elements` as a general lemma (Holds implies the trigger, § 19 Absatz 4 not opposed, and at most 1000 basis points).

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/bauherr.json` (Bauherr, Antragsteller) and `seats/gemeinde.json` (Gemeinde, Bebauungsplan und Baugenehmigung) map the same three core fields. Both seats ask about the trigger with both alternatives named in the slice (überdachte Stellplätze und überdachte Garagen). Both ask about § 19 Absatz 4 in the same polarity as the core field (true = does not stand in the way). Both ask for the exceedance in basis points of the Baugrundstücksfläche.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
