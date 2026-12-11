# ZPO § 256 — Feststellungsklage

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 256, 390787, 391603, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Auf Feststellung des Bestehens oder Nichtbestehens eines Rechtsverhältnisses, auf Anerkennung einer Urkunde oder auf Feststellung ihrer Unechtheit kann Klage erhoben werden, wenn der Kläger ein rechtliches Interesse daran hat, dass das Rechtsverhältnis oder die Echtheit oder Unechtheit der Urkunde durch richterliche Entscheidung alsbald festgestellt werde.</P><P>(2) Bis zum Schluss derjenigen mündlichen Verhandlung, auf die das Urteil ergeht, kann der Kläger durch Erweiterung des Klageantrags, der Beklagte durch Erhebung einer Widerklage beantragen, dass ein im Laufe des Prozesses streitig gewordenes Rechtsverhältnis, von dessen Bestehen oder Nichtbestehen die Entscheidung des Rechtsstreits ganz oder zum Teil abhängt, durch richterliche Entscheidung festgestellt werde.</P></Content>
```

## Tatbestand → elements

Modelled subsection: `§ 256 Abs. 1` (Feststellungsklage). The other subsection, `§ 256 Abs. 2` (Erweiterung des Klageantrags und Widerklage zur Feststellung eines im Prozess streitig gewordenen Rechtsverhältnisses), is out of scope and is not modelled.

| Element id | Kind | Statute words (from the slice) | Role |
|---|---|---|---|
| `claim_on_relation_or_document` | BOOL | "Auf Feststellung des Bestehens oder Nichtbestehens eines Rechtsverhältnisses, auf Anerkennung einer Urkunde oder auf Feststellung ihrer Unechtheit kann Klage erhoben werden" | Trigger. Silent when false. |
| `plaintiff_legal_interest` | BOOL | "wenn der Kläger ein rechtliches Interesse daran hat, dass das Rechtsverhältnis oder die Echtheit oder Unechtheit der Urkunde durch richterliche Entscheidung alsbald festgestellt werde" | Required element of `holds`. |

No element is numeric: the slice states no amount, period or count, so no integer element is used.

## Verdict rule

- `Silent`: `claim_on_relation_or_document` is false. The norm is not engaged.
- `Holds`: `claim_on_relation_or_document` is true and `plaintiff_legal_interest` is true. Holds is `all` of both elements.
- `Negated`: `claim_on_relation_or_document` is true and `plaintiff_legal_interest` is false.

The trigger is the first element. Holds is the combination `all [claim_on_relation_or_document, plaintiff_legal_interest]`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the same declaratory claim, with the legal interest false (`Negated`) versus true (`Holds`). The two inputs differ in one element only.
- `holds_requires_all_elements` and `silent_requires_no_claim` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter) both map the two core fields. `tests/mirror_cases.json` holds six fixtures covering Holds, Negated and Silent, including the boundary pair C1 and C2.

## Scope limits

- `§ 256 Abs. 2` is out of scope.
- Whether a *Rechtsverhältnis* exists, and whether a document is genuine, are not decided here. They are Boolean inputs only.
- The phrase "alsbald" is taken as part of the legal-interest element and is not split out.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
