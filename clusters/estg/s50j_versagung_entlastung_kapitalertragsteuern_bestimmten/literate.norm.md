# EStG § 50j — Versagung der Entlastung von Kapitalertragsteuern in bestimmten Fällen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 50j, 1155380, 1159281, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Ein Gläubiger von Kapitalerträgen im Sinne des § 43 Absatz 1 Satz 1 Nummer 1a, die nach einem Abkommen zur Vermeidung der Doppelbesteuerung nicht oder nur nach einem Steuersatz unterhalb des Steuersatzes des § 43a Absatz 1 Satz 1 Nummer 1 besteuert werden, hat ungeachtet dieses Abkommens nur dann Anspruch auf völlige oder teilweise Entlastung nach § 50c Absatz 3, wenn er <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">während der Mindesthaltedauer nach Absatz 2 hinsichtlich der diesen Kapitalerträgen zugrunde liegenden Anteile oder Genussscheine ununterbrochen wirtschaftlicher Eigentümer ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">während der Mindesthaltedauer nach Absatz 2 ununterbrochen das Mindestwertänderungsrisiko nach Absatz 3 trägt und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">nicht verpflichtet ist, die Kapitalerträge im Sinne des § 43 Absatz 1 Satz 1 Nummer 1a ganz oder überwiegend, unmittelbar oder mittelbar anderen Personen zu vergüten.</LA></DD></DL><SUP class="Rec">2</SUP>Satz 1 gilt entsprechend für Anteile oder Genussscheine, die zu inländischen Kapitalerträgen im Sinne des § 43 Absatz 3 Satz 1 führen und einer Wertpapiersammelbank im Ausland zur Verwahrung anvertraut sind.</P><P>(2) <SUP class="Rec">1</SUP>Die Mindesthaltedauer umfasst 45 Tage und muss innerhalb eines Zeitraums von 45 Tagen vor und 45 Tagen nach der Fälligkeit der Kapitalerträge erreicht werden. <SUP class="Rec">2</SUP>Bei Anschaffungen und Veräußerungen ist zu unterstellen, dass die zuerst angeschafften Anteile oder Genussscheine zuerst veräußert wurden.</P><P>(3) <SUP class="Rec">1</SUP>Der Gläubiger der Kapitalerträge muss unter Berücksichtigung von gegenläufigen Ansprüchen und Ansprüchen nahe stehender Personen das Risiko aus einem sinkenden Wert der Anteile oder Genussscheine im Umfang von mindestens 70 Prozent tragen (Mindestwertänderungsrisiko). <SUP class="Rec">2</SUP>Kein hinreichendes Mindestwertänderungsrisiko liegt insbesondere dann vor, wenn der Gläubiger der Kapitalerträge oder eine ihm nahe stehende Person Kurssicherungsgeschäfte abgeschlossen hat, die das Wertänderungsrisiko der Anteile oder Genussscheine unmittelbar oder mittelbar um mehr als 30 Prozent mindern.</P><P>(4) <SUP class="Rec">1</SUP>Die Absätze 1 bis 3 sind nur anzuwenden, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Steuer auf die dem Antrag zu Grunde liegenden Kapitalerträge nach einem Abkommen zur Vermeidung der Doppelbesteuerung 15 Prozent des Bruttobetrags der Kapitalerträge im Sinne des § 43 Absatz 1 Satz 1 Nummer 1a und des Absatzes 1 Satz 2 unterschreitet und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">es sich nicht um Kapitalerträge handelt, die einer beschränkt steuerpflichtigen Kapitalgesellschaft, die am Nennkapital einer unbeschränkt steuerpflichtigen Kapitalgesellschaft im Sinne des § 1 Absatz 1 Nummer 1 des Körperschaftsteuergesetzes zu mindestens einem Zehntel unmittelbar beteiligt ist und im Staat ihrer Ansässigkeit den Steuern vom Einkommen oder Gewinn unterliegt, ohne davon befreit zu sein, von der unbeschränkt steuerpflichtigen Kapitalgesellschaft zufließen.</LA></DD></DL><SUP class="Rec">2</SUP>Die Absätze 1 bis 3 sind nicht anzuwenden, wenn der Gläubiger der Kapitalerträge im Sinne des § 43 Absatz 1 Satz 1 Nummer 1a und des Absatzes 1 Satz 2 bei Zufluss seit mindestens einem Jahr ununterbrochen wirtschaftlicher Eigentümer der Aktien oder Genussscheine ist; Absatz 2 Satz 2 gilt entsprechend.</P><P>(5) Bestimmungen eines Abkommens zur Vermeidung der Doppelbesteuerung, § 42 der Abgabenordnung und andere steuerliche Vorschriften bleiben unberührt, soweit sie jeweils die Entlastung in einem weitergehenden Umfang einschränken.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 50j Abs. 1 Satz 1** (the rule that a creditor whose capital income is taxed under a tax treaty at no rate or at a rate below § 43a Abs. 1 Satz 1 Nr. 1 has a claim to relief under § 50c Abs. 3 only if three conditions hold). The consequence (`hat … nur dann Anspruch auf völlige oder teilweise Entlastung`) is not an input element. `Holds` means the conditions of Satz 1 are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `treaty_below_domestic_rate` (trigger) | BOOL | `nach einem Abkommen zur Vermeidung der Doppelbesteuerung nicht oder nur nach einem Steuersatz unterhalb des Steuersatzes des § 43a Absatz 1 Satz 1 Nummer 1 besteuert werden` | `treatyBelowDomesticRate` |
| `continuous_beneficial_owner` | BOOL | `während der Mindesthaltedauer nach Absatz 2 hinsichtlich der diesen Kapitalerträgen zugrunde liegenden Anteile oder Genussscheine ununterbrochen wirtschaftlicher Eigentümer ist` (Nr. 1) | `continuousBeneficialOwner` |
| `continuous_min_value_risk` | BOOL | `während der Mindesthaltedauer nach Absatz 2 ununterbrochen das Mindestwertänderungsrisiko nach Absatz 3 trägt` (Nr. 2) | `continuousMinValueRisk` |
| `not_obliged_to_pass_on` | BOOL | `nicht verpflichtet ist, die Kapitalerträge … ganz oder überwiegend, unmittelbar oder mittelbar anderen Personen zu vergüten` (Nr. 3) | `notObligedToPassOn` |

