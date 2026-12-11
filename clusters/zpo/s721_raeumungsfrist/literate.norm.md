# ZPO § 721 — Räumungsfrist

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 721, 771160, 773628, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Wird auf Räumung von Wohnraum erkannt, so kann das Gericht auf Antrag oder von Amts wegen dem Schuldner eine den Umständen nach angemessene Räumungsfrist gewähren. Der Antrag ist vor dem Schluss der mündlichen Verhandlung zu stellen, auf die das Urteil ergeht. Ist der Antrag bei der Entscheidung übergangen, so gilt § 321; bis zur Entscheidung kann das Gericht auf Antrag die Zwangsvollstreckung wegen des Räumungsanspruchs einstweilen einstellen.</P><P>(2) Ist auf künftige Räumung erkannt und über eine Räumungsfrist noch nicht entschieden, so kann dem Schuldner eine den Umständen nach angemessene Räumungsfrist gewährt werden, wenn er spätestens zwei Wochen vor dem Tag, an dem nach dem Urteil zu räumen ist, einen Antrag stellt. §§ 233 bis 238 gelten sinngemäß.</P><P>(3) Die Räumungsfrist kann auf Antrag verlängert oder verkürzt werden. Der Antrag auf Verlängerung ist spätestens zwei Wochen vor Ablauf der Räumungsfrist zu stellen. §§ 233 bis 238 gelten sinngemäß.</P><P>(4) Über Anträge nach den Absätzen 2 oder 3 entscheidet das Gericht erster Instanz, solange die Sache in der Berufungsinstanz anhängig ist, das Berufungsgericht. Die Entscheidung ergeht durch Beschluss. Vor der Entscheidung ist der Gegner zu hören. Das Gericht ist befugt, die im § 732 Abs. 2 bezeichneten Anordnungen zu erlassen.</P><P>(5) Die Räumungsfrist darf insgesamt nicht mehr als ein Jahr betragen. Die Jahresfrist rechnet vom Tage der Rechtskraft des Urteils oder, wenn nach einem Urteil auf künftige Räumung an einem späteren Tage zu räumen ist, von diesem Tage an.</P><P>(6) Die sofortige Beschwerde findet statt <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">gegen Urteile, durch die auf Räumung von Wohnraum erkannt ist, wenn sich das Rechtsmittel lediglich gegen die Versagung, Gewährung oder Bemessung einer Räumungsfrist richtet;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">gegen Beschlüsse über Anträge nach den Absätzen 2 oder 3.</LA></DD> </DL> </P><P>(7) Die Absätze 1 bis 6 gelten nicht für Mietverhältnisse über Wohnraum im Sinne des § 549 Abs. 2 Nr. 3 sowie in den Fällen des § 575 des Bürgerlichen Gesetzbuchs. Endet ein Mietverhältnis im Sinne des § 575 des Bürgerlichen Gesetzbuchs durch außerordentliche Kündigung, kann eine Räumungsfrist höchstens bis zum vertraglich bestimmten Zeitpunkt der Beendigung gewährt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 721 Abs. 1** (Räumungsfrist bei Räumung von Wohnraum). Sentence 1 carries the trigger and the discretionary standard. Sentence 2 carries the timing of the application. The other subsections are out of scope: Abs. 2 and 3 (künftige Räumung, Verlängerung und Verkürzung with two-week deadlines), Abs. 4 (competent court), Abs. 5 (one-year limit), Abs. 6 (sofortige Beschwerde) and Abs. 7 (exclusions). Sentence 3 (Fortgang bei übergangenem Antrag, § 321) is a cross-reference and is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `housing_eviction_ordered` (trigger) | BOOL | `Wird auf Räumung von Wohnraum erkannt` | `housingEvictionOrdered` |
| `antrag_or_amtswegen` | BOOL | `auf Antrag oder von Amts wegen` together with `Der Antrag ist vor dem Schluss der mündlichen Verhandlung zu stellen` | `antragOrAmtswegen` |
| `reasonable_under_circumstances` | BOOL | `den Umständen nach angemessene Räumungsfrist` | `reasonableUnderCircumstances` |

No element is an integer: the modelled sentences state no day, euro or rate value. The consequence (`kann ... gewähren`, `dem Schuldner eine ... Räumungsfrist`) is not an input element. `Holds` means that the conditions of Abs. 1 are met and the court may grant the grace period.

`antrag_or_amtswegen` combines the two routes of sentence 1 (application or ex officio) with the timing rule of sentence 2 (application before the close of the oral hearing). It is `true` when the grace period is open to the court on one of these routes.

## Verdict rule

- **`Holds`:** the trigger holds, `antrag_or_amtswegen` holds and `reasonable_under_circumstances` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the route is not open (no timely application and no ex officio consideration), or the grace period is not reasonable under the circumstances.
- **`Silent`:** the trigger fails. No eviction from residential housing is ordered, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS721`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same judgment with both routes and the reasonableness condition met, `Holds`, versus the same judgment without the timely application and without ex officio consideration, `Negated`. Only `antrag_or_amtswegen` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_housing_eviction`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/raeumungsklaeger.json` (Räumungskläger) and `seats/schuldner.json` (Schuldner). Each seat asks about every alternative of `antrag_or_amtswegen` (application before the close of the oral hearing, and ex officio consideration). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (route not open, and not reasonable), `Silent` (no trigger), an all-false `Silent` vector, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, the weighing that leads to the assessment `den Umständen nach angemessen`, the length of the grace period, or the other subsections. The reasonableness element is a standard for the court's assessment and is entered as a Boolean result, not computed.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
