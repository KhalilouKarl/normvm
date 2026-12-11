# BetrVG § 102 — Mitbestimmung bei Kündigungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 102, 179440, 183122, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>(1) Der Betriebsrat ist vor jeder Kündigung zu hören. Der Arbeitgeber hat ihm die Gründe für die Kündigung mitzuteilen. Eine ohne Anhörung des Betriebsrats ausgesprochene Kündigung ist unwirksam.</P><P>(2) Hat der Betriebsrat gegen eine ordentliche Kündigung Bedenken, so hat er diese unter Angabe der Gründe dem Arbeitgeber spätestens innerhalb einer Woche schriftlich mitzuteilen. Äußert er sich innerhalb dieser Frist nicht, gilt seine Zustimmung zur Kündigung als erteilt. Hat der Betriebsrat gegen eine außerordentliche Kündigung Bedenken, so hat er diese unter Angabe der Gründe dem Arbeitgeber unverzüglich, spätestens jedoch innerhalb von drei Tagen, schriftlich mitzuteilen. Der Betriebsrat soll, soweit dies erforderlich erscheint, vor seiner Stellungnahme den betroffenen Arbeitnehmer hören. § 99 Abs. 1 Satz 3 gilt entsprechend.</P><P>(3) Der Betriebsrat kann innerhalb der Frist des Absatzes 2 Satz 1 der ordentlichen Kündigung widersprechen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Arbeitgeber bei der Auswahl des zu kündigenden Arbeitnehmers soziale Gesichtspunkte nicht oder nicht ausreichend berücksichtigt hat,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Kündigung gegen eine Richtlinie nach § 95 verstößt,</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">der zu kündigende Arbeitnehmer an einem anderen Arbeitsplatz im selben Betrieb oder in einem anderen Betrieb des Unternehmens weiterbeschäftigt werden kann,</LA></DD> <DT>4.</DT><DD Font="normal"><LA Size="normal">die Weiterbeschäftigung des Arbeitnehmers nach zumutbaren Umschulungs- oder Fortbildungsmaßnahmen möglich ist oder</LA></DD> <DT>5.</DT><DD Font="normal"><LA Size="normal">eine Weiterbeschäftigung des Arbeitnehmers unter geänderten Vertragsbedingungen möglich ist und der Arbeitnehmer sein Einverständnis hiermit erklärt hat.</LA></DD> </DL> </P><P>(4) Kündigt der Arbeitgeber, obwohl der Betriebsrat nach Absatz 3 der Kündigung widersprochen hat, so hat er dem Arbeitnehmer mit der Kündigung eine Abschrift der Stellungnahme des Betriebsrats zuzuleiten.</P><P>(5) Hat der Betriebsrat einer ordentlichen Kündigung frist- und ordnungsgemäß widersprochen, und hat der Arbeitnehmer nach dem Kündigungsschutzgesetz Klage auf Feststellung erhoben, dass das Arbeitsverhältnis durch die Kündigung nicht aufgelöst ist, so muss der Arbeitgeber auf Verlangen des Arbeitnehmers diesen nach Ablauf der Kündigungsfrist bis zum rechtskräftigen Abschluss des Rechtsstreits bei unveränderten Arbeitsbedingungen weiterbeschäftigen. Auf Antrag des Arbeitgebers kann das Gericht ihn durch einstweilige Verfügung von der Verpflichtung zur Weiterbeschäftigung nach Satz 1 entbinden, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Klage des Arbeitnehmers keine hinreichende Aussicht auf Erfolg bietet oder mutwillig erscheint oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Weiterbeschäftigung des Arbeitnehmers zu einer unzumutbaren wirtschaftlichen Belastung des Arbeitgebers führen würde oder</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">der Widerspruch des Betriebsrats offensichtlich unbegründet war.</LA></DD> </DL> </P><P>(6) Arbeitgeber und Betriebsrat können vereinbaren, dass Kündigungen der Zustimmung des Betriebsrats bedürfen und dass bei Meinungsverschiedenheiten über die Berechtigung der Nichterteilung der Zustimmung die Einigungsstelle entscheidet.</P><P>(7) Die Vorschriften über die Beteiligung des Betriebsrats nach dem Kündigungsschutzgesetz bleiben unberührt.</P></Content>
```

## Tatbestand → elements

This cluster models **§ 102 Abs. 1 Satz 3** only, the sentence that ties the consequence "unwirksam" to a dismissal pronounced without prior hearing of the Betriebsrat. The other subsections (Abs. 1 Satz 1 and 2, Abs. 2 to Abs. 7) are out of scope and are not modelled here.

| Element id | Kind | Statutory words in the slice (Abs. 1) | Role |
|---|---|---|---|
| `kuendigung_ausgesprochen` | BOOL | "Eine ohne Anhörung des Betriebsrats ausgesprochene Kündigung" (the dismissal is pronounced) | trigger |
| `betriebsrat_besteht` | BOOL | "Der Betriebsrat ist vor jeder Kündigung zu hören" (presupposes an existing Betriebsrat) | condition |
| `anhoerung_vor_ausspruch` | BOOL | "ohne Anhörung des Betriebsrats" (hearing before pronouncement) | condition, negated in `holds` |

Notes on the mapping:
- `betriebsrat_besteht` is not a separate word of Satz 3. It is the presupposition of the duty stated in Satz 1 ("ist ... zu hören"). It is kept as a condition because the hearing duty cannot be breached without a Betriebsrat.
- The element `kuendigung_ausgesprochen` covers ordinary and extraordinary dismissals alike, because Satz 1 speaks of "jeder Kündigung".
- The consequence "ist unwirksam" is not an input. `holds` already means that the consequence applies.

## Verdict rule

- **Silent:** `kuendigung_ausgesprochen` is false. The norm is not engaged.
- **Holds:** `kuendigung_ausgesprochen` and `betriebsrat_besteht` are true and `anhoerung_vor_ausspruch` is false.
- **Negated:** `kuendigung_ausgesprochen` is true and the holds condition fails.

In the manifest this is `trigger = kuendigung_ausgesprochen` and `holds = all[kuendigung_ausgesprochen, betriebsrat_besteht, not anhoerung_vor_ausspruch]`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: two inputs that differ only in `anhoerung_vor_ausspruch`, one Holds and one Negated.
- `holds_requires_all_elements` and `silent_requires_no_dismissal` as general lemmas.

`export.lean`: `evalVerdict` restated with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

Mirror test cases in `tests/mirror_cases.json` (seven distinct input vectors): the Holds vector, each of the three single-element flips from it, and three further vectors covering the remaining Silent and Negated combinations.

## Opposing seats

- `seats/arbeitgeber.json` (employer, dismissing party) and `seats/betriebsrat.json` (works council, party entitled to be heard) map the same three core fields. The questions cover both the ordinary and the extraordinary alternative of `kuendigung_ausgesprochen`.

## Scope and limits

- Out of scope: § 102 Abs. 1 Satz 2 (the duty to state the reasons), Abs. 2 (objection periods of one week and three days, and the consent fiction), Abs. 3 (grounds of objection), Abs. 4 to Abs. 5 (copy of the statement and continued employment), Abs. 6 (agreed consent requirement) and Abs. 7 (relation to the KSchG).
- No numeric elements. Satz 1 and Satz 3 state no thresholds, so no integer kinds are used.
- The model decides only whether the Satz 3 consequence applies. It does not decide whether a hearing was adequate, nor whether the statement of reasons was complete.

## Contested doctrine (*Streitstand*)

No split is recorded here. The question whether a works council must exist for Satz 3 to apply is treated as a Boolean input and not decided.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
