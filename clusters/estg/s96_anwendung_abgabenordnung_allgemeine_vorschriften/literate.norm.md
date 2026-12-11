# EStG § 96 — Anwendung der Abgabenordnung, allgemeine Vorschriften

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 96, 1435877, 1438582, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Auf die Zulagen und die Rückzahlungsbeträge sind die für Steuervergütungen geltenden Vorschriften der Abgabenordnung entsprechend anzuwenden. <SUP class="Rec">2</SUP>Dies gilt nicht für § 163 der Abgabenordnung.</P><P>(2) <SUP class="Rec">1</SUP>Hat der Anbieter vorsätzlich oder grob fahrlässig <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>unrichtige oder unvollständige Daten übermittelt oder</LA></DD><DT>2.</DT><DD Font="normal"><LA>Daten pflichtwidrig nicht übermittelt,</LA></DD></DL>obwohl der Zulageberechtigte seiner Informationspflicht gegenüber dem Anbieter zutreffend und rechtzeitig nachgekommen ist, haftet der Anbieter für die entgangene Steuer und die zu Unrecht gewährte Steuervergünstigung. <SUP class="Rec">2</SUP>Dies gilt auch, wenn im Verhältnis zum Zulageberechtigten Festsetzungsverjährung eingetreten ist. <SUP class="Rec">3</SUP>Der Zulageberechtigte haftet als Gesamtschuldner neben dem Anbieter, wenn er weiß, dass der Anbieter unrichtige oder unvollständige Daten übermittelt oder Daten pflichtwidrig nicht übermittelt hat. <SUP class="Rec">4</SUP>Für die Inanspruchnahme des Anbieters ist die zentrale Stelle zuständig.</P><P>(3) Die zentrale Stelle hat auf Anfrage des Anbieters Auskunft über die Anwendung des Abschnitts XI zu geben.</P><P>(4) <SUP class="Rec">1</SUP>Die zentrale Stelle kann beim Anbieter ermitteln, ob er seine Pflichten erfüllt hat. <SUP class="Rec">2</SUP>Die §§ 193 bis 203 der Abgabenordnung gelten sinngemäß. <SUP class="Rec">3</SUP>Auf Verlangen der zentralen Stelle hat der Anbieter ihr Unterlagen, soweit sie im Ausland geführt und aufbewahrt werden, verfügbar zu machen.</P><P>(5) Der Anbieter erhält vom Bund oder den Ländern keinen Ersatz für die ihm aus diesem Verfahren entstehenden Kosten.</P><P>(6) <SUP class="Rec">1</SUP>Der Anbieter darf die im Zulageverfahren bekannt gewordenen Verhältnisse der Beteiligten nur für das Verfahren verwerten. <SUP class="Rec">2</SUP>Er darf sie ohne Zustimmung der Beteiligten nur offenbaren, soweit dies gesetzlich zugelassen ist.</P><P>(7) <SUP class="Rec">1</SUP>Für die Zulage gelten die Strafvorschriften des § 370 Absatz 1 bis 4, der §§ 371, 375 Absatz 1 und des § 376 sowie die Bußgeldvorschriften der §§ 378, 379 Absatz 1 und 4 und der §§ 383 und 384 der Abgabenordnung entsprechend. <SUP class="Rec">2</SUP>Für das Strafverfahren wegen einer Straftat nach Satz 1 sowie der Begünstigung einer Person, die eine solche Tat begangen hat, gelten die §§ 385 bis 408, für das Bußgeldverfahren wegen einer Ordnungswidrigkeit nach Satz 1 die §§ 409 bis 412 der Abgabenordnung entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 96 Abs. 2 Satz 1** (Haftung des Anbieters für die entgangene Steuer und die zu Unrecht gewährte Steuervergünstigung). The rule's conditions are the first sentence's clause `Hat der Anbieter vorsätzlich oder grob fahrlässig [1. unrichtige oder unvollständige Daten übermittelt oder 2. Daten pflichtwidrig nicht übermittelt], obwohl der Zulageberechtigte seiner Informationspflicht gegenüber dem Anbieter zutreffend und rechtzeitig nachgekommen ist`. The consequence (`haftet der Anbieter`) is not an input element.

Out of scope: Abs. 1 (applicability of Abgabenordnung provisions), Abs. 2 Satz 2 (Festsetzungsverjährung), Abs. 2 Satz 3 (joint liability of the Zulageberechtigte), Abs. 2 Satz 4 (competence of the zentrale Stelle), Abs. 3 to Abs. 7 (information, examination, costs, data use, criminal and fine provisions). These are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `provider_data_failure` (trigger) | BOOL | `Der Anbieter` with `unrichtige oder unvollständige Daten übermittelt oder` (Nr. 1) and `Daten pflichtwidrig nicht übermittelt` (Nr. 2) | `providerDataFailure` |
| `provider_culpable` | BOOL | `vorsätzlich oder grob fahrlässig` | `providerCulpable` |
| `holder_info_duty_met` | BOOL | `obwohl der Zulageberechtigte seiner Informationspflicht gegenüber dem Anbieter zutreffend und rechtzeitig nachgekommen ist` | `holderInfoDutyMet` |

Both alternatives of the statutory list (Nr. 1 and Nr. 2) sit in the single trigger element, as the text joins them with `oder` under one culpability clause. No element is an integer: the slice states no amount, period or count for this rule. The amount of the liability (`die entgangene Steuer und die zu Unrecht gewährte Steuervergünstigung`) is not an input element.

## Verdict rule

- **`Holds`:** the trigger holds, `provider_culpable` holds and `holder_info_duty_met` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the provider did not act intentionally or with gross negligence, or the Zulageberechtigte did not fulfil the information duty correctly and in time. Example: `Negated` with `provider_culpable` absent (`factsNotCulpable`).
- **`Silent`:** the trigger fails. No data failure of the provider in the sense of Abs. 2 Satz 1 Nr. 1 or Nr. 2, so the rule is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS96`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with culpability present, `Holds`, versus culpability absent, `Negated`. Only `provider_culpable` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/anbieter.json` (Anbieter) and `seats/zentrale_stelle.json` (Zentrale Stelle, which is responsible for claiming against the provider under Satz 4). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (culpability absent), `Negated` (holder duty not met), `Negated` (both absent), `Silent` (no data failure, all false) and `Silent` (trigger absent, other elements present). The isolated flips from the `Holds` vector are the cases with culpability absent (Negated), holder duty not met (Negated) and trigger absent (Silent).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts. It does not model the amount of liability, the Festsetzungsverjährung of Satz 2, the joint liability of Satz 3, or the procedure before the zentrale Stelle.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
