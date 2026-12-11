# JGG § 21 — Strafaussetzung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(jgg, § 21, 86190, 87556, 5049ffa276569e6e739d22458f55635219f467c2c1d84c2f1c70d6ed332eac85) -->
```xml-slice
<Content><P>(1) Bei der Verurteilung zu einer Jugendstrafe von nicht mehr als einem Jahr setzt das Gericht die Vollstreckung der Strafe zur Bewährung aus, wenn zu erwarten ist, daß der Jugendliche sich schon die Verurteilung zur Warnung dienen lassen und auch ohne die Einwirkung des Strafvollzugs unter der erzieherischen Einwirkung in der Bewährungszeit künftig einen rechtschaffenen Lebenswandel führen wird. Dabei sind namentlich die Persönlichkeit des Jugendlichen, sein Vorleben, die Umstände seiner Tat, sein Verhalten nach der Tat, seine Lebensverhältnisse und die Wirkungen zu berücksichtigen, die von der Aussetzung für ihn zu erwarten sind. Das Gericht setzt die Vollstreckung der Strafe auch dann zur Bewährung aus, wenn die in Satz 1 genannte Erwartung erst dadurch begründet wird, dass neben der Jugendstrafe ein Jugendarrest nach § 16a verhängt wird.</P><P>(2) Das Gericht setzt unter den Voraussetzungen des Absatzes 1 auch die Vollstreckung einer höheren Jugendstrafe, die zwei Jahre nicht übersteigt, zur Bewährung aus, wenn nicht die Vollstreckung im Hinblick auf die Entwicklung des Jugendlichen geboten ist.</P><P>(3) Die Strafaussetzung kann nicht auf einen Teil der Jugendstrafe beschränkt werden. Sie wird durch eine Anrechnung von Untersuchungshaft oder einer anderen Freiheitsentziehung nicht ausgeschlossen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 21 Abs. 1 Satz 1** (Aussetzung der Vollstreckung einer Jugendstrafe von nicht mehr als einem Jahr zur Bewährung, wenn die Prognose gestellt werden kann). Out of scope: § 21 Abs. 1 Satz 2 (Berücksichtigung von Persönlichkeit, Vorleben, Tat, Verhalten nach der Tat, Lebensverhältnissen und Wirkungen der Aussetzung), § 21 Abs. 1 Satz 3 (Aussetzung aufgrund eines neben der Jugendstrafe verhängten Jugendarrests nach § 16a), § 21 Abs. 2 (höhere Jugendstrafe bis zwei Jahre) and § 21 Abs. 3 (Teilbeschränkung und Anrechnung von Untersuchungshaft). The legal consequence of Satz 1 (das Gericht setzt die Vollstreckung der Strafe zur Bewährung aus) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1 Satz 1) | Kind | Role |
|---|---|---|---|
| `verurteilung_jugendstrafe` | „Bei der Verurteilung zu einer Jugendstrafe“ | BOOL | `trigger` |
| `strafe_hoechstens_ein_jahr` | „Jugendstrafe von nicht mehr als einem Jahr“ | BOOL | condition in `holds` |
| `prognose_rechtschaffener_lebenswandel` | „wenn zu erwarten ist, daß der Jugendliche sich schon die Verurteilung zur Warnung dienen lassen und auch ohne die Einwirkung des Strafvollzugs unter der erzieherischen Einwirkung in der Bewährungszeit künftig einen rechtschaffenen Lebenswandel führen wird“ | BOOL | condition in `holds` |

The period „nicht mehr als einem Jahr“ is stated in years, so it is modelled as a BOOL element (`strafe_hoechstens_ein_jahr`), not as an integer. The slice states no euro amount and no day count in Abs. 1 Satz 1, so no integer element is used. The prognosis clause is one statutory fact with several alternative wordings (Warnung, Verhalten ohne Strafvollzug, erzieherische Einwirkung in der Bewährungszeit, künftig rechtschaffener Lebenswandel); it is modelled as one Boolean element and is not split.

## Verdict rule

- **`Silent`:** `verurteilung_jugendstrafe` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `strafe_hoechstens_ein_jahr` and `prognose_rechtschaffener_lebenswandel` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six distinct vectors: Holds, two Silent, and three Negated, including one isolated flip per element from the Holds vector (trigger flip gives Silent, threshold flip and prognosis flip give Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `strafe_hoechstens_ein_jahr` set to false, which gives Negated. The threshold „nicht mehr als einem Jahr“ is the BOOL element itself, so the boundary is the flip of that element.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/staatsanwaltschaft.json` (Vollstreckungsseite) and `seats/verurteilter_jugendlicher.json` (betroffene verurteilte Person) map the same three core fields. The prognosis question on each seat names every alternative of the prognosis clause: die Warnung, das Verhalten ohne Strafvollzug, die erzieherische Einwirkung in der Bewährungszeit and den künftigen rechtschaffenen Lebenswandel.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
