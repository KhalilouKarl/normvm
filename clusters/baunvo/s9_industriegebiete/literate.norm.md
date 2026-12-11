# BauNVO § 9 — Industriegebiete

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 9, 33634, 34688, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Industriegebiete dienen ausschließlich der Unterbringung von Gewerbebetrieben, und zwar vorwiegend solcher Betriebe, die in anderen Baugebieten unzulässig sind.</P><P>(2) Zulässig sind <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Gewerbebetriebe aller Art einschließlich Anlagen zur Erzeugung von Strom oder Wärme aus solarer Strahlungsenergie oder Windenergie, Lagerhäuser, Lagerplätze und öffentliche Betriebe,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Tankstellen.</LA></DD></DL></P><P>(3) Ausnahmsweise können zugelassen werden <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Wohnungen für Aufsichts- und Bereitschaftspersonen sowie für Betriebsinhaber und Betriebsleiter, die dem Gewerbebetrieb zugeordnet und ihm gegenüber in Grundfläche und Baumasse untergeordnet sind,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Anlagen für kirchliche, kulturelle, soziale, gesundheitliche und sportliche Zwecke.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 9 Abs. 3 Satz 1 Nr. 1** (Ausnahmsweise zulassbare Wohnungen). Out of scope: Abs. 1 (Zweckbestimmung), Abs. 2 (Liste der zulässigen Nutzungen, Nr. 1 und Nr. 2), and Abs. 3 Satz 1 Nr. 2 (Anlagen für kirchliche, kulturelle, soziale, gesundheitliche und sportliche Zwecke). Each is a separate rule and is not modelled here.

The four elements are conditions only. The kernel does not decide whether an exception is granted, which the text leaves to the authority ("können ... zugelassen werden"). `Holds` means that all four conditions of Abs. 3 Satz 1 Nr. 1 are met.

| Element id | Statutory words (verbatim slice, Abs. 3 Satz 1 Nr. 1) | Kind |
|---|---|---|
| `industriegebiet` (trigger) | `Industriegebiete` (Abs. 1 Satz 1 and the scope of Abs. 3) | BOOL |
| `wohnung_aufsicht_oder_betriebsperson` | `Wohnungen für Aufsichts- und Bereitschaftspersonen sowie für Betriebsinhaber und Betriebsleiter` | BOOL |
| `dem_gewerbebetrieb_zugeordnet` | `die dem Gewerbebetrieb zugeordnet` | BOOL |
| `untergeordnet_grundflaeche_baumasse` | `ihm gegenüber in Grundfläche und Baumasse untergeordnet sind` | BOOL |

No element is an integer. The slice states no number, amount, period or rate for Abs. 3 Satz 1 Nr. 1, so no threshold is invented.

The alternatives inside element 2 (Aufsichtsperson, Bereitschaftsperson, Betriebsinhaber, Betriebsleiter) are each covered by a seat question in `seats/party_a.json` and `seats/party_b.json`.

## Verdict rule

- **`Silent`:** `industriegebiet` is false. Abs. 3 is not engaged.
- **`Holds`:** `industriegebiet` is true and all three further conditions hold.
- **`Negated`:** `industriegebiet` is true and at least one of the three further conditions fails.

Manifest: `trigger` = `industriegebiet`; `holds` = `all` of the four element ids.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.BaunvoS9`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: 3 of 4 conditions (dwelling not assigned to the enterprise, `Negated`) versus 4 of 4 conditions (`Holds`), with the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_industriegebiet` as general lemmas.

`export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures: the Holds vector, one isolated flip per element (three `Negated` flips, one `Silent` flip of the trigger), a `Negated` vector with only the trigger set, and an all-false `Silent` vector.

## Opposing seats

- `seats/party_a.json` (`behoerde`, Bauaufsicht) and `seats/party_b.json` (`bauherr`, Bauherr / Betreiber) project onto the same four core fields.

## Scope limits

- Only Abs. 3 Satz 1 Nr. 1 is modelled. Abs. 1, Abs. 2 and Abs. 3 Satz 1 Nr. 2 are out of scope.
- The grant of an exception is discretionary in the text ("können ... zugelassen werden"). The kernel models the conditions only and does not model the grant decision.
- The Abs. 3 Nr. 1 wording "in Grundfläche und Baumasse untergeordnet" is a comparative condition. It is modelled as one Boolean, without a numeric threshold.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
