# VwVfG § 51 — Wiederaufgreifen des Verfahrens

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 51, 136781, 138175, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Die Behörde hat auf Antrag des Betroffenen über die Aufhebung oder Änderung eines unanfechtbaren Verwaltungsaktes zu entscheiden, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">sich die dem Verwaltungsakt zugrunde liegende Sach- oder Rechtslage nachträglich zugunsten des Betroffenen geändert hat;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">neue Beweismittel vorliegen, die eine dem Betroffenen günstigere Entscheidung herbeigeführt haben würden;</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">Wiederaufnahmegründe entsprechend § 580 der Zivilprozessordnung gegeben sind.</LA></DD> </DL> </P><P>(2) Der Antrag ist nur zulässig, wenn der Betroffene ohne grobes Verschulden außerstande war, den Grund für das Wiederaufgreifen in dem früheren Verfahren, insbesondere durch Rechtsbehelf, geltend zu machen.</P><P>(3) Der Antrag muss binnen drei Monaten gestellt werden. Die Frist beginnt mit dem Tage, an dem der Betroffene von dem Grund für das Wiederaufgreifen Kenntnis erhalten hat.</P><P>(4) Über den Antrag entscheidet die nach § 3 zuständige Behörde; dies gilt auch dann, wenn der Verwaltungsakt, dessen Aufhebung oder Änderung begehrt wird, von einer anderen Behörde erlassen worden ist.</P><P>(5) Die Vorschriften des § 48 Abs. 1 Satz 1 und des § 49 Abs. 1 bleiben unberührt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 51 Abs. 1** (Aufhebung oder Änderung eines unanfechtbaren Verwaltungsaktes auf Antrag des Betroffenen). Out of scope for this cluster: Abs. 2 (Zulässigkeit bei fehlendem groben Verschulden), Abs. 3 (Dreimonatsfrist), Abs. 4 (Zuständigkeit) and Abs. 5 (Verweis auf § 48 Abs. 1 Satz 1 und § 49 Abs. 1). Their conditions are not modelled here.

| Element id | Statutory words (Abs. 1, verbatim slice) | Kind |
|---|---|---|
| `antrag_des_betroffenen` | „auf Antrag des Betroffenen“ | BOOL (trigger) |
| `unanfechtbarer_va` | „eines unanfechtbaren Verwaltungsaktes“ | BOOL |
| `sach_oder_rechtslage_zugunsten` | Nr. 1: „sich die dem Verwaltungsakt zugrunde liegende Sach- oder Rechtslage nachträglich zugunsten des Betroffenen geändert hat“ | BOOL |
| `neue_beweismittel_guenstiger` | Nr. 2: „neue Beweismittel vorliegen, die eine dem Betroffenen günstigere Entscheidung herbeigeführt haben würden“ | BOOL |
| `wiederaufnahmegrund_580_zpo` | Nr. 3: „Wiederaufnahmegründe entsprechend § 580 der Zivilprozessordnung gegeben sind“ | BOOL |

The consequence „die Behörde hat … zu entscheiden“ is not an element. `Holds` already means that the duty to decide applies.

No element is numeric. Abs. 1 states no amount, day, month or rate, so no integer kind is used.

## Verdict rule

- **`Silent`:** `antrag_des_betroffenen` is false. Without an application, § 51 is not engaged (trigger).
- **`Holds`:** the application is made, the act is unanfechtbar, and at least one of Nr. 1 to Nr. 3 holds.
- **`Negated`:** the application is made but `unanfechtbarer_va` is false, or none of Nr. 1 to Nr. 3 holds.

The list Nr. 1 to Nr. 3 is read as alternatives (`any`). The slice itself carries no explicit „oder“ between the items. This reading is recorded under open points below.

## Verified witnesses

`core.lean`: `silent_witness`, `negated_witness`, `holds_witness`, `boundary_witness` (Nr. 1 added to an application without grounds flips Negated to Holds), `trigger_boundary_witness` (removing the application flips Holds to Silent), `holds_requires_each_element`, `silent_requires_no_application`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

`seats/antragsteller.json` (affected person, applicant) and `seats/behoerde.json` (deciding authority). Both map all five element ids. Each statutory alternative (Nr. 1, Nr. 2, Nr. 3) has its own question in both seats.

## Open points

- The reading of Nr. 1 to Nr. 3 as alternatives is an interpretation of the list form (see verdict rule).
- The three Holds bases in `tests/mirror_cases.json` cannot be combined with one isolated Negated case per alternative without repeating an input vector. Flipping any one of Nr. 1 to Nr. 3 from its Holds base gives the same input vector, `(true, true, false, false, false)`. That vector appears once (`VWVFG51-C5`).
- The trigger is `antrag_des_betroffenen`. An alternative would be to take `unanfechtbarer_va` as trigger. That choice is a modelling decision of this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
