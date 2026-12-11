# ZPO § 92 — Kosten bei teilweisem Obsiegen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 92, 217635, 218472, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Wenn jede Partei teils obsiegt, teils unterliegt, so sind die Kosten gegeneinander aufzuheben oder verhältnismäßig zu teilen. Sind die Kosten gegeneinander aufgehoben, so fallen die Gerichtskosten jeder Partei zur Hälfte zur Last.</P><P>(2) Das Gericht kann der einen Partei die gesamten Prozesskosten auferlegen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Zuvielforderung der anderen Partei verhältnismäßig geringfügig war und keine oder nur geringfügig höhere Kosten veranlasst hat oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">der Betrag der Forderung der anderen Partei von der Festsetzung durch richterliches Ermessen, von der Ermittlung durch Sachverständige oder von einer gegenseitigen Berechnung abhängig war.</LA></DD> </DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: § 92 Abs. 1 Satz 1, the first sentence of the slice (`Wenn jede Partei teils obsiegt, teils unterliegt, so sind die Kosten gegeneinander aufzuheben oder verhältnismäßig zu teilen.`). Out of scope: § 92 Abs. 1 Satz 2 (Gerichtskosten zur Hälfte) and § 92 Abs. 2 (Auferlegung der gesamten Prozesskosten).

| Element id | Words of the slice | Kind |
|---|---|---|
| `each_party_partly_wins` | `Wenn jede Partei teils obsiegt` | BOOL |
| `each_party_partly_loses` | `teils unterliegt` | BOOL |

The consequence in the slice (`so sind die Kosten gegeneinander aufzuheben oder verhältnismäßig zu teilen`) is not an input. `Holds` means that this consequence applies.

## Verdict rule

- Trigger: `each_party_partly_wins`. When it is false the verdict is `Silent`, and Abs. 1 Satz 1 is not engaged.
- `Holds`: `each_party_partly_wins` and `each_party_partly_loses` both hold.
- `Negated`: the trigger holds but `each_party_partly_loses` does not.

Modelling choice: the trigger is the partial-success condition. Only the case in which one party partly prevails is mapped to the `Negated` verdict. Whether a full win or a full loss of one side is handled by another rule is not decided here.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same `eachPartyPartlyWins` value with `eachPartyPartlyLoses` flipped from false to true changes the verdict from `Negated` to `Holds`.
- `holds_requires_all_elements` as the structural lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

Two seats project onto the same two core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Each seat asks both parties' partial success in mirrored wording. `tests/mirror_cases.json` holds six fixtures. Only four Boolean input combinations exist, so some fixtures repeat an input vector.

## Scope limits

- Only § 92 Abs. 1 Satz 1 is modelled. Abs. 1 Satz 2 and Abs. 2 are not.
- No amounts, thresholds or day counts are stated in the modelled sentence, so no integer element is used.
- Verbatim text of the slice is not extended by commentary from books or court decisions.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
