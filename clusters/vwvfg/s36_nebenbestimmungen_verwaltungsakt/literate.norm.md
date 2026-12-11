# VwVfG § 36 — Nebenbestimmungen zum Verwaltungsakt

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 36, 106824, 108268, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Ein Verwaltungsakt, auf den ein Anspruch besteht, darf mit einer Nebenbestimmung nur versehen werden, wenn sie durch Rechtsvorschrift zugelassen ist oder wenn sie sicherstellen soll, dass die gesetzlichen Voraussetzungen des Verwaltungsaktes erfüllt werden.</P><P>(2) Unbeschadet des Absatzes 1 darf ein Verwaltungsakt nach pflichtgemäßem Ermessen erlassen werden mit <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">einer Bestimmung, nach der eine Vergünstigung oder Belastung zu einem bestimmten Zeitpunkt beginnt, endet oder für einen bestimmten Zeitraum gilt (Befristung);</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">einer Bestimmung, nach der der Eintritt oder der Wegfall einer Vergünstigung oder einer Belastung von dem ungewissen Eintritt eines zukünftigen Ereignisses abhängt (Bedingung);</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">einem Vorbehalt des Widerrufs</LA></DD> </DL>oder verbunden werden mit <DL Font="normal" Type="arabic"><DT>4.</DT><DD Font="normal"><LA Size="normal">einer Bestimmung, durch die dem Begünstigten ein Tun, Dulden oder Unterlassen vorgeschrieben wird (Auflage);</LA></DD> <DT>5.</DT><DD Font="normal"><LA Size="normal">einem Vorbehalt der nachträglichen Aufnahme, Änderung oder Ergänzung einer Auflage.</LA></DD> </DL> </P><P>(3) Eine Nebenbestimmung darf dem Zweck des Verwaltungsaktes nicht zuwiderlaufen.</P></Content>
```

## Modelled subsection

Modelled: **§ 36 Abs. 1 Satz 1** (the restriction on attaching an ancillary provision to a claim-bound administrative act). Out of scope: Abs. 2 (discretionary ancillary provisions, Nr. 1 to 5 including Befristung, Bedingung, Widerrufsvorbehalt, Auflage and Auflagenvorbehalt) and Abs. 3 (no conflict with the purpose of the administrative act). These are not encoded in this cluster.

## Tatbestand → elements

| Element id | Statutory words (Abs. 1 Satz 1) | Role |
|---|---|---|
| `claim_exists` | „Ein Verwaltungsakt, auf den ein Anspruch besteht" | A1, condition of the trigger |
| `nebenbestimmung_attached` | „darf mit einer Nebenbestimmung … versehen werden" | A2, condition of the trigger |
| `legitimate_basis` | „wenn sie durch Rechtsvorschrift zugelassen ist oder wenn sie sicherstellen soll, dass die gesetzlichen Voraussetzungen des Verwaltungsaktes erfüllt werden" | A3, the single condition of `holds` (both alternatives in one element) |

The `trigger` is the conjunction `claim_exists ∧ nebenbestimmung_attached`. The norm is engaged only for a claim-bound act that carries an ancillary provision. Where either condition is absent, the verdict is `Silent`: Abs. 1 Satz 1 does not restrict that act.

`legitimate_basis` is one Boolean element. It is true when the provision is permitted by a statute (first alternative) or when it is meant to ensure that the statutory requirements of the act are met (second alternative). The two alternatives are not separate elements. Separate elements would require a disjunction in `holds`, which would make a single flip of one alternative leave the verdict unchanged.

No element carries a number. The slice states no threshold, so no integer kind is used.

## Verdict rule

- `Silent`: `claim_exists` is false, or `nebenbestimmung_attached` is false. Abs. 1 Satz 1 is not engaged.
- `Holds`: the trigger holds and `legitimate_basis` is true.
- `Negated`: the trigger holds and `legitimate_basis` is false.

The legal consequence (that the act may or may not be provided with the provision) is not an input. `Holds` means that the attachment satisfies the requirement of Abs. 1 Satz 1.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no claim-bound act with an ancillary provision (`Silent`).
- `negated_witness`: claim-bound act with an ancillary provision and no legitimate basis (`Negated`).
- `holds_witness`: claim-bound act with an ancillary provision and a legitimate basis (`Holds`).
- `boundary_witness`: the two inputs above differ only in `legitimate_basis`, and their verdicts differ (`Negated` versus `Holds`).
- `holds_requires_all_elements` and `silent_requires_no_engagement` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures. The base vector is `Holds`. Each single-element flip is an isolated case: `legitimate_basis` flipped gives `Negated`; `claim_exists` and `nebenbestimmung_attached` flipped give `Silent`.

## Opposing Seats

`seats/behoerde.json` (issuing authority) and `seats/adressat.json` (addressee) each map the three core fields. The question for `legitimate_basis` covers both statutory alternatives: permission by statute, and securing the statutory requirements.

## Scope Limits

- Abs. 2 (discretionary provisions, Nr. 1 to 5) is out of scope. Its alternatives are not modelled here.
- Abs. 3 (no conflict with the purpose of the act) is out of scope.
- Whether a provision has been validly attached, and whether the act is otherwise lawful, are separate questions and are not decided here.
- The claim-bound scope of Abs. 1 is taken as a Boolean input (`claim_exists`). Whether a claim exists is not determined by this cluster.

## Contested Doctrine (*Streitstand*)

No recognized split is recorded for this cluster. Recording any split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
