# ZPO § 920 — Arrestgesuch

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 920, 1092013, 1092339, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Das Gesuch soll die Bezeichnung des Anspruchs unter Angabe des Geldbetrages oder des Geldwertes sowie die Bezeichnung des Arrestgrundes enthalten.</P><P>(2) Der Anspruch und der Arrestgrund sind glaubhaft zu machen.</P><P>(3) Das Gesuch kann vor der Geschäftsstelle zu Protokoll erklärt werden.</P></Content>
```

## Modelled subsection

Only § 920 Abs. 1 is modelled: the content the application `soll` contain. Abs. 2 (Glaubhaftmachung of claim and Arrestgrund) and Abs. 3 (Erklärung zu Protokoll der Geschäftsstelle) are out of scope and are not inputs of this cluster.

## Tatbestand → elements

Mapping from the verbatim Abs. 1 sentence (`Das Gesuch soll die Bezeichnung des Anspruchs unter Angabe des Geldbetrages oder des Geldwertes sowie die Bezeichnung des Arrestgrundes enthalten.`) to the elements of `manifest.json` `tatbestand.elements`:

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `application_filed` | BOOL | `Das Gesuch` (Abs. 1 Satz 1, the application as subject of the sentence) | trigger |
| `claim_stated` | BOOL | `die Bezeichnung des Anspruchs unter Angabe des Geldbetrages oder des Geldwertes` | condition |
| `arrest_ground_stated` | BOOL | `die Bezeichnung des Arrestgrundes` | condition |

`application_filed` is the trigger: without an application the norm is not engaged. The two content elements are the designations the sentence lists, joined by `sowie`.

## Verdict rule

- **`Silent`:** `application_filed` is false. § 920 Abs. 1 is not engaged.
- **`Holds`:** `application_filed`, `claim_stated` and `arrest_ground_stated` all hold. The application contains the content that Abs. 1 requires.
- **`Negated`:** `application_filed` holds and at least one of `claim_stated` or `arrest_ground_stated` fails.

`Holds` states only that the designations required by Abs. 1 are present. It does not say whether the claim exists, whether the Arrestgrund is established, or whether an Arrest is ordered. Those questions belong to Abs. 2 and to the court decision, and are out of scope.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no application filed.
- `negated_witness`: application filed, claim designation missing.
- `holds_witness`: application filed, both designations present.
- `boundary_witness`: the two inputs `factsComplete` and `factsIncomplete` differ only in `claimStated`, and their verdicts are `Holds` and `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_filing` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness` for `evalVerdict`.

## Opposing seats

`seats/antragsteller.json` (applicant, creditor) and `seats/antragsgegner.json` (respondent, debtor) map the same three core fields (`application_filed`, `claim_stated`, `arrest_ground_stated`) under their own wording. `tests/mirror_cases.json` holds six fixtures covering Holds, Negated (three variants) and Silent (two variants).

## Scope limits

- Abs. 2 and Abs. 3 of § 920 are not modelled.
- No amount is modelled as an integer. The statute states no number, and `claim_stated` records only whether a monetary amount or value is designated, not its size.
- Whether a designation is sufficient in substance is not decided. The element records only whether the designation is present.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
