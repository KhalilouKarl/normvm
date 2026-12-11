# BetrVG § 19 — Wahlanfechtung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 19, 41442, 42608, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>(1) Die Wahl kann beim Arbeitsgericht angefochten werden, wenn gegen wesentliche Vorschriften über das Wahlrecht, die Wählbarkeit oder das Wahlverfahren verstoßen worden ist und eine Berichtigung nicht erfolgt ist, es sei denn, dass durch den Verstoß das Wahlergebnis nicht geändert oder beeinflusst werden konnte.</P><P>(2) Zur Anfechtung berechtigt sind mindestens drei Wahlberechtigte, eine im Betrieb vertretene Gewerkschaft oder der Arbeitgeber. Die Wahlanfechtung ist nur binnen einer Frist von zwei Wochen, vom Tage der Bekanntgabe des Wahlergebnisses an gerechnet, zulässig.</P><P>(3) Die Anfechtung durch die Wahlberechtigten ist ausgeschlossen, soweit sie darauf gestützt wird, dass die Wählerliste unrichtig ist, wenn nicht zuvor aus demselben Grund ordnungsgemäß Einspruch gegen die Richtigkeit der Wählerliste eingelegt wurde. Dies gilt nicht, wenn die anfechtenden Wahlberechtigten an der Einlegung eines Einspruchs gehindert waren. Die Anfechtung durch den Arbeitgeber ist ausgeschlossen, soweit sie darauf gestützt wird, dass die Wählerliste unrichtig ist und wenn diese Unrichtigkeit auf seinen Angaben beruht.</P></Content>
```

## Modelled subsection

Modelled: § 19 Abs. 1 (Anfechtung der Wahl beim Arbeitsgericht). Out of scope: § 19 Abs. 2 (Anfechtungsberechtigte, Zwei-Wochen-Frist) and § 19 Abs. 3 (Ausschluss der Anfechtung wegen unrichtiger Wählerliste).

## Tatbestand → elements

| Element id | Statutory words (Abs. 1 slice) | Kind | Role |
|---|---|---|---|
| `wesentlicher_verstoss` | "wenn gegen wesentliche Vorschriften über das Wahlrecht, die Wählbarkeit oder das Wahlverfahren verstoßen worden ist" | BOOL | trigger (E1) |
| `keine_berichtigung` | "eine Berichtigung nicht erfolgt ist" | BOOL | condition (E2) |
| `ergebnis_beeinflussbar` | "es sei denn, dass durch den Verstoß das Wahlergebnis nicht geändert oder beeinflusst werden konnte" (element is the negation of this exception) | BOOL | condition (E3) |

The consequence "kann beim Arbeitsgericht angefochten werden" is not an element. `Holds` means the consequence applies under the modelled conditions.

Abs. 1 contains no numeric threshold, so no integer element is used.

## Verdict rule

- `Silent`: `wesentlicher_verstoss` is false. § 19 Abs. 1 is not engaged.
- `Holds`: `wesentlicher_verstoss`, `keine_berichtigung` and `ergebnis_beeinflussbar` all hold.
- `Negated`: the trigger holds, but at least one of E2 or E3 fails.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no violation.
- `negated_witness`: violation corrected before the contest.
- `holds_witness`: uncorrected violation that could affect the result.
- `boundary_witness`: 3 of 3 conditions (Holds) versus 2 of 3 (Negated) by flipping only `ergebnis_beeinflussbar`.
- `holds_requires_all_elements` and `silent_requires_no_violation` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/anfechtender.json` (contesting side) and `seats/wahlvorstand.json` (election side). Both map the three core fields. Seat questions cover every alternative in E1 (Wahlrecht, Wählbarkeit, Wahlverfahren).

## Scope limits

- Only Abs. 1 is modelled. Abs. 2 and Abs. 3 are out of scope.
- The phrase "wesentliche Vorschriften" and the reach of "beeinflusst werden konnte" are left as Boolean inputs. The cluster does not decide them.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
