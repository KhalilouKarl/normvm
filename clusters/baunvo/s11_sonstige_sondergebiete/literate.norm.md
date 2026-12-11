# BauNVO § 11 — Sonstige Sondergebiete

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 11, 36766, 39552, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Als sonstige Sondergebiete sind solche Gebiete darzustellen und festzusetzen, die sich von den Baugebieten nach den §§ 2 bis 10 wesentlich unterscheiden.</P><P>(2) Für sonstige Sondergebiete sind die Zweckbestimmung und die Art der Nutzung darzustellen und festzusetzen. Als sonstige Sondergebiete kommen insbesondere in Betracht<BR/>Gebiete für den Fremdenverkehr, wie Kurgebiete und Gebiete für die Fremdenbeherbergung, auch mit einer Mischung von Fremdenbeherbergung oder Ferienwohnen einerseits sowie Dauerwohnen andererseits,<BR/>Ladengebiete,<BR/>Gebiete für Einkaufszentren und großflächige Handelsbetriebe,<BR/>Gebiete für Messen, Ausstellungen und Kongresse,<BR/>Hochschulgebiete,<BR/>Klinikgebiete,<BR/>Hafengebiete,<BR/>Gebiete für Anlagen, die der Erforschung, Entwicklung oder Nutzung erneuerbarer Energien, wie Windenergie und solare Strahlungsenergie, dienen.</P><P>(3) <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Einkaufszentren,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">großflächige Einzelhandelsbetriebe, die sich nach Art, Lage oder Umfang auf die Verwirklichung der Ziele der Raumordnung und Landesplanung oder auf die städtebauliche Entwicklung und Ordnung nicht nur unwesentlich auswirken können,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">sonstige großflächige Handelsbetriebe, die im Hinblick auf den Verkauf an letzte Verbraucher und auf die Auswirkungen den in Nummer 2 bezeichneten Einzelhandelsbetrieben vergleichbar sind,</LA></DD></DL>sind außer in Kerngebieten nur in für sie festgesetzten Sondergebieten zulässig. Auswirkungen im Sinne des Satzes 1 Nummer 2 und 3 sind insbesondere schädliche Umwelteinwirkungen im Sinne des § 3 des Bundes-Immissionsschutzgesetzes sowie Auswirkungen auf die infrastrukturelle Ausstattung, auf den Verkehr, auf die Versorgung der Bevölkerung im Einzugsbereich der in Satz 1 bezeichneten Betriebe, auf die Entwicklung zentraler Versorgungsbereiche in der Gemeinde oder in anderen Gemeinden, auf das Orts- und Landschaftsbild und auf den Naturhaushalt. Auswirkungen im Sinne des Satzes 2 sind bei Betrieben nach Satz 1 Nummer 2 und 3 in der Regel anzunehmen, wenn die Geschossfläche 1 200 m<SUP>2</SUP> überschreitet. Die Regel des Satzes 3 gilt nicht, wenn Anhaltspunkte dafür bestehen, dass Auswirkungen bereits bei weniger als 1 200 m<SUP>2</SUP> Geschossfläche vorliegen oder bei mehr als 1 200 m<SUP>2</SUP> Geschossfläche nicht vorliegen; dabei sind in Bezug auf die in Satz 2 bezeichneten Auswirkungen insbesondere die Gliederung und Größe der Gemeinde und ihrer Ortsteile, die Sicherung der verbrauchernahen Versorgung der Bevölkerung und das Warenangebot des Betriebs zu berücksichtigen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 11 Abs. 3 Satz 1** (Einkaufszentren, großflächige Handelsbetriebe; Zulässigkeit nur in festgesetzten Sondergebieten außer in Kerngebieten). Abs. 1 (general definition), Abs. 2 (Sondergebiet purposes) and Abs. 3 Satz 2 to 4 (Auswirkungen, the 1 200 m² presumption and its exceptions) are out of scope of this cluster.

| Element | Statutory words (Abs. 3 Satz 1, verbatim from the slice above) | Role |
|---|---|---|
| `large_retail_type` (E1) | "Einkaufszentren," / "großflächige Einzelhandelsbetriebe, die sich nach Art, Lage oder Umfang … nicht nur unwesentlich auswirken können," / "sonstige großflächige Handelsbetriebe … vergleichbar sind," (Nummer 1 bis 3) | `trigger` |
| `in_kerngebiet` (E2) | "außer in Kerngebieten" | input to `holds` (negated) |
| `festgesetztes_sondergebiet` (E3) | "nur in für sie festgesetzten Sondergebieten zulässig" | input to `holds` (negated) |

Element-to-words notes:
- E1 combines the three alternatives of Nummer 1 to 3 into one BOOL. The qualifiers "nicht nur unwesentlich auswirken können" (Nummer 2) and "vergleichbar" (Nummer 3) are part of E1 as stated.
- E2 and E3 are the two exceptions and conditions named in the sentence "sind außer in Kerngebieten nur in für sie festgesetzten Sondergebieten zulässig".

## Verdict rule

- **`Silent`:** E1 is false. The operation is not of a type named in Nummer 1 to 3, so Abs. 3 Satz 1 is not engaged.
- **`Holds`:** E1 is true, E2 is false and E3 is false. The restriction of Abs. 3 Satz 1 applies: the operation is outside a Kerngebiet and has no designated Sondergebiet for it.
- **`Negated`:** E1 is true and at least one of E2 or E3 is true. The operation is in a Kerngebiet or in a designated Sondergebiet, so the restriction of Abs. 3 Satz 1 does not apply.

The verdict is a formal classification of the three Boolean inputs. It does not decide whether a concrete building is permitted under other provisions.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.BaunvoS11`):
- `silent_witness`, `negated_witness` (listed operation in Kerngebiet), `holds_witness` (listed operation outside Kerngebiet and outside a Sondergebiet).
- `boundary_witness`: two inputs differing only in E2 (`in_kerngebiet` false versus true) with verdicts `Holds` and `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_listed_operation` as structural lemmas.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json`: six cases. C1 is the Holds base vector; C2, C3 and C4 flip E2, E3 and E1 from it. C5 and C6 add further Silent and Negated vectors.

## Opposing seats

- `seats/vorhabentraeger.json` (project developer / operator)
- `seats/gemeinde.json` (municipality as planning authority)

Each maps the three core fields. The E1 questions list all three alternatives of Nummer 1 to 3.

## Scope limits

- Only Abs. 3 Satz 1 is modelled. No Abs. 1, Abs. 2 or Abs. 3 Satz 2 to 4 rules are encoded.
- No integer element is used. Satz 1 states no number; the 1 200 m² figure in Abs. 3 Satz 3 belongs to the out-of-scope presumption.
- Other provisions of the BauNVO and of the Baugesetzbuch, and the Länder building law, are not considered.
- Streitstand on the notion of "Auswirkungen" and on the Kerngebiet boundary is not recorded here; `registers/forks.json` is outside this target folder.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
