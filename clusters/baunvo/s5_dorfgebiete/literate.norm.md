# BauNVO § 5 — Dorfgebiete

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 5, 22453, 24044, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Dorfgebiete dienen der Unterbringung der Wirtschaftsstellen land- und forstwirtschaftlicher Betriebe, dem Wohnen und der Unterbringung von nicht wesentlich störenden Gewerbebetrieben sowie der Versorgung der Bewohner des Gebiets dienenden Handwerksbetrieben. Auf die Belange der land- und forstwirtschaftlichen Betriebe einschließlich ihrer Entwicklungsmöglichkeiten ist vorrangig Rücksicht zu nehmen.</P><P>(2) Zulässig sind <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Wirtschaftsstellen land- und forstwirtschaftlicher Betriebe und die dazugehörigen Wohnungen und Wohngebäude,</LA></DD><DT>2.</DT><DD Font="normal"><LA>Kleinsiedlungen einschließlich Wohngebäude mit entsprechenden Nutzgärten und landwirtschaftliche Nebenerwerbsstellen,</LA></DD><DT>3.</DT><DD Font="normal"><LA>sonstige Wohngebäude,</LA></DD><DT>4.</DT><DD Font="normal"><LA>Betriebe zur Be- und Verarbeitung und Sammlung land- und forstwirtschaftlicher Erzeugnisse,</LA></DD><DT>5.</DT><DD Font="normal"><LA>Einzelhandelsbetriebe, Schank- und Speisewirtschaften sowie Betriebe des Beherbergungsgewerbes,</LA></DD><DT>6.</DT><DD Font="normal"><LA>sonstige Gewerbebetriebe,</LA></DD><DT>7.</DT><DD Font="normal"><LA>Anlagen für örtliche Verwaltungen sowie für kirchliche, kulturelle, soziale, gesundheitliche und sportliche Zwecke,</LA></DD><DT>8.</DT><DD Font="normal"><LA>Gartenbaubetriebe,</LA></DD><DT>9.</DT><DD Font="normal"><LA>Tankstellen.</LA></DD></DL></P><P>(3) Ausnahmsweise können Vergnügungsstätten im Sinne des § 4a Absatz 3 Nummer 2 zugelassen werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 5 Abs. 2** (Zulässig sind Nr. 1 bis 9). Abs. 1 (Zweckbestimmung, Rücksichtnahme auf land- und forstwirtschaftliche Belange) and Abs. 3 (Ausnahmsweise Zulassung von Vergnügungsstätten im Sinne des § 4a Absatz 3 Nummer 2) are out of scope of this cluster.

| Element id | Kind | Statutory words in the slice |
|---|---|---|
| `in_dorfgebiet` (trigger) | BOOL | "Dorfgebiete" (Abs. 1 Satz 1 and Abs. 2 "Zulässig sind" in Dorfgebieten, area reference) |
| `landforst_betrieb` | BOOL | "Wirtschaftsstellen land- und forstwirtschaftlicher Betriebe" und "Wohnungen" / "Wohngebäude" (Nr. 1); "Kleinsiedlungen" und "landwirtschaftliche Nebenerwerbsstellen" (Nr. 2); "Betriebe zur Be- und Verarbeitung und Sammlung land- und forstwirtschaftlicher Erzeugnisse" (Nr. 4) |
| `wohnen_sonstiges` | BOOL | "sonstige Wohngebäude" (Nr. 3) |
| `gewerbe_handel` | BOOL | "Einzelhandelsbetriebe", "Schank- und Speisewirtschaften", "Betriebe des Beherbergungsgewerbes" (Nr. 5); "sonstige Gewerbebetriebe" (Nr. 6); "Gartenbaubetriebe" (Nr. 8); "Tankstellen" (Nr. 9) |
| `gemeinbedarf_anlage` | BOOL | "Anlagen für örtliche Verwaltungen sowie für kirchliche, kulturelle, soziale, gesundheitliche und sportliche Zwecke" (Nr. 7) |

The slice states no number, so every element is BOOL. No integer threshold is modelled.

## Verdict rule

- **`Holds`:** `in_dorfgebiet` holds and at least one of `landforst_betrieb`, `wohnen_sonstiges`, `gewerbe_handel`, `gemeinbedarf_anlage` holds. The listed use is permitted under Abs. 2 in the Dorfgebiet.
- **`Negated`:** `in_dorfgebiet` holds but none of the four category elements holds. The use is outside the Abs. 2 list.
- **`Silent`:** `in_dorfgebiet` does not hold. § 5 is not engaged.

Manifest `holds`: `all[in_dorfgebiet, any[landforst_betrieb, wohnen_sonstiges, gewerbe_handel, gemeinbedarf_anlage]]`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: two inputs differing only in `landforst_betrieb` (`factsUnlisted` Negated, `factsFarm` Holds).
- `holds_requires_element` and `silent_requires_no_area` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness` for `evalVerdict`.

`tests/mirror_cases.json` holds ten fixtures: four Holds cases (one per category), one Negated, one Silent, and isolated flips of each element from the Holds vector.

## Opposing seats

`seats/bauherr.json` (developer, applicant for a use) and `seats/gemeinde.json` (municipality, planning and building control). Both map the five core fields and cover every statutory alternative of each element.

## Scope and limits

- Abs. 2 categories are modelled as four grouped Boolean elements. Each group joins the listed alternatives of its numbers. Whether a given facility falls under one alternative is the input, not a decided question.
- Abs. 2 Nr. 6 "sonstige Gewerbebetriebe" is listed without the qualifier "nicht wesentlich störend" that appears in Abs. 1. That qualifier is outside this cluster's modelled subsection.
- The Gebietsbezug (`in_dorfgebiet`) is an input. The cluster does not decide whether a plot lies in a Dorfgebiet.
- Abs. 3 (Ausnahme für Vergnügungsstätten) is not modelled. Its consequence is discretionary and is not a condition set.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted from BauNVO § 5.
