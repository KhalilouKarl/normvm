# AÜG § 10 — Rechtsfolgen bei Unwirksamkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(a_g, § 10, 34533, 36597, 89dc7314f6d26c4dd94cce30586aff26583d5c78cf1067760549408a4dc11a23) -->
```xml-slice
<Content><P>(1) Ist der Vertrag zwischen einem Verleiher und einem Leiharbeitnehmer nach § 9 unwirksam, so gilt ein Arbeitsverhältnis zwischen Entleiher und Leiharbeitnehmer zu dem zwischen dem Entleiher und dem Verleiher für den Beginn der Tätigkeit vorgesehenen Zeitpunkt als zustande gekommen; tritt die Unwirksamkeit erst nach Aufnahme der Tätigkeit beim Entleiher ein, so gilt das Arbeitsverhältnis zwischen Entleiher und Leiharbeitnehmer mit dem Eintritt der Unwirksamkeit als zustande gekommen. Das Arbeitsverhältnis nach Satz 1 gilt als befristet, wenn die Tätigkeit des Leiharbeitnehmers bei dem Entleiher nur befristet vorgesehen war und ein die Befristung des Arbeitsverhältnisses sachlich rechtfertigender Grund vorliegt. Für das Arbeitsverhältnis nach Satz 1 gilt die zwischen dem Verleiher und dem Entleiher vorgesehene Arbeitszeit als vereinbart. Im übrigen bestimmen sich Inhalt und Dauer dieses Arbeitsverhältnisses nach den für den Betrieb des Entleihers geltenden Vorschriften und sonstigen Regelungen; sind solche nicht vorhanden, gelten diejenigen vergleichbarer Betriebe. Der Leiharbeitnehmer hat gegen den Entleiher mindestens Anspruch auf das mit dem Verleiher vereinbarte Arbeitsentgelt.</P><P>(2) Der Leiharbeitnehmer kann im Fall der Unwirksamkeit seines Vertrags mit dem Verleiher nach § 9 von diesem Ersatz des Schadens verlangen, den er dadurch erleidet, daß er auf die Gültigkeit des Vertrags vertraut. Die Ersatzpflicht tritt nicht ein, wenn der Leiharbeitnehmer den Grund der Unwirksamkeit kannte.</P><P>(3) Zahlt der Verleiher das vereinbarte Arbeitsentgelt oder Teile des Arbeitsentgelts an den Leiharbeitnehmer, obwohl der Vertrag nach § 9 unwirksam ist, so hat er auch sonstige Teile des Arbeitsentgelts, die bei einem wirksamen Arbeitsvertrag für den Leiharbeitnehmer an einen anderen zu zahlen wären, an den anderen zu zahlen. Hinsichtlich dieser Zahlungspflicht gilt der Verleiher neben dem Entleiher als Arbeitgeber; beide haften insoweit als Gesamtschuldner.</P><P>(4) und (5) weggefallen</P></Content>
```

## Modelled subsection

This cluster models **§ 10 Abs. 2 Satz 1 und 2** (Schadensersatz des Leiharbeitnehmers bei Unwirksamkeit des Vertrags nach § 9). Abs. 1 (Arbeitsverhältnis zum Entleiher), Abs. 3 (Gesamtschuld bei Entgeltzahlung) and the weggefallenen Absätze 4 und 5 are out of scope and are not decided here.

## Tatbestand → elements

| Element | Statutory words (verbatim slice) | Role |
|---|---|---|
| `contract_invalid` | Im Fall der Unwirksamkeit seines Vertrags mit dem Verleiher nach § 9 | trigger (Satz 1) |
| `reliance_damage` | den er dadurch erleidet, daß er auf die Gültigkeit des Vertrags vertraut | condition (Satz 1) |
| `knew_ground` | Die Ersatzpflicht tritt nicht ein, wenn der Leiharbeitnehmer den Grund der Unwirksamkeit kannte | exclusion, entered as `not` (Satz 2) |

Three BOOL elements, no integer elements: the slice states no numeric threshold for this subsection.

## Verdict rule

- `Silent`: `contract_invalid` is false. § 10 Abs. 2 is not engaged.
- `Holds`: `contract_invalid` is true, `reliance_damage` is true and `knew_ground` is false (`all` of the three, with `not` on `knew_ground`).
- `Negated`: `contract_invalid` is true and the combination above is not met (either no reliance damage, or the worker knew the ground, or both).

The legal consequence (the claim for damages) is not an element. `Holds` means that the consequence applies.

## Witnesses

`core.lean` (namespace `NormVM.Clusters.AGS10`, imports `NormVM.DeonticCore`):
- `silent_witness`: no invalidity, all other facts false.
- `negated_witness`: invalidity and reliance damage, but the worker knew the ground.
- `holds_witness`: invalidity, reliance damage, worker did not know the ground.
- `boundary_witness`: the `Holds` vector and the `Negated` vector differ in `knew_ground` only, with different verdicts.
- `holds_requires_all_elements` and `silent_requires_no_trigger` as general lemmas.

`export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and tests

Two seats project onto the same three core fields: `seats/leiharbeitnehmer.json` (worker, claimant) and `seats/verleiher.json` (lender, the party against whom the claim lies). `tests/mirror_cases.json` holds six distinct input vectors: `Holds`, the three isolated single-element flips of the `Holds` vector (one per element), and two further vectors (`Silent` with all elements false, and `Negated` with reliance damage absent and the ground known).

## Scope limits

- Only the three conditions of Abs. 2 Satz 1 and 2 are inputs. The amount of damage is not modelled: the slice states no number and no measure of damage.
- The contractual terms and the content of Abs. 1 are context only and are not inputs.
- Whether a given fact pattern meets a condition (for example what counts as "Kenntnis") is not decided by this cluster; it is taken as a Boolean input.

## Official statutory text notice

Quoted words above are copied byte-exact from the pinned slice in the `@ref` block.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
