# BauNVO § 12 — Stellplätze und Garagen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 12, 39807, 42057, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Stellplätze und Garagen sind in allen Baugebieten zulässig, soweit sich aus den Absätzen 2 bis 6 nichts anderes ergibt.</P><P>(2) In Kleinsiedlungsgebieten, reinen Wohngebieten und allgemeinen Wohngebieten sowie Sondergebieten, die der Erholung dienen, sind Stellplätze und Garagen nur für den durch die zugelassene Nutzung verursachten Bedarf zulässig.</P><P>(3) Unzulässig sind <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Stellplätze und Garagen für Lastkraftwagen und Kraftomnibusse sowie für Anhänger dieser Kraftfahrzeuge in reinen Wohngebieten,</LA></DD><DT>2.</DT><DD Font="normal"><LA>Stellplätze und Garagen für Kraftfahrzeuge mit einem Eigengewicht über 3,5 Tonnen sowie für Anhänger dieser Kraftfahrzeuge in Kleinsiedlungsgebieten und allgemeinen Wohngebieten.</LA></DD></DL></P><P>(4) Im Bebauungsplan kann, wenn besondere städtebauliche Gründe dies rechtfertigen (§ 9 Absatz 3 des Baugesetzbuchs), festgesetzt werden, dass in bestimmten Geschossen nur Stellplätze oder Garagen und zugehörige Nebeneinrichtungen (Garagengeschosse) zulässig sind. Eine Festsetzung nach Satz 1 kann auch für Geschosse unterhalb der Geländeoberfläche getroffen werden. Bei Festsetzungen nach den Sätzen 1 und 2 sind Stellplätze und Garagen auf dem Grundstück nur in den festgesetzten Geschossen zulässig, soweit der Bebauungsplan nichts anderes bestimmt.</P><P>(5) Im Bebauungsplan kann, wenn besondere städtebauliche Gründe dies rechtfertigen (§ 9 Absatz 3 des Baugesetzbuchs), festgesetzt werden, dass in Teilen von Geschossen nur Stellplätze und Garagen zulässig sind. Absatz 4 Satz 2 und 3 gilt entsprechend.</P><P>(6) Im Bebauungsplan kann festgesetzt werden, dass in Baugebieten oder bestimmten Teilen von Baugebieten Stellplätze und Garagen unzulässig oder nur in beschränktem Umfang zulässig sind, soweit landesrechtliche Vorschriften nicht entgegenstehen.</P><P>(7) Die landesrechtlichen Vorschriften über die Ablösung der Verpflichtung zur Herstellung von Stellplätzen und Garagen sowie die Verpflichtung zur Herstellung von Stellplätzen und Garagen außerhalb der im Bebauungsplan festgesetzten Bereiche bleiben bei Festsetzungen nach den Absätzen 4 bis 6 unberührt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 12 Abs. 3** (Unzulässigkeit von Stellplätzen und Garagen für bestimmte Fahrzeuge in bestimmten Wohngebieten), Nr. 1 and Nr. 2. The other subsections are out of scope: Abs. 1 (Grundsatz der Zulässigkeit), Abs. 2 (Bedarfsbeschränkung in Kleinsiedlungs-, Wohn- und Erholungsgebieten), Abs. 4 to 6 (Festsetzungen im Bebauungsplan) and Abs. 7 (Ablösung nach Landesrecht).

The legal consequence of Abs. 3 („Unzulässig sind“) is not an element. `Holds` means that the consequence applies.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `in_reinem_wohngebiet` | „in reinen Wohngebieten“ (Nr. 1) | BOOL | part of `trigger` and of Nr. 1 in `holds` |
| `in_kleinsiedlung_oder_allgemeinem_wohngebiet` | „in Kleinsiedlungsgebieten und allgemeinen Wohngebieten“ (Nr. 2) | BOOL | part of `trigger` and of Nr. 2 in `holds` |
| `fahrzeug_lkw_kraftomnibus_oder_anhaenger` | „Stellplätze und Garagen für Lastkraftwagen und Kraftomnibusse sowie für Anhänger dieser Kraftfahrzeuge“ (Nr. 1) | BOOL | condition in Nr. 1 of `holds` |
| `kfz_eigengewicht_ueber_3_5_t` | „für Kraftfahrzeuge mit einem Eigengewicht über 3,5 Tonnen sowie für Anhänger dieser Kraftfahrzeuge“ (Nr. 2) | BOOL | condition in Nr. 2 of `holds` |

The slice gives the weight limit only as „3,5 Tonnen“, a unit that the integer kinds do not cover, so it is modelled as one Boolean element and no number is invented. The area groups are kept as two Boolean elements because Nr. 1 names only „reinen Wohngebieten“ and Nr. 2 names „Kleinsiedlungsgebieten und allgemeinen Wohngebieten“.

## Verdict rule

- **`Silent`:** neither `in_reinem_wohngebiet` nor `in_kleinsiedlung_oder_allgemeinem_wohngebiet` is true. Abs. 3 does not cover the site.
- **`Holds`:** (`in_reinem_wohngebiet` and `fahrzeug_lkw_kraftomnibus_oder_anhaenger`) or (`in_kleinsiedlung_oder_allgemeinem_wohngebiet` and `kfz_eigengewicht_ueber_3_5_t`).
- **`Negated`:** the trigger is true, but neither alternative of `holds` is satisfied.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds nine cases: four base cases (both alternatives of Holds, Silent, Negated), and one isolated flip per element from the Holds vector `(reinem T, klein F, lkw T, gewicht F)`. The flips of `in_kleinsiedlung_oder_allgemeinem_wohngebiet` and `kfz_eigengewicht_ueber_3_5_t` stay `Holds`, because the Nr. 1 alternative still applies. That is the correct expected verdict for an OR of two alternatives.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `fahrzeug_lkw_kraftomnibus_oder_anhaenger` set to false, which gives Negated.
- `holds_requires_trigger_and_alternative` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

`seats/bauherr.json` (Bauherrschaft) and `seats/bauaufsicht.json` (Bauaufsichtsbehörde) map the same four core fields. The area questions name every alternative of the trigger: „reines Wohngebiet“, and „Kleinsiedlungsgebiet“ or „allgemeines Wohngebiet“. The vehicle questions name both the Lastkraftwagen, Kraftomnibus and Anhänger alternatives and the Eigengewicht-über-3,5-Tonnen and Anhänger alternatives.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
