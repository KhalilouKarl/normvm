# ZPO § 97 — Rechtsmittelkosten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 97, 223166, 223555, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Die Kosten eines ohne Erfolg eingelegten Rechtsmittels fallen der Partei zur Last, die es eingelegt hat.</P><P>(2) Die Kosten des Rechtsmittelverfahrens sind der obsiegenden Partei ganz oder teilweise aufzuerlegen, wenn sie auf Grund eines neuen Vorbringens obsiegt, das sie in einem früheren Rechtszug geltend zu machen imstande war.</P><P>(3) (weggefallen)</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 97 Abs. 1** (Satz 1 of the slice, "Die Kosten eines ohne Erfolg eingelegten Rechtsmittels fallen der Partei zur Last, die es eingelegt hat."). Out of scope: § 97 Abs. 2 (costs of a Rechtsmittelverfahren where a party wins on new submissions) and § 97 Abs. 3 (`(weggefallen)`, no text).

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `rechtsmittel_eingelegt` | "eines ... eingelegten Rechtsmittels" | BOOL | trigger: the norm is engaged only when a Rechtsmittel is filed |
| `ohne_erfolg` | "ohne Erfolg eingelegten" | BOOL | holds: the Rechtsmittel is unsuccessful |
| `partei_hat_eingelegt` | "der Partei zur Last, die es eingelegt hat" | BOOL | holds: the party bearing the costs is the one that filed |

The model uses three BOOL elements. The slice states no numeric threshold, so no integer element is declared.

## Verdict rule

- `trigger` = `rechtsmittel_eingelegt`. When it is false the verdict is `Silent`.
- `holds` = `all` of `ohne_erfolg` and `partei_hat_eingelegt`. When the trigger is true and both hold the verdict is `Holds`.
- Otherwise, with the trigger true and at least one holds element false, the verdict is `Negated`.

The Lean function `NormVM.Clusters.ZpoS97.Export.evalVerdict` takes the three elements in the order above. `scripts/verify_tatbestand.py` checks it against the Rust kernel `eval_tatbestand_v1` on an exhaustive Boolean sweep.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no Rechtsmittel filed.
- `negated_witness`: own Rechtsmittel that was successful (`ohne_erfolg` false).
- `holds_witness`: own Rechtsmittel that failed, filed by the party itself.
- `boundary_witness`: flipping `ohne_erfolg` alone moves `Holds` to `Negated`; flipping `rechtsmittel_eingelegt` alone moves `Holds` to `Silent`.
- `holds_requires_all_elements` and `silent_requires_no_appeal` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/rechtsmittelfuehrer.json` (party filing the Rechtsmittel) and `seats/gegenpartei.json` (opposing party) project the same three core fields under different terminology. `tests/mirror_cases.json` holds six fixtures covering `Holds`, `Negated` and `Silent`.

## Scope limits

- Only § 97 Abs. 1 is modelled. Abs. 2 (obsiegende Partei, neues Vorbringen) is not encoded.
- The slice does not define "Rechtsmittel", "erfolglos" or "Partei". These are taken as Boolean inputs and are not decided here.
- Cost amounts, cost ceilings and the content of the cost decision are outside the model.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
