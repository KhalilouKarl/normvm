# ZPO § 571 — Begründung, Präklusion, Ausnahmen vom Anwaltszwang

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 571, 680874, 681880, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Die Beschwerde soll begründet werden.</P><P>(2) Die Beschwerde kann auf neue Angriffs- und Verteidigungsmittel gestützt werden. Sie kann nicht darauf gestützt werden, dass das Gericht des ersten Rechtszuges seine Zuständigkeit zu Unrecht angenommen hat.</P><P>(3) Der Vorsitzende oder das Beschwerdegericht kann für das Vorbringen von Angriffs- und Verteidigungsmitteln eine Frist setzen. Werden Angriffs- und Verteidigungsmittel nicht innerhalb der Frist vorgebracht, so sind sie nur zuzulassen, wenn nach der freien Überzeugung des Gerichts ihre Zulassung die Erledigung des Verfahrens nicht verzögern würde oder wenn die Partei die Verspätung genügend entschuldigt. Der Entschuldigungsgrund ist auf Verlangen des Gerichts glaubhaft zu machen.</P><P>(4) Ordnet das Gericht eine schriftliche Erklärung an, so kann diese zu Protokoll der Geschäftsstelle abgegeben werden, wenn die Beschwerde zu Protokoll der Geschäftsstelle eingelegt werden darf (§ 569 Abs. 3).</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 571 Abs. 3 Satz 2** (Zulassung verspäteter Angriffs- und Verteidigungsmittel in der Beschwerde). The rule applies when the means were not raised within the deadline set under Satz 1; the admission conditions are the two alternatives joined by `oder` in Satz 2 (`wenn nach der freien Überzeugung des Gerichts ihre Zulassung die Erledigung des Verfahrens nicht verzögern würde oder wenn die Partei die Verspätung genügend entschuldigt`).

Out of scope: Abs. 1 (Begründung soll), Abs. 2 (neue Angriffs- und Verteidigungsmittel and the exclusion of Zuständigkeitsrügen), Abs. 3 Satz 1 (the power to set a Frist, which is presupposed by the trigger and not modelled as an element), Abs. 3 Satz 3 (Glaubhaftmachung of the Entschuldigungsgrund on request, a procedural step), and Abs. 4.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `not_raised_within_deadline` (trigger) | BOOL | `Werden Angriffs- und Verteidigungsmittel nicht innerhalb der Frist vorgebracht` | `notRaisedWithinDeadline` |
| `admission_would_not_delay` | BOOL | `nach der freien Überzeugung des Gerichts ihre Zulassung die Erledigung des Verfahrens nicht verzögern würde` | `admissionWouldNotDelay` |
| `delay_sufficiently_excused` | BOOL | `die Partei die Verspätung genügend entschuldigt` | `delaySufficientlyExcused` |

No element is an integer: the slice states no day count, amount or rate for this sentence. The consequence (`nur zuzulassen`) is not an input element; `Holds` means that the admission condition of Satz 2 is met. The trigger element is the late-submission fact; it is not a consequence.

## Verdict rule

- **`Holds`:** the trigger holds and at least one admission alternative holds (`holds` = `all` of the trigger and `any` of `admission_would_not_delay` and `delay_sufficiently_excused`).
- **`Negated`:** the trigger holds and neither admission alternative holds.
- **`Silent`:** the trigger fails. The means were raised within the deadline, so Abs. 3 Satz 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS571`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsHolds` (late, admission would not delay, no excuse) gives `Holds`; `factsNegated` (late, neither alternative) gives `Negated`. Only `admissionWouldNotDelay` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one admission alternative.
- `silent_requires_timely`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/beschwerdefuehrer.json` (Beschwerdeführer) and `seats/beschwerdegegner.json` (Beschwerdegegner). Each seat question covers both admission alternatives and the excuse alternative.

`tests/mirror_cases.json` holds six cases: `Holds` with the first alternative only, `Holds` with the excuse only, `Holds` with both, `Negated` with neither alternative (this vector is also the boundary for flipping either alternative off from a `Holds` case), and `Silent` for the trigger flip from a `Holds` case and for all elements false.

## Scope and limits

The verdict only states whether the admission condition of Abs. 3 Satz 2 is met on the input facts. It does not model how the free judgment of the court is formed, how the Frist is set, how the Entschuldigungsgrund is made credible, or the procedural consequences of an admission or a refusal.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
