# JGG § 16a — Jugendarrest neben Jugendstrafe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(jgg, § 16a, 81907, 83330, 5049ffa276569e6e739d22458f55635219f467c2c1d84c2f1c70d6ed332eac85) -->
```xml-slice
<Content><P>(1) Wird die Verhängung oder die Vollstreckung der Jugendstrafe zur Bewährung ausgesetzt, so kann abweichend von § 13 Absatz 1 daneben Jugendarrest verhängt werden, wenn<DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">dies unter Berücksichtigung der Belehrung über die Bedeutung der Aussetzung zur Bewährung und unter Berücksichtigung der Möglichkeit von Weisungen und Auflagen geboten ist, um dem Jugendlichen seine Verantwortlichkeit für das begangene Unrecht und die Folgen weiterer Straftaten zu verdeutlichen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">dies geboten ist, um den Jugendlichen zunächst für eine begrenzte Zeit aus einem Lebensumfeld mit schädlichen Einflüssen herauszunehmen und durch die Behandlung im Vollzug des Jugendarrests auf die Bewährungszeit vorzubereiten, oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">dies geboten ist, um im Vollzug des Jugendarrests eine nachdrücklichere erzieherische Einwirkung auf den Jugendlichen zu erreichen oder um dadurch bessere Erfolgsaussichten für eine erzieherische Einwirkung in der Bewährungszeit zu schaffen.</LA></DD></DL></P><P>(2) Jugendarrest nach Absatz 1 Nummer 1 ist in der Regel nicht geboten, wenn der Jugendliche bereits früher Jugendarrest als Dauerarrest verbüßt oder sich nicht nur kurzfristig im Vollzug von Untersuchungshaft befunden hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 16a Abs. 1** (Jugendarrest neben einer zur Bewährung ausgesetzten Jugendstrafe). The other parts are out of scope: the modification „abweichend von § 13 Absatz 1“ (a consequence, not an element) and § 16a Abs. 2 (the in-der-Regel-Ausnahme for Nr. 1, which concerns earlier Dauerarrest or Untersuchungshaft).

The legal consequence of Abs. 1 („so kann … daneben Jugendarrest verhängt werden“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `jugendstrafe_ausgesetzt` | „Wird die Verhängung oder die Vollstreckung der Jugendstrafe zur Bewährung ausgesetzt“ | BOOL | `trigger` |
| `nr1_verantwortlichkeit` | „dies unter Berücksichtigung der Belehrung über die Bedeutung der Aussetzung zur Bewährung und unter Berücksichtigung der Möglichkeit von Weisungen und Auflagen geboten ist, um dem Jugendlichen seine Verantwortlichkeit für das begangene Unrecht und die Folgen weiterer Straftaten zu verdeutlichen“ (Nr. 1) | BOOL | alternative in `holds` |
| `nr2_herausnahme` | „dies geboten ist, um den Jugendlichen zunächst für eine begrenzte Zeit aus einem Lebensumfeld mit schädlichen Einflüssen herauszunehmen und durch die Behandlung im Vollzug des Jugendarrests auf die Bewährungszeit vorzubereiten“ (Nr. 2) | BOOL | alternative in `holds` |
| `nr3_erzieherische_einwirkung` | „dies geboten ist, um im Vollzug des Jugendarrests eine nachdrücklichere erzieherische Einwirkung auf den Jugendlichen zu erreichen oder um dadurch bessere Erfolgsaussichten für eine erzieherische Einwirkung in der Bewährungszeit zu schaffen“ (Nr. 3) | BOOL | alternative in `holds` |

The slice states the alternatives Nr. 1, Nr. 2 and Nr. 3 in a list after „wenn“, joined by „oder“ before Nr. 3, so they are modelled as alternatives (`any`), not as cumulative conditions. The slice states no number in Abs. 1 (the „begrenzte Zeit“ in Nr. 2 is not quantified), so no integer element is used.

## Verdict rule

- **`Silent`:** `jugendstrafe_ausgesetzt` is false. The rule is not engaged.
- **`Holds`:** the trigger is true and at least one of `nr1_verantwortlichkeit`, `nr2_herausnahme`, `nr3_erzieherische_einwirkung` is true.
- **`Negated`:** the trigger is true and none of the three alternatives is true.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds eight cases: base Holds (Nr. 1), Silent with no suspension, Negated and Silent as isolated trigger/alternative flips, Holds with Nr. 2 or Nr. 3 flipped on, and Holds with Nr. 2 only and with Nr. 3 only.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case with Nr. 1 set to true, and the same case with only `nr1_verantwortlichkeit` set to false, which gives Negated.
- `holds_requires_trigger_and_alternative` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/jugendgericht.json` (erkennendes Jugendgericht) and `seats/jugendlicher.json` (betroffener Jugendlicher) map the same four core fields. The trigger question on each seat names both alternatives, „Verhängung“ and „Vollstreckung“. Each Nr. question names the statutory alternative it maps to.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
