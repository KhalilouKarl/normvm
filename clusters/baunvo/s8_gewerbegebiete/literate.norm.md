# BauNVO § 8 — Gewerbegebiete

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 8, 32136, 33388, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Gewerbegebiete dienen vorwiegend der Unterbringung von nicht erheblich belästigenden Gewerbebetrieben.</P><P>(2) Zulässig sind <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Gewerbebetriebe aller Art einschließlich Anlagen zur Erzeugung von Strom oder Wärme aus solarer Strahlungsenergie oder Windenergie, Lagerhäuser, Lagerplätze und öffentliche Betriebe,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Geschäfts- , Büro- und Verwaltungsgebäude,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Tankstellen,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Anlagen für sportliche Zwecke.</LA></DD></DL></P><P>(3) Ausnahmsweise können zugelassen werden <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Wohnungen für Aufsichts- und Bereitschaftspersonen sowie für Betriebsinhaber und Betriebsleiter, die dem Gewerbebetrieb zugeordnet und ihm gegenüber in Grundfläche und Baumasse untergeordnet sind,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Anlagen für kirchliche, kulturelle, soziale und gesundheitliche Zwecke,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Vergnügungsstätten.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 8 Abs. 3 Satz 1 Nr. 1** (Wohnungen für Aufsichts- und Bereitschaftspersonen sowie für Betriebsinhaber und Betriebsleiter, die dem Gewerbebetrieb zugeordnet und ihm gegenüber in Grundfläche und Baumasse untergeordnet sind). Out of scope for this cluster: § 8 Abs. 1 (Zweckbestimmung), § 8 Abs. 2 (Nr. 1 bis 4, Katalog der zulässigen Nutzungen), § 8 Abs. 3 Satz 1 Nr. 2 und Nr. 3 (kirchliche, kulturelle, soziale und gesundheitliche Zwecke; Vergnügungsstätten).

The slice gives no numeric threshold, so every element is BOOL. No integer element is declared.

| Element id | Words of the slice (verbatim) | Kind |
|---|---|---|
| `in_gewerbegebiet` (trigger) | "Gewerbegebiete dienen vorwiegend" (Abs. 1 Satz 1) | BOOL |
| `wohnung_fuer_personal` | "Wohnungen für Aufsichts- und Bereitschaftspersonen sowie für Betriebsinhaber und Betriebsleiter" | BOOL |
| `zugeordnet_dem_gewerbebetrieb` | "die dem Gewerbebetrieb zugeordnet" | BOOL |
| `untergeordnet_grundflaeche_baumasse` | "ihm gegenüber in Grundfläche und Baumasse untergeordnet sind" | BOOL |

Notes on the mapping:
- `in_gewerbegebiet` carries the Gebietsbezug. Abs. 3 is read within the Gewerbegebiete named in Abs. 1 Satz 1. The slice itself does not repeat the word "Gewerbegebiet" in Abs. 3, so this element is a scope input and not a quoted condition of Abs. 3.
- `wohnung_fuer_personal` covers the personal group. Its four alternatives are Aufsichtspersonen, Bereitschaftspersonen, Betriebsinhaber and Betriebsleiter. The seat questions name each of them.
- `untergeordnet_grundflaeche_baumasse` is one condition with two measures. Both measures, Grundfläche and Baumasse, must hold for the element to be true.
- The lead-in "Ausnahmsweise können zugelassen werden" is not an element. It names the legal consequence, and `Holds` already means that the consequence applies.

## Verdict rule

`trigger` = `in_gewerbegebiet`. `holds` = all four elements.

- **`Holds`:** `in_gewerbegebiet`, `wohnung_fuer_personal`, `zugeordnet_dem_gewerbebetrieb` and `untergeordnet_grundflaeche_baumasse` all hold.
- **`Negated`:** `in_gewerbegebiet` holds, but at least one of the three personal, assignment or subordination conditions fails.
- **`Silent`:** `in_gewerbegebiet` does not hold. The rule is not engaged.

Lean `evalVerdict` in `export.lean` and `section8Abs3Verdict` in `core.lean` implement this rule.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: outside a Gewerbegebiet, `Silent`.
- `negated_witness`: inside a Gewerbegebiet, the dwelling is not for a listed person, `Negated`.
- `holds_witness`: all four conditions hold, `Holds`.
- `boundary_witness`: the two vectors differ in the personal-group condition only. `Holds` flips to `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_gewerbegebiet` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds seven cases. C1 is the `Holds` vector. C2, C3 and C4 flip one condition each (`Negated`). C5 flips the trigger (`Silent`). C6 and C7 are further distinct vectors.

## Scope limits

- Only § 8 Abs. 3 Satz 1 Nr. 1 is modelled. Abs. 1, Abs. 2 and Abs. 3 Nr. 2 and Nr. 3 are not decided here.
- The Gebietsbezug (`in_gewerbegebiet`) is an input. This cluster does not decide when an area counts as a Gewerbegebiet.
- The seat questions are descriptions of the four Boolean inputs. They are not a finding about any particular building.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
