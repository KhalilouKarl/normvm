# BGB § 611 — Vertragstypische Pflichten beim Dienstvertrag

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 611, 925782, 926060, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Durch den Dienstvertrag wird derjenige, welcher Dienste zusagt, zur Leistung der versprochenen Dienste, der andere Teil zur Gewährung der vereinbarten Vergütung verpflichtet.</P><P>(2) Gegenstand des Dienstvertrags können Dienste jeder Art sein.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 611 Absatz 1** (the duty to perform the promised services and the duty to grant the agreed remuneration). § 611 Absatz 2 is out of scope and not modelled. The `@ref` block above is the only statute text used.

Consequence (not an input): the words „verpflichtet“ and „zur Leistung der versprochenen Dienste“ / „zur Gewährung der vereinbarten Vergütung“ state what follows. They are not elements. `Holds` means that the consequence applies.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `dienstvertrag_geschlossen` | BOOL | „Durch den Dienstvertrag“ | trigger |
| `dienste_zugesagt` | BOOL | „derjenige, welcher Dienste zusagt“ | required |
| `verguetung_vereinbart` | BOOL | „der andere Teil zur Gewährung der vereinbarten Vergütung“ | required |

The slice contains no numeric threshold, period or amount. No integer element is used.

## Verdict rule

- **`Silent`:** `dienstvertrag_geschlossen` is false. No Dienstvertrag exists, so § 611 Absatz 1 is not engaged.
- **`Holds`:** `dienstvertrag_geschlossen`, `dienste_zugesagt` and `verguetung_vereinbart` are all true.
- **`Negated`:** `dienstvertrag_geschlossen` is true and at least one of `dienste_zugesagt` or `verguetung_vereinbart` is false.

Manifest: `trigger` = `dienstvertrag_geschlossen`; `holds` = `all` of the three elements.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds vector versus the same vector with `verguetung_vereinbart` false. Verdicts flip from `Holds` to `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_contract` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Seats and test cases

- `seats/dienstleistender.json` (party performing services) and `seats/dienstberechtigter.json` (party receiving services). Each maps the three element ids.
- `tests/mirror_cases.json` holds six cases with distinct input vectors: Holds (all true), Negated (contract, no promise, no remuneration), Silent (no contract), and one isolated flip of each element from the Holds vector (contract removed gives Silent; promise removed gives Negated; remuneration removed gives Negated).

## Scope limits

- Only § 611 Absatz 1 is modelled. Other subsections of § 611 and all other provisions of the BGB are out of scope.
- The elements are factual conditions the user supplies. They are not findings about any real contract.
- The model does not decide whether a contract was validly concluded, what the remuneration is, or what services are owed beyond the promise.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
