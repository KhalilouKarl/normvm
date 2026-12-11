# PatG § 139 — Unterlassungsanspruch bei Patentverletzung (Abs. 1)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(patg, § 139, 203877, 205525, c6503f7fea18b652a582c7426a2e6b6d9855e71f9dff07307ec9cb33e5222bae) -->
```xml-slice
<Content><P>(1) Wer entgegen den §§ 9 bis 13 eine patentierte Erfindung benutzt, kann von dem Verletzten bei Wiederholungsgefahr auf Unterlassung in Anspruch genommen werden. Der Anspruch besteht auch dann, wenn eine Zuwiderhandlung erstmalig droht. Der Anspruch ist ausgeschlossen, soweit die Inanspruchnahme aufgrund der besonderen Umstände des Einzelfalls und der Gebote von Treu und Glauben für den Verletzer oder Dritte zu einer unverhältnismäßigen, durch das Ausschließlichkeitsrecht nicht gerechtfertigten Härte führen würde. In diesem Fall ist dem Verletzten ein angemessener Ausgleich in Geld zu gewähren. Der Schadensersatzanspruch nach Absatz 2 bleibt hiervon unberührt.</P><P>(2) Wer die Handlung vorsätzlich oder fahrlässig vornimmt, ist dem Verletzten zum Ersatz des daraus entstehenden Schadens verpflichtet. Bei der Bemessung des Schadensersatzes kann auch der Gewinn, den der Verletzer durch die Verletzung des Rechts erzielt hat, berücksichtigt werden. Der Schadensersatzanspruch kann auch auf der Grundlage des Betrages berechnet werden, den der Verletzer als angemessene Vergütung hätte entrichten müssen, wenn er die Erlaubnis zur Benutzung der Erfindung eingeholt hätte.</P><P>(3) Ist Gegenstand des Patents ein Verfahren zur Herstellung eines neuen Erzeugnisses, so gilt bis zum Beweis des Gegenteils das gleiche Erzeugnis, das von einem anderen hergestellt worden ist, als nach dem patentierten Verfahren hergestellt. Bei der Erhebung des Beweises des Gegenteils sind die berechtigten Interessen des Beklagten an der Wahrung seiner Herstellungs- und Betriebsgeheimnisse zu berücksichtigen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 139 Abs. 1 Satz 1 bis 3** (Unterlassungsanspruch). The other subsections are out of scope: Abs. 1 Satz 4 (Ausgleich in Geld), Abs. 2 (Schadensersatz) and Abs. 3 (Beweis bei Herstellungsverfahren) are not modelled.

| Element id | Kind | Words of the slice | Scope |
|---|---|---|---|
| `patent_use_in_scope` (trigger) | BOOL | „Wer entgegen den §§ 9 bis 13 eine patentierte Erfindung benutzt“ (Satz 1) | engages the norm; `false` gives Silent |
| `claimant_is_injured_party` | BOOL | „von dem Verletzten“ (Satz 1) | the claim is asserted by the injured party |
| `repetition_or_first_threat` | BOOL | „bei Wiederholungsgefahr“ (Satz 1) or „wenn eine Zuwiderhandlung erstmalig droht“ (Satz 2) | one element covering both alternatives |
| `hardship_disproportionate` | BOOL | „zu einer unverhältnismäßigen, durch das Ausschließlichkeitsrecht nicht gerechtfertigten Härte führen würde“ (Satz 3) | condition for the exclusion; enters `holds` negated |

No integer elements: the modelled slice states no numbers, so no thresholds are used.

## Verdict rule

- `trigger`: `patent_use_in_scope`. When it is false the verdict is **Silent**.
- `holds`: `all` of `patent_use_in_scope`, `claimant_is_injured_party`, `repetition_or_first_threat`, and `not` `hardship_disproportionate`.
- Otherwise the verdict is **Negated**.

`Holds` means that the conditions of the modelled Abs. 1 Satz 1 to 3 are met in the case described. It is not a finding on whether any claim is pursued or granted.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `holds_witness`: all conditions met (`Holds`).
- `negated_witness`: no repetition risk and no first threat (`Negated`).
- `silent_witness`: trigger absent (`Silent`).
- `boundary_witness`: two cases that differ only in `hardship_disproportionate`; the verdict flips from `Holds` to `Negated`.
- `holds_requires_each_element` and `silent_requires_no_use` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven cases: one `Holds`, two `Silent` (one of them the trigger flip), and four `Negated` (one per isolated flip of a non-trigger element, plus one combined case).

## Seats

`seats/klaeger.json` (claimant) and `seats/beklagter.json` (defendant) map the four core fields. The seat question for `repetition_or_first_threat` covers both statutory alternatives (Wiederholungsgefahr and erstmalige Drohung).

## Scope and simplifications

- Satz 3 says the claim is excluded „soweit“ (to the extent) enforcement would be disproportionate. The model takes this as one boolean condition and does not model partial exclusion.
- Satz 4 (monetary compensation for the injured party under the hardship clause) and Satz 5 (the reservation for the Absatz 2 claim) are not modelled.
- The conditions „Wiederholungsgefahr“ and „Zuwiderhandlung erstmalig droht“ are taken as Boolean inputs; the model does not decide when they hold.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
