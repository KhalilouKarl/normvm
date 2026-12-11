# SGG § 173 — Beschwerdefrist und Beschwerdeform

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 173, 210820, 211374, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>Die Beschwerde ist binnen eines Monats nach Bekanntgabe der Entscheidung beim Sozialgericht schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle einzulegen; § 181 des Gerichtsverfassungsgesetzes bleibt unberührt. Die Beschwerdefrist ist auch gewahrt, wenn die Beschwerde innerhalb der Frist bei dem Landessozialgericht schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle eingelegt wird. Die Belehrung über das Beschwerderecht ist auch mündlich möglich; sie ist dann aktenkundig zu machen.</P></Content>
```

## Tatbestand → elements

Modelled rule: the first two sentences of § 173 (Beschwerdefrist of one month after Bekanntgabe, filing at the Sozialgericht or, within that period, at the Landessozialgericht, and the form requirement „schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle“). The statute has no Absätze in this slice, so the sentences are the units of the rule.

Out of scope: the cross-reference „§ 181 des Gerichtsverfassungsgesetzes bleibt unberührt“ (not restated here), and the last sentence on the Belehrung über das Beschwerderecht (mündlich möglich, aktenkundig zu machen). The consequence „einzulegen“ is not an element: `Holds` means that the requirements are met.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `beschwerde_gegen_sg_entscheidung` | „Bekanntgabe der Entscheidung beim Sozialgericht“ (Beschwerde gegen eine Entscheidung des Sozialgerichts) | BOOL | `trigger` |
| `frist_gewahrt` | „binnen eines Monats nach Bekanntgabe der Entscheidung beim Sozialgericht“; „Die Beschwerdefrist ist auch gewahrt, wenn die Beschwerde innerhalb der Frist bei dem Landessozialgericht … eingelegt wird“ | BOOL | condition in `holds` |
| `form_eingehalten` | „schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle“ | BOOL | condition in `holds` |

The slice states the period as „eines Monats“, a period in months. Per the protocol, a period in months is a Boolean element („innerhalb der Frist“), not an integer, so no integer element is used. The alternative places of filing (Sozialgericht or Landessozialgericht) and the alternative forms (schriftlich or zu Protokoll) are both kept inside their element and named in the seat questions.

## Verdict rule

- **`Silent`:** `beschwerde_gegen_sg_entscheidung` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `frist_gewahrt` and `form_eingehalten` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Negated, one Silent with trigger false, and one Silent with all elements false. The three isolated flips from the Holds vector are covered: frist (TFT, Negated), form (TTF, Negated) and trigger (FTT, Silent).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `frist_gewahrt` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/beschwerdefuehrer.json` (Beschwerdeführende Person) and `seats/gegenpartei.json` (Gegenpartei, Beschwerdegegner) map the same three core fields. The frist question names both alternatives (Sozialgericht, and Landessozialgericht within the period). The form question names both alternatives (schriftlich, and zu Protokoll des Urkundsbeamten der Geschäftsstelle).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
