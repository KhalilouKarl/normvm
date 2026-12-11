# IfSG § 52 — Abgabe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 52, 352204, 352592, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>Krankheitserreger sowie Material, das Krankheitserreger enthält, dürfen nur an denjenigen abgegeben werden, der eine Erlaubnis besitzt, unter Aufsicht eines Erlaubnisinhabers tätig ist oder einer Erlaubnis nach § 45 Absatz 2 Nummer 1 oder Nummer 3 nicht bedarf. Satz 1 gilt nicht für staatliche human- oder veterinärmedizinische Untersuchungseinrichtungen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 52 Satz 1 and Satz 2** (Abgabe von Krankheitserregern). The rule is the prohibition in the first sentence (`dürfen nur an denjenigen abgegeben werden, der eine Erlaubnis besitzt, unter Aufsicht eines Erlaubnisinhabers tätig ist oder einer Erlaubnis nach § 45 Absatz 2 Nummer 1 oder Nummer 3 nicht bedarf`). Satz 2 (`Satz 1 gilt nicht für staatliche human- oder veterinärmedizinische Untersuchungseinrichtungen.`) is modelled as an exception that disengages the rule. The slice contains only this one section, so no other subsection is out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `pathogen_transfer` (trigger, with the negation of the next element) | BOOL | `Krankheitserreger sowie Material, das Krankheitserreger enthält, dürfen ... abgegeben werden` | `pathogenTransfer` |
| `recipient_state_facility` | BOOL | `Satz 1 gilt nicht für staatliche human- oder veterinärmedizinische Untersuchungseinrichtungen` (Satz 2) | `recipientStateFacility` |
| `recipient_authorized` | BOOL | `an denjenigen abgegeben werden, der eine Erlaubnis besitzt, unter Aufsicht eines Erlaubnisinhabers tätig ist oder einer Erlaubnis nach § 45 Absatz 2 Nummer 1 oder Nummer 3 nicht bedarf` | `recipientAuthorized` |

The three statutory alternatives of the recipient condition (Erlaubnis, Aufsicht, no permit needed under § 45 Absatz 2 Nummer 1 or Nummer 3) form one element, `recipient_authorized`, so that the disjunction is not split across elements. The Satz 2 exception is not a separate holds condition: it enters the `trigger` as `pathogen_transfer` AND NOT `recipient_state_facility`, so that a state examination facility makes the norm Silent (not engaged), as the text states that Satz 1 does not apply to it.

The consequence (`dürfen ... abgegeben werden`, i.e. the prohibition) is not an input element. `Holds` means that the recipient condition of Satz 1 is met for an engaged handover. `Negated` means that the handover to a non-exempt recipient does not meet it. Authorization to issue a Verordnung, the content of a documentation duty and the purpose of the act are not modelled, since they are not conditions of this sentence. No element is an integer: the slice states no amount, period or count.

## Verdict rule

- **`Holds`:** the trigger holds (a handover takes place and the recipient is not a state examination facility) and `recipient_authorized` holds. `holds` = `all` of `recipient_authorized`.
- **`Negated`:** the trigger holds and `recipient_authorized` does not hold.
- **`Silent`:** the trigger fails: no handover of pathogens or of material containing pathogens, or the recipient is a state human or veterinary medical examination facility.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.IfsgS52`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same handover to a non-exempt recipient, authorized (`Holds`) versus not authorized (`Negated`). Only `recipient_authorized` differs.
- `holds_requires_all_elements`: `Holds` forces a handover, a recipient that is not a state examination facility, and authorization.
- `silent_requires_no_transfer_or_exemption`: `Silent` is reached only when there is no handover or the Satz 2 exception applies.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/abgebende_einrichtung.json` (transferring institution) and `seats/empfangende_einrichtung.json` (receiving institution). The recipient seat question covers all three statutory alternatives of `recipient_authorized`. `tests/mirror_cases.json` holds six cases: `Holds` (authorized recipient), `Negated` (unauthorized recipient), `Silent` (no handover), `Silent` (Satz 2 exception, with and without authorization), and `Silent` (no handover, authorized recipient). Starting from the `Holds` vector, flipping `recipient_authorized` gives `Negated`, flipping `recipient_state_facility` gives `Silent`, and flipping `pathogen_transfer` gives `Silent`.

## Scope and limits

The verdict only states whether the conditions of Satz 1 are met for a handover in the input facts. It does not model whether a recipient actually holds a permit, the scope of the permit under § 45, the supervision relationship, or any administrative or criminal consequence of a breach.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
