# ZPO § 485 — Zulässigkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 485, 601215, 602490, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Während oder außerhalb eines Streitverfahrens kann auf Antrag einer Partei die Einnahme des Augenscheins, die Vernehmung von Zeugen oder die Begutachtung durch einen Sachverständigen angeordnet werden, wenn der Gegner zustimmt oder zu besorgen ist, dass das Beweismittel verloren geht oder seine Benutzung erschwert wird.</P><P>(2) Ist ein Rechtsstreit noch nicht anhängig, kann eine Partei die schriftliche Begutachtung durch einen Sachverständigen beantragen, wenn sie ein rechtliches Interesse daran hat, dass <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Zustand einer Person oder der Zustand oder Wert einer Sache,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Ursache eines Personenschadens, Sachschadens oder Sachmangels,</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">der Aufwand für die Beseitigung eines Personenschadens, Sachschadens oder Sachmangels</LA></DD> </DL>festgestellt wird. Ein rechtliches Interesse ist anzunehmen, wenn die Feststellung der Vermeidung eines Rechtsstreits dienen kann.</P><P>(3) Soweit eine Begutachtung bereits gerichtlich angeordnet worden ist, findet eine neue Begutachtung nur statt, wenn die Voraussetzungen des § 412 erfüllt sind.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 485 Abs. 1 Satz 1** (Beweissicherung auf Antrag einer Partei, mit der Alternative der Zustimmung des Gegners oder der Besorgnis des Verlusts bzw. der erschwerten Benutzung des Beweismittels). The words `Während oder außerhalb eines Streitverfahrens` are not modelled as an element: they describe the timing of the measure and state no condition that could fail.

Out of scope: Abs. 2 (schriftliche Begutachtung vor Anhängigkeit, rechtliches Interesse und Feststellungsgegenstände in den Nummern 1 bis 3) and Abs. 3 (neue Begutachtung nach gerichtlicher Anordnung, Verweis auf § 412). These are separate conditions of separate sentences and are not part of the modelled rule.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `application_by_party` (trigger) | BOOL | `auf Antrag einer Partei` | `applicationByParty` |
| `opponent_consents` | BOOL | `wenn der Gegner zustimmt` (erste Alternative) | `opponentConsents` |
| `evidence_at_risk` | BOOL | `zu besorgen ist, dass das Beweismittel verloren geht oder seine Benutzung erschwert wird` (zweite Alternative) | `evidenceAtRisk` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`kann ... angeordnet werden`) is not an input element. `Holds` means that the conditions of Abs. 1 Satz 1 are met.

## Verdict rule

- **`Holds`:** `application_by_party` holds and at least one of `opponent_consents` or `evidence_at_risk` holds (`holds` = `all` of the trigger and `any` of the two alternatives).
- **`Negated`:** the application is made but neither alternative holds. Example: `ZPO485-C4-NO-CONSENT-NO-RISK-NEGATED`.
- **`Silent`:** no application by a party. § 485 Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS485`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application with the opposing party's consent present (`Holds`) versus absent (`Negated`), with `evidence_at_risk` absent in both. Only `opponent_consents` differs.
- `holds_requires_all_elements`: `Holds` forces an application by a party and at least one of the two alternatives.
- `silent_requires_no_application`: `Silent` is reached only when no application by a party is made.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/party_a.json` (Antragsteller) and `seats/party_b.json` (Antragsgegner). The seat questions for `evidence_at_risk` cover both statutory alternatives (`verloren geht` and `seine Benutzung erschwert wird`) in one question, and the seat questions for `opponent_consents` cover the consent alternative.

`tests/mirror_cases.json` holds seven cases. Because the two alternatives form a disjunction, the isolated flip of each alternative from a `Holds` vector lands on the same vector (no consent, no risk), so one `Negated` case serves both flips. The trigger flip from a `Holds` vector gives `Silent`. The other two `Holds` vectors cover the alternatives on their own.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, whether the court considers the measure appropriate, the content of Abs. 2 or Abs. 3, or any procedural consequence of an order under § 485.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
