# SGG § 66 — Belehrung und Einlegung eines Rechtsbehelfs

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 66, 94412, 95201, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Die Frist für ein Rechtsmittel oder einen anderen Rechtsbehelf beginnt nur dann zu laufen, wenn der Beteiligte über den Rechtsbehelf, die Verwaltungsstelle oder das Gericht, bei denen der Rechtsbehelf anzubringen ist, den Sitz und die einzuhaltende Frist schriftlich oder elektronisch belehrt worden ist.</P><P>(2) Ist die Belehrung unterblieben oder unrichtig erteilt, so ist die Einlegung des Rechtsbehelfs nur innerhalb eines Jahres seit Zustellung, Eröffnung oder Verkündung zulässig, außer wenn die Einlegung vor Ablauf der Jahresfrist infolge höherer Gewalt unmöglich war oder eine schriftliche oder elektronische Belehrung dahin erfolgt ist, daß ein Rechtsbehelf nicht gegeben sei. § 67 Abs. 2 gilt für den Fall höherer Gewalt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 66 Abs. 2 Satz 1** (Einlegung eines Rechtsbehelfs nach unterbliebener oder unrichtiger Belehrung, zeitliche Begrenzung auf ein Jahr mit Ausnahmen). Out of scope: § 66 Abs. 1 (Beginn des Fristlaufs bei ordnungsgemäßer Belehrung), the second sentence of Abs. 2 (§ 67 Abs. 2 gilt für höhere Gewalt entsprechend, a cross-reference that is not modelled here).

The legal consequence of Abs. 2 (die Einlegung ist nur innerhalb eines Jahres zulässig) is not an element. `Holds` means that the combination required by the text is met, not that any individual consequence is stated as an input.

| Element id | Words of the slice (Abs. 2 Satz 1) | Kind | Role |
|---|---|---|---|
| `belehrung_fehlerhaft` | „Ist die Belehrung unterblieben oder unrichtig erteilt“ | BOOL | `trigger` |
| `einlegung_innerhalb_jahresfrist` | „nur innerhalb eines Jahres seit Zustellung, Eröffnung oder Verkündung zulässig“ | BOOL | alternative in `holds` (Abs. 2 Satz 1, Grundregel) |
| `hoehere_gewalt_unmoeglich` | „außer wenn die Einlegung vor Ablauf der Jahresfrist infolge höherer Gewalt unmöglich war“ | BOOL | alternative in `holds` (Ausnahme) |
| `belehrung_kein_rechtsbehelf` | „eine schriftliche oder elektronische Belehrung dahin erfolgt ist, daß ein Rechtsbehelf nicht gegeben sei“ | BOOL | alternative in `holds` (Ausnahme) |

The period of one year is not modelled as an integer. The slice states it in years, so it is a single Boolean element (`einlegung_innerhalb_jahresfrist`, „innerhalb eines Jahres“).

## Verdict rule

- **`Silent`:** `belehrung_fehlerhaft` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and at least one of `einlegung_innerhalb_jahresfrist`, `hoehere_gewalt_unmoeglich` or `belehrung_kein_rechtsbehelf` is true.
- **`Negated`:** the trigger is true, and none of the three alternatives is true.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds eight cases: three Holds (one per alternative), three Silent boundary cases (trigger flipped from each Holds vector), one Negated case (the flip of the one-year element and of each exception from their Holds vectors, which produce the same input), and one Silent base case.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `einlegung_innerhalb_jahresfrist` set to false, which gives Negated.
- `holds_requires_trigger_and_alternative`: a general lemma that Holds forces the trigger and at least one alternative.

`export.lean`: restated verdict with `export_holds_witness`, `export_holds_exception_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/rechtsbehelfsfuehrer.json` (Beteiligter, der den Rechtsbehelf einlegt) and `seats/belehrende_stelle.json` (Verwaltungsstelle oder Gericht, die oder das belehrt) map the same four core fields. The trigger question on each seat names both alternatives „unterblieben“ and „unrichtig“. The one-year question names „Zustellung, Eröffnung oder Verkündung“. The exception questions name „höhere Gewalt“ and the written or electronic Belehrung „dahin, daß ein Rechtsbehelf nicht gegeben sei“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
