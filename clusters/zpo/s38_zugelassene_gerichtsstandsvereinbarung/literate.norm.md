# ZPO § 38 — Zugelassene Gerichtsstandsvereinbarung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 38, 164260, 165713, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Ein an sich unzuständiges Gericht des ersten Rechtszuges wird durch ausdrückliche oder stillschweigende Vereinbarung der Parteien zuständig, wenn die Vertragsparteien Kaufleute, juristische Personen des öffentlichen Rechts oder öffentlich-rechtliche Sondervermögen sind.</P><P>(2) Die Zuständigkeit eines Gerichts des ersten Rechtszuges kann ferner vereinbart werden, wenn mindestens eine der Vertragsparteien keinen allgemeinen Gerichtsstand im Inland hat. Die Vereinbarung muss schriftlich abgeschlossen oder, falls sie mündlich getroffen wird, schriftlich bestätigt werden. Hat eine der Parteien einen inländischen allgemeinen Gerichtsstand, so kann für das Inland nur ein Gericht gewählt werden, bei dem diese Partei ihren allgemeinen Gerichtsstand hat oder ein besonderer Gerichtsstand begründet ist.</P><P>(3) Im Übrigen ist eine Gerichtsstandsvereinbarung nur zulässig, wenn sie ausdrücklich und schriftlich <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">nach dem Entstehen der Streitigkeit oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">für den Fall geschlossen wird, dass die im Klageweg in Anspruch zu nehmende Partei nach Vertragsschluss ihren Wohnsitz oder gewöhnlichen Aufenthaltsort aus dem Geltungsbereich dieses Gesetzes verlegt oder ihr Wohnsitz oder gewöhnlicher Aufenthalt im Zeitpunkt der Klageerhebung nicht bekannt ist.</LA></DD> </DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 38 Abs. 2** (Zuständigkeitsvereinbarung eines Gerichts des ersten Rechtszuges, wenn mindestens eine Vertragspartei keinen allgemeinen Gerichtsstand im Inland hat). The three sentences of Abs. 2 carry the conditions. Sentence 1 supplies the trigger, sentence 2 the form requirement, and sentence 3 the restriction on the choice of court.

Out of scope: Abs. 1 (agreement between merchants, legal entities under public law and public special funds) and Abs. 3 (agreements in all other cases, which need express written form and a timing or residence alternative). The consequence in Abs. 2 (`kann ... vereinbart werden`) is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `party_without_domestic_venue` (trigger) | BOOL | `wenn mindestens eine der Vertragsparteien keinen allgemeinen Gerichtsstand im Inland hat` (Satz 1) | `partyWithoutDomesticVenue` |
| `agreement_written` | BOOL | `Die Vereinbarung muss schriftlich abgeschlossen oder, falls sie mündlich getroffen wird, schriftlich bestätigt werden.` (Satz 2) | `agreementWritten` |
| `court_restriction_met` | BOOL | `Hat eine der Parteien einen inländischen allgemeinen Gerichtsstand, so kann für das Inland nur ein Gericht gewählt werden, bei dem diese Partei ihren allgemeinen Gerichtsstand hat oder ein besonderer Gerichtsstand begründet ist.` (Satz 3) | `courtRestrictionMet` |

Scope of `court_restriction_met`: the sentence 3 restriction applies only where one party has a general place of jurisdiction in Germany. The element is therefore true when no party has such a place, and otherwise true only when the chosen court is one where that party has its general place of jurisdiction or where a special place of jurisdiction is established. The conditional is folded into this single element so that the trigger and the form requirement stay separate; the seat questions state the vacuous case expressly.

No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** the trigger holds, `agreement_written` holds and `court_restriction_met` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the form requirement or the court restriction fails.
- **`Silent`:** the trigger fails, so every party has a general place of jurisdiction in Germany or Abs. 2 is not the applicable case.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS38`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same agreement with the form requirement and the court restriction met, `Holds`, versus the same agreement with a court outside the restriction, `Negated`. Only `court_restriction_met` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the written form and the court restriction.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (multiple failures), `Silent` (trigger absent), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not decide whether a court is competent in a particular case, whether a particular agreement was actually concluded, or which general or special place of jurisdiction a party has. Those are established facts outside the model.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
