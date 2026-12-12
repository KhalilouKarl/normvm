# TzBfG § 15 — Ende des befristeten Arbeitsvertrages

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tzbfg, § 15, 29609, 30893, 3bea4321d31330fba7a0dea7ee4d70c85c7ce8b70d881c22fa0def8461b35800) -->
```xml-slice
<Content><P>(1) Ein kalendermäßig befristeter Arbeitsvertrag endet mit Ablauf der vereinbarten Zeit.</P><P>(2) Ein zweckbefristeter Arbeitsvertrag endet mit Erreichen des Zwecks, frühestens jedoch zwei Wochen nach Zugang der schriftlichen Unterrichtung des Arbeitnehmers durch den Arbeitgeber über den Zeitpunkt der Zweckerreichung.</P><P>(3) Wird für ein befristetes Arbeitsverhältnis eine Probezeit vereinbart, so muss diese im Verhältnis zu der erwarteten Dauer der Befristung und der Art der Tätigkeit stehen.</P><P>(4) Ein befristetes Arbeitsverhältnis unterliegt nur dann der ordentlichen Kündigung, wenn dies einzelvertraglich oder im anwendbaren Tarifvertrag vereinbart ist.</P><P>(5) Ist das Arbeitsverhältnis für die Lebenszeit einer Person oder für längere Zeit als fünf Jahre eingegangen, so kann es von dem Arbeitnehmer nach Ablauf von fünf Jahren gekündigt werden. Die Kündigungsfrist beträgt sechs Monate.</P><P>(6) Wird das Arbeitsverhältnis nach Ablauf der Zeit, für die es eingegangen ist, oder nach Zweckerreichung mit Wissen des Arbeitgebers fortgesetzt, so gilt es als auf unbestimmte Zeit verlängert, wenn der Arbeitgeber nicht unverzüglich widerspricht oder dem Arbeitnehmer die Zweckerreichung nicht unverzüglich mitteilt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 15 Abs. 2** (zweckbefristeter Arbeitsvertrag: Ende mit Erreichen des Zwecks, frühestens zwei Wochen nach Zugang der schriftlichen Unterrichtung). The other subsections are out of scope: § 15 Abs. 1 (kalendermäßige Befristung), Abs. 3 (Probezeit), Abs. 4 (ordentliche Kündigung), Abs. 5 (Kündigung nach fünf Jahren) and Abs. 6 (Fortsetzung als unbefristetes Arbeitsverhältnis). The legal consequence of Abs. 2 (das Arbeitsverhältnis endet) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 2) | Kind | Role |
|---|---|---|---|
| `zweckbefristeter_vertrag` | „Ein zweckbefristeter Arbeitsvertrag“ | BOOL | `trigger` |
| `zweck_erreicht` | „mit Erreichen des Zwecks“ | BOOL | condition in `holds` |
| `unterrichtung_zugegangen` | „Zugang der schriftlichen Unterrichtung des Arbeitnehmers durch den Arbeitgeber über den Zeitpunkt der Zweckerreichung“ | BOOL | condition in `holds` |
| `zwei_wochen_verstrichen` | „frühestens jedoch zwei Wochen nach Zugang“ | BOOL | condition in `holds` |

Interpretation notes:
- The two-week period is stated in weeks. It is modelled as one Boolean element (`zwei_wochen_verstrichen`), not as an integer, so no number is introduced that the slice does not carry in a day or euro unit.
- „frühestens“ is read as a lower bound on the end: the contract does not end under Abs. 2 before all three conditions hold. The slice does not say what applies when no written notice is given; the conjunction in `holds` takes the notice as a required condition and does not model any other outcome.

## Verdict rule

- **`Silent`:** `zweckbefristeter_vertrag` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `zweck_erreicht`, `unterrichtung_zugegangen` and `zwei_wochen_verstrichen` are all true.
- **`Negated`:** the trigger is true, but at least one of the three conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds eight cases: one Holds (C1), two Negated base cases (C3, C8), one Silent base case (C2), and one isolated flip per element from the Holds vector (C4 trigger gives Silent; C5 purpose, C6 notice and C7 two weeks give Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `zwei_wochen_verstrichen` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/arbeitgeber.json` (Arbeitgeber, Befristung und Unterrichtung) and `seats/arbeitnehmer.json` (Arbeitnehmer, betroffene Person) map the same four core fields. The seats ask about the contract type, the purpose, the written notice and the two-week period from each side.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