Design notes:

- The trigger covers both statutory alternatives (`nicht` and `nur nach einem Steuersatz unterhalb`) in one BOOL element. The rule is engaged when the treaty taxation is at no rate or at a reduced rate, whichever applies.
- Nr. 1 and Nr. 2 share the time window `während der Mindesthaltedauer nach Absatz 2`. They are kept as two elements because they state two different facts (ownership and bearing the value-change risk). The window itself is not a separate element.
- No element is an integer. The text of Abs. 1 states no amount, count or period. The 45-day Mindesthaltedauer and the 70 percent threshold in Abs. 2 and Abs. 3 are not modelled as thresholds; Nr. 1 and Nr. 2 refer to them as BOOL facts. This is a deliberate scope choice (see Scope limits).
- Nr. 3 is modelled positively (`nicht verpflichtet`), so `Holds` requires `not_obliged_to_pass_on = true`.

## Verdict rule

- **`Holds`:** `treaty_below_domestic_rate`, `continuous_beneficial_owner`, `continuous_min_value_risk` and `not_obliged_to_pass_on` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of Nr. 1 to Nr. 3 fails. Example: `factsMultiFail`, and the Nr. 3 flip `factsPassOn`.
- **`Silent`:** the trigger fails. The treaty does not reduce the tax below the rate of § 43a, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS50j`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same creditor with all conditions met, `Holds`, versus the same creditor where only Nr. 3 fails, `Negated`. Only `not_obliged_to_pass_on` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and every one of Nr. 1 to Nr. 3.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/glaeubiger.json` (Gläubiger der Kapitalerträge) and `seats/finanzbehoerde.json` (Finanzbehörde). Each seat asks about every statutory alternative of its element (for the trigger: `nicht` and `nur nach einem Steuersatz unterhalb`; for Nr. 3: `ganz oder überwiegend, unmittelbar oder mittelbar`).

`tests/mirror_cases.json` holds seven cases with distinct input vectors: `Holds` (C1), `Negated` with multiple failures (C2), `Silent` with no treaty reduction (C3), and one isolated flip per element from the `Holds` vector: the trigger flip gives `Silent` (C4), and the flips of Nr. 1, Nr. 2 and Nr. 3 give `Negated` (C6, C7, C8).

## Scope limits

- Only Abs. 1 Satz 1 is modelled. Abs. 1 Satz 2 (extension to Wertpapiersammelbank holdings) is not modelled.
- Abs. 2 (the 45-day Mindesthaltedauer and its window, and the first-in-first-out rule) and Abs. 3 (the 70 percent Mindestwertänderungsrisiko and the 30 percent hedging rule) are referred to only through the BOOL elements Nr. 1 and Nr. 2. Their numbers are not input elements.
- Abs. 4 is not modelled. Abs. 4 Satz 1 sets applicability conditions (tax below 15 percent, the Beteiligung exclusion) for Abs. 1 to Abs. 3, and Abs. 4 Satz 2 excludes Abs. 1 to Abs. 3 for a creditor who has been continuously beneficial owner for at least one year. A `Holds` verdict here therefore does not account for Abs. 4.
- Abs. 5 (Vorrang of treaty and Abgabenordnung provisions) is out of scope.
- The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established or the procedure for relief under § 50c.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
