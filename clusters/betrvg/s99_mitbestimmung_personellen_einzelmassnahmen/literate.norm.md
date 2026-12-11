# BetrVG § 99 — Mitbestimmung bei personellen Einzelmaßnahmen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 99, 173224, 176575, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>(1) In Unternehmen mit in der Regel mehr als zwanzig wahlberechtigten Arbeitnehmern hat der Arbeitgeber den Betriebsrat vor jeder Einstellung, Eingruppierung, Umgruppierung und Versetzung zu unterrichten, ihm die erforderlichen Bewerbungsunterlagen vorzulegen und Auskunft über die Person der Beteiligten zu geben; er hat dem Betriebsrat unter Vorlage der erforderlichen Unterlagen Auskunft über die Auswirkungen der geplanten Maßnahme zu geben und die Zustimmung des Betriebsrats zu der geplanten Maßnahme einzuholen. Bei Einstellungen und Versetzungen hat der Arbeitgeber insbesondere den in Aussicht genommenen Arbeitsplatz und die vorgesehene Eingruppierung mitzuteilen. Die Mitglieder des Betriebsrats sind verpflichtet, über die ihnen im Rahmen der personellen Maßnahmen nach den Sätzen 1 und 2 bekanntgewordenen persönlichen Verhältnisse und Angelegenheiten der Arbeitnehmer, die ihrer Bedeutung oder ihrem Inhalt nach einer vertraulichen Behandlung bedürfen, Stillschweigen zu bewahren; § 79 Abs. 1 Satz 2 bis 4 gilt entsprechend.</P><P>(2) Der Betriebsrat kann die Zustimmung verweigern, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die personelle Maßnahme gegen ein Gesetz, eine Verordnung, eine Unfallverhütungsvorschrift oder gegen eine Bestimmung in einem Tarifvertrag oder in einer Betriebsvereinbarung oder gegen eine gerichtliche Entscheidung oder eine behördliche Anordnung verstoßen würde,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die personelle Maßnahme gegen eine Richtlinie nach § 95 verstoßen würde,</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">die durch Tatsachen begründete Besorgnis besteht, dass infolge der personellen Maßnahme im Betrieb beschäftigte Arbeitnehmer gekündigt werden oder sonstige Nachteile erleiden, ohne dass dies aus betrieblichen oder persönlichen Gründen gerechtfertigt ist; als Nachteil gilt bei unbefristeter Einstellung auch die Nichtberücksichtigung eines gleich geeigneten befristet Beschäftigten,</LA></DD> <DT>4.</DT><DD Font="normal"><LA Size="normal">der betroffene Arbeitnehmer durch die personelle Maßnahme benachteiligt wird, ohne dass dies aus betrieblichen oder in der Person des Arbeitnehmers liegenden Gründen gerechtfertigt ist,</LA></DD> <DT>5.</DT><DD Font="normal"><LA Size="normal">eine nach § 93 erforderliche Ausschreibung im Betrieb unterblieben ist oder</LA></DD> <DT>6.</DT><DD Font="normal"><LA Size="normal">die durch Tatsachen begründete Besorgnis besteht, dass der für die personelle Maßnahme in Aussicht genommene Bewerber oder Arbeitnehmer den Betriebsfrieden durch gesetzwidriges Verhalten oder durch grobe Verletzung der in § 75 Abs. 1 enthaltenen Grundsätze, insbesondere durch rassistische oder fremdenfeindliche Betätigung, stören werde.</LA></DD> </DL> </P><P>(3) Verweigert der Betriebsrat seine Zustimmung, so hat er dies unter Angabe von Gründen innerhalb einer Woche nach Unterrichtung durch den Arbeitgeber diesem schriftlich mitzuteilen. Teilt der Betriebsrat dem Arbeitgeber die Verweigerung seiner Zustimmung nicht innerhalb der Frist schriftlich mit, so gilt die Zustimmung als erteilt.</P><P>(4) Verweigert der Betriebsrat seine Zustimmung, so kann der Arbeitgeber beim Arbeitsgericht beantragen, die Zustimmung zu ersetzen.</P></Content>
```

## Modelled subsection

This cluster models **§ 99 Abs. 3 Satz 2** (Zustimmungsfiktion), the rule that the works council's consent is deemed given when it does not send a written refusal within the period. The period is set in Abs. 3 Satz 1 as "innerhalb einer Woche nach Unterrichtung durch den Arbeitgeber".

Out of scope: Abs. 1 (duty to inform, the more-than-twenty-employees threshold, and the confidentiality duty), Abs. 2 (the six grounds for refusal, Nr. 1 to 6), Abs. 3 Satz 1 (the refusal and its reasons, modelled only through its written form in E2), and Abs. 4 (application to the Arbeitsgericht). None of these is an input or a verdict condition in this cluster.

## Tatbestand → elements

| Element | Statutory words (verbatim slice, § 99 Abs. 3) | Kind |
|---|---|---|
| `unterrichtung_erfolgt` (E1, trigger) | "nach Unterrichtung durch den Arbeitgeber" | BOOL |
| `verweigerung_schriftlich_in_frist` (E2) | "Teilt der Betriebsrat dem Arbeitgeber die Verweigerung seiner Zustimmung nicht innerhalb der Frist schriftlich mit" (negated in `holds`) | BOOL |

The one-week period ("innerhalb einer Woche") is a period in weeks, not in days. The integer kinds are DAYS, EUR_CENTS and BPS, so the period is not an integer input. Its result enters only as the Boolean E2, "written refusal within the period". Abs. 3 uses no other number.

## Verdict rule

- **`Silent`:** E1 is false. No Unterrichtung took place, so Abs. 3 is not engaged (trigger).
- **`Holds`:** E1 holds and E2 does not hold. The statute states that consent "gilt ... als erteilt" (is deemed given).
- **`Negated`:** E1 holds and E2 holds. The works council sent its written refusal within the period, so the deemed-consent rule does not apply.

The `holds` expression is `all [ var unterrichtung_erfolgt, not (var verweigerung_schriftlich_in_frist) ]`. `Holds` means that the consequence of Abs. 3 Satz 2 applies. It does not mean that the measure is lawful or that consent was actually given.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the two facts differ only in E2, and that single change flips `Holds` to `Negated`.
- `holds_requires_unterrichtung_and_no_refusal` and `silent_requires_no_unterrichtung` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/arbeitgeber.json` (employer, informing party) and `seats/betriebsrat.json` (works council, consenting body) both map the two core fields. `tests/mirror_cases.json` holds six cases. The Boolean domain has four input vectors, so cases 5 and 6 repeat the Holds and Negated vectors under their own ids.

## Scope limits and open points

- Abs. 3 Satz 1 requires the refusal to be given "unter Angabe von Gründen". This cluster does not model the reasons. E2 records only the timely written refusal.
- The period starts with "Unterrichtung durch den Arbeitgeber". Whether a given Unterrichtung meets the Abs. 1 standard is not modelled. E1 is taken as an input.
- Whether a written refusal under Abs. 3 Satz 1 is valid in content is not modelled.
- Whether the deemed consent is possible in a specific case also depends on Abs. 1 and 2, which are out of scope.
- Doctrinal splits on these points are not recorded here. `registers/forks.json` is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
