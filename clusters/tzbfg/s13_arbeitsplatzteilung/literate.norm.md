# TzBfG § 13 — Arbeitsplatzteilung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tzbfg, § 13, 23238, 24772, 3bea4321d31330fba7a0dea7ee4d70c85c7ce8b70d881c22fa0def8461b35800) -->
```xml-slice
<Content><P>(1) Arbeitgeber und Arbeitnehmer können vereinbaren, dass mehrere Arbeitnehmer sich die Arbeitszeit an einem Arbeitsplatz teilen (Arbeitsplatzteilung). Ist einer dieser Arbeitnehmer an der Arbeitsleistung verhindert, sind die anderen Arbeitnehmer zur Vertretung verpflichtet, wenn sie der Vertretung im Einzelfall zugestimmt haben. Eine Pflicht zur Vertretung besteht auch, wenn der Arbeitsvertrag bei Vorliegen dringender betrieblicher Gründe eine Vertretung vorsieht und diese im Einzelfall zumutbar ist.</P><P>(2) Scheidet ein Arbeitnehmer aus der Arbeitsplatzteilung aus, so ist die darauf gestützte Kündigung des Arbeitsverhältnisses eines anderen in die Arbeitsplatzteilung einbezogenen Arbeitnehmers durch den Arbeitgeber unwirksam. Das Recht zur Änderungskündigung aus diesem Anlass und zur Kündigung des Arbeitsverhältnisses aus anderen Gründen bleibt unberührt.</P><P>(3) Die Absätze 1 und 2 sind entsprechend anzuwenden, wenn sich Gruppen von Arbeitnehmern auf bestimmten Arbeitsplätzen in festgelegten Zeitabschnitten abwechseln, ohne dass eine Arbeitsplatzteilung im Sinne des Absatzes 1 vorliegt.</P><P>(4) Durch Tarifvertrag kann von den Absätzen 1 und 3 auch zuungunsten des Arbeitnehmers abgewichen werden, wenn der Tarifvertrag Regelungen über die Vertretung der Arbeitnehmer enthält. Im Geltungsbereich eines solchen Tarifvertrages können nicht tarifgebundene Arbeitgeber und Arbeitnehmer die Anwendung der tariflichen Regelungen über die Arbeitsplatzteilung vereinbaren.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 13 Abs. 1** (Arbeitsplatzteilung und die Vertretungspflicht der übrigen Arbeitnehmer). The other subsections are out of scope: § 13 Abs. 2 (Kündigung nach Ausscheiden aus der Arbeitsplatzteilung), Abs. 3 (wechselnde Arbeitnehmergruppen), and Abs. 4 (Tarifvertrag). The legal consequence of Abs. 1 (die anderen Arbeitnehmer „zur Vertretung verpflichtet“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `arbeitsplatzteilung_vereinbart` | „Arbeitgeber und Arbeitnehmer können vereinbaren, dass mehrere Arbeitnehmer sich die Arbeitszeit an einem Arbeitsplatz teilen (Arbeitsplatzteilung)“ | BOOL | `trigger` |
| `arbeitnehmer_verhindert` | „Ist einer dieser Arbeitnehmer an der Arbeitsleistung verhindert“ | BOOL | condition in `holds` |
| `vertretungsgrundlage_gegeben` | „wenn sie der Vertretung im Einzelfall zugestimmt haben“ (Satz 2); „Eine Pflicht zur Vertretung besteht auch, wenn der Arbeitsvertrag bei Vorliegen dringender betrieblicher Gründe eine Vertretung vorsieht und diese im Einzelfall zumutbar ist“ (Satz 3) | BOOL | condition in `holds` |

The two alternatives of the basis for substitution are combined in one Boolean element, because both alternatives lead to the same consequence. Satz 3 is modelled as one alternative: urgent operational reasons, a substitution provision in the employment contract and individual reasonableness are all part of the alternative. The slice states no number in Abs. 1, so no integer element is used.

## Verdict rule

- **`Silent`:** `arbeitsplatzteilung_vereinbart` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `arbeitnehmer_verhindert` is true, and `vertretungsgrundlage_gegeben` is true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, three Negated and two Silent. Each element is flipped once in isolation from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `vertretungsgrundlage_gegeben` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/arbeitgeber.json` (Arbeitgeber) and `seats/arbeitnehmer.json` (vertretungspflichtiger Arbeitnehmer) map the same three core fields. The substitution question on each seat names both alternatives of the basis: the Zustimmung im Einzelfall and the dringende betriebliche Gründe with the Vertretungsregelung im Arbeitsvertrag and the Zumutbarkeit.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
