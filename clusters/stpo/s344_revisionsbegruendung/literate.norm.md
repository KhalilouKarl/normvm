# StPO § 344 — Revisionsbegründung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stpo, § 344, 744618, 745075, c2ee21be59fb0cabc9570e8f5577fa1a105acce6b59e7689a4bb5e324ea393f9) -->
```xml-slice
<Content><P>(1) Der Beschwerdeführer hat die Erklärung abzugeben, inwieweit er das Urteil anfechte und dessen Aufhebung beantrage (Revisionsanträge), und die Anträge zu begründen.</P><P>(2) Aus der Begründung muß hervorgehen, ob das Urteil wegen Verletzung einer Rechtsnorm über das Verfahren oder wegen Verletzung einer anderen Rechtsnorm angefochten wird. Ersterenfalls müssen die den Mangel enthaltenden Tatsachen angegeben werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 344 Abs. 1** (Revisionserklärung und Begründung der Anträge). § 344 Abs. 2 (Angabe, ob das Urteil wegen einer Verfahrensnorm oder einer anderen Rechtsnorm angefochten wird, und die den Mangel enthaltenden Tatsachen) is out of scope for this cluster.

| Element id | Slice words (Abs. 1) | Kind | Role |
|---|---|---|---|
| `judgment_contested` | „inwieweit er das Urteil anfechte“ | BOOL | trigger |
| `extent_declared` | „Erklärung abzugeben, inwieweit er das Urteil anfechte“ | BOOL | condition |
| `annulment_requested` | „dessen Aufhebung beantrage (Revisionsanträge)“ | BOOL | condition |
| `motions_reasoned` | „die Anträge zu begründen“ | BOOL | condition |

No element carries a number, so no integer kind is used.

## Verdict rule

- **`Silent`:** `judgment_contested` is false. § 344 Abs. 1 is not engaged.
- **`Holds`:** `judgment_contested`, `extent_declared`, `annulment_requested` and `motions_reasoned` all hold.
- **`Negated`:** `judgment_contested` holds but at least one of the other three conditions fails.

The rule is the same in `core.lean` (`section344Verdict`), `export.lean` (`evalVerdict`) and the Rust kernel tool `eval_tatbestand_v1`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 3 of 4 conditions (motions not reasoned, `Negated`) versus 4 of 4 (`Holds`), with the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_not_contested` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures: one `Holds`, two `Silent` (all false, and the trigger flipped alone), and four `Negated` (one per condition flipped alone, and a contested judgment with no other condition met).

## Opposing seats

`seats/party_a.json` (Beschwerdeführer) and `seats/party_b.json` (Gegenseite) both map the four core fields under different wording.

## Scope limits

- Only § 344 Abs. 1 is modelled. The conditions of § 344 Abs. 2 (the ground of challenge and the facts that state a procedural defect) are not elements here.
- The verdict says whether the four Abs. 1 conditions are met in the input. It does not decide whether a motion is correct or whether a revision is admissible.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
