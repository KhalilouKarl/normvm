# ZPO § 29c — Besonderer Gerichtsstand für Haustürgeschäfte

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 29c, 153172, 154204, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Für Klagen aus außerhalb von Geschäftsräumen geschlossenen Verträgen (§ 312b des Bürgerlichen Gesetzbuchs) ist das Gericht zuständig, in dessen Bezirk der Verbraucher zur Zeit der Klageerhebung seinen Wohnsitz, in Ermangelung eines solchen seinen gewöhnlichen Aufenthalt hat. Für Klagen gegen den Verbraucher ist dieses Gericht ausschließlich zuständig.</P><P>(2) Verbraucher ist jede natürliche Person, die bei dem Erwerb des Anspruchs oder der Begründung des Rechtsverhältnisses nicht überwiegend im Rahmen ihrer gewerblichen oder selbständigen beruflichen Tätigkeit handelt.</P><P>(3) § 33 Abs. 2 findet auf Widerklagen der anderen Vertragspartei keine Anwendung.</P><P>(4) Eine von Absatz 1 abweichende Vereinbarung ist zulässig für den Fall, dass der Verbraucher nach Vertragsschluss seinen Wohnsitz oder gewöhnlichen Aufenthalt aus dem Geltungsbereich dieses Gesetzes verlegt oder sein Wohnsitz oder gewöhnlicher Aufenthalt im Zeitpunkt der Klageerhebung nicht bekannt ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 29c Abs. 1 Satz 1** (Gerichtsstand des Verbrauchers bei Klagen aus außerhalb von Geschäftsräumen geschlossenen Verträgen). The operative sentence is `Für Klagen aus außerhalb von Geschäftsräumen geschlossenen Verträgen (§ 312b des Bürgerlichen Gesetzbuchs) ist das Gericht zuständig, in dessen Bezirk der Verbraucher zur Zeit der Klageerhebung seinen Wohnsitz, in Ermangelung eines solchen seinen gewöhnlichen Aufenthalt hat.` The Verbraucher definition in Abs. 2 is used only as the consumer condition that Abs. 1 presupposes.

Out of scope: Abs. 1 Satz 2 (exclusive jurisdiction for claims against the consumer), Abs. 2 beyond the definition of Verbraucher, Abs. 3 (§ 33 Abs. 2 for counterclaims), and Abs. 4 (deviating agreement). The consequence (`ist das Gericht zuständig`) is not an input element; `Holds` means that the conditions of Abs. 1 are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `off_premises_contract_claim` (trigger) | BOOL | `Für Klagen aus außerhalb von Geschäftsräumen geschlossenen Verträgen (§ 312b des Bürgerlichen Gesetzbuchs)` | `offPremisesContractClaim` |
| `is_verbraucher` | BOOL | `Verbraucher ist jede natürliche Person, die bei dem Erwerb des Anspruchs oder der Begründung des Rechtsverhältnisses nicht überwiegend im Rahmen ihrer gewerblichen oder selbständigen beruflichen Tätigkeit handelt` (Abs. 2) | `isVerbraucher` |
| `residence_in_court_district_at_filing` | BOOL | `in dessen Bezirk der Verbraucher zur Zeit der Klageerhebung seinen Wohnsitz, in Ermangelung eines solchen seinen gewöhnlichen Aufenthalt hat` | `residenceInCourtDistrictAtFiling` |

No element is an integer: the slice states no amount, period or count. The two alternatives of the place condition (Wohnsitz, and gewöhnlicher Aufenthalt in Ermangelung eines Wohnsitzes) are kept in one element, since the statute uses them as a single fallback fact.

## Verdict rule

- **`Holds`:** the trigger holds, `is_verbraucher` holds and `residence_in_court_district_at_filing` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the consumer condition or the residence condition fails.
- **`Silent`:** the trigger fails. The claim does not arise from an off-premises contract, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS29c`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same claim with all conditions met, `Holds`, versus the same claim with the residence condition absent, `Negated`. Only `residence_in_court_district_at_filing` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the consumer condition and the residence condition.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds the eight Boolean vectors over the three elements: `Holds`, `Negated` (residence flip, consumer flip, both failing), and `Silent` (trigger flip and the trigger-absent vectors). Each element is flipped in isolation from the `Holds` vector: the residence flip and the consumer flip give `Negated`, the trigger flip gives `Silent`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not establish the facts (in particular the place of residence at the time of filing), does not decide which party is the Verbraucher, and does not model the exclusive jurisdiction of Satz 2 or the deviating agreements of Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
