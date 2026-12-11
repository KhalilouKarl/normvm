# BetrAVG § 16 — Anpassungsprüfungspflicht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betravg, § 16, 74882, 77542, d9fb83aae0b3890ebf65389e93256b9632363e9ef0a57dfec8b838f6d3078df5) -->
```xml-slice
<Content><P>(1) Der Arbeitgeber hat alle drei Jahre eine Anpassung der laufenden Leistungen der betrieblichen Altersversorgung zu prüfen und hierüber nach billigem Ermessen zu entscheiden; dabei sind insbesondere die Belange des Versorgungsempfängers und die wirtschaftliche Lage des Arbeitgebers zu berücksichtigen.</P><P>(2) Die Verpflichtung nach Absatz 1 gilt als erfüllt, wenn die Anpassung nicht geringer ist als der Anstieg <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">des Verbraucherpreisindexes für Deutschland oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Nettolöhne vergleichbarer Arbeitnehmergruppen des Unternehmens</LA></DD></DL>im Prüfungszeitraum.</P><P>(3) Die Verpflichtung nach Absatz 1 entfällt, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Arbeitgeber sich verpflichtet, die laufenden Leistungen jährlich um wenigstens eins vom Hundert anzupassen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die betriebliche Altersversorgung über eine Direktversicherung im Sinne des § 1b Abs. 2 oder über eine Pensionskasse im Sinne des § 1b Abs. 3 durchgeführt wird und ab Rentenbeginn sämtliche auf den Rentenbestand entfallende Überschußanteile zur Erhöhung der laufenden Leistungen verwendet werden oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">eine Beitragszusage mit Mindestleistung erteilt wurde; Absatz 5 findet insoweit keine Anwendung.</LA></DD></DL></P><P>(4) Sind laufende Leistungen nach Absatz 1 nicht oder nicht in vollem Umfang anzupassen (zu Recht unterbliebene Anpassung), ist der Arbeitgeber nicht verpflichtet, die Anpassung zu einem späteren Zeitpunkt nachzuholen. Eine Anpassung gilt als zu Recht unterblieben, wenn der Arbeitgeber dem Versorgungsempfänger die wirtschaftliche Lage des Unternehmens schriftlich dargelegt, der Versorgungsempfänger nicht binnen drei Kalendermonaten nach Zugang der Mitteilung schriftlich widersprochen hat und er auf die Rechtsfolgen eines nicht fristgemäßen Widerspruchs hingewiesen wurde.</P><P>(5) Soweit betriebliche Altersversorgung durch Entgeltumwandlung finanziert wird, ist der Arbeitgeber verpflichtet, die Leistungen mindestens entsprechend Absatz 3 Nr. 1 anzupassen oder im Falle der Durchführung über eine Direktversicherung oder eine Pensionskasse sämtliche Überschussanteile entsprechend Absatz 3 Nr. 2 zu verwenden.</P><P>(6) Eine Verpflichtung zur Anpassung besteht nicht für monatliche Raten im Rahmen eines Auszahlungsplans sowie für Renten ab Vollendung des 85. Lebensjahres im Anschluss an einen Auszahlungsplan.</P></Content>
```

## Modelled subsection

This cluster models **§ 16 Abs. 1 Satz 1** only: the duty of the employer to review, every three years, whether to adjust ongoing occupational pension benefits, and to decide on it at its equitable discretion. Abs. 2 (Erfüllungsfiktion), Abs. 3 (Entfall), Abs. 4 (zu Recht unterbliebene Anpassung), Abs. 5 (Entgeltumwandlung) and Abs. 6 (Ausnahmen für Auszahlungspläne) are out of scope and are not encoded.

## Tatbestand → elements

The statutory words are quoted from the `@ref` slice above.

| Element | Statutory words (slice, Abs. 1) | Role | Lean field |
|---|---|---|---|
| E1 `ongoing_pension_benefits` | „laufenden Leistungen der betrieblichen Altersversorgung“ | trigger | `ongoingPensionBenefits` |
| E2 `employer_is_obligor` | „Der Arbeitgeber hat …“ | required | `employerIsObligor` |
| E3 `three_year_interval_reached` | „alle drei Jahre“ | required | `threeYearIntervalReached` |

The period in E3 is stated in years, so it is modelled as a BOOL element and not as an integer. The reading that the interval is measured from the previous review is an interpretation of „alle drei Jahre“ and is not stated in the slice.

## Verdict rule

- **`Silent`:** E1 fails. No ongoing occupational pension benefits, so § 16 Abs. 1 is not engaged.
- **`Holds`:** E1, E2 and E3 all hold.
- **`Negated`:** E1 holds but E2 or E3 fails.

## Witnesses

`core.lean`: `silent_witness`, `negated_witness` (interval not yet reached), `holds_witness`, `boundary_witness` (2 of 3 versus 3 of 3 elements), `holds_requires_all_elements` and `silent_requires_no_benefits`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

`seats/arbeitgeber.json` (pension obligor) and `seats/versorgungsempfaenger.json` (pension recipient) both map exactly the three element ids. `tests/mirror_cases.json` holds six vectors covering Holds, Negated and Silent and an isolated flip of each element from the Holds vector.

## Scope limits

Not modelled: the adjustment amount and its comparison with the price index or net wages (Abs. 2), the exemptions (Abs. 3), the consequences of a lawfully omitted adjustment (Abs. 4), the Entgeltumwandlung rule (Abs. 5) and the Auszahlungsplan exceptions (Abs. 6). The discretionary decision itself („nach billigem Ermessen“) is not a Boolean input.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
