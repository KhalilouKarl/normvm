# StGB § 20 — Schuldunfähigkeit wegen seelischer Störungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 20, 117454, 117787, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>Ohne Schuld handelt, wer bei Begehung der Tat wegen einer krankhaften seelischen Störung, wegen einer tiefgreifenden Bewußtseinsstörung oder wegen einer Intelligenzminderung oder einer schweren anderen seelischen Störung unfähig ist, das Unrecht der Tat einzusehen oder nach dieser Einsicht zu handeln.</P></Content>
```

## Modelled subsection

§ 20 has no Absatz numbering; the slice is one sentence. The modelled operative rule is that whole sentence. Nothing outside it is modelled. The consequence phrase at the start ("Ohne Schuld handelt") is not an element; the verdict `Holds` already means that the consequence applies.

## Tatbestand → elements

| Element id | Statutory words in the slice | Kind | Role |
|---|---|---|---|
| `bei_tatbegehung` | "bei Begehung der Tat" | BOOL | condition (E1) |
| `eingangsmerkmal` | "einer krankhaften seelischen Störung", "einer tiefgreifenden Bewußtseinsstörung", "einer Intelligenzminderung", "einer schweren anderen seelischen Störung" (four alternatives, one element) | BOOL | trigger (E2) |
| `wegen_eingangsmerkmal` | "wegen" (causal link from the disorder to the incapacity) | BOOL | condition (E3) |
| `einsicht_oder_steuerung_unfaehig` | "unfähig ist, das Unrecht der Tat einzusehen oder nach dieser Einsicht zu handeln" (two alternatives, one element) | BOOL | condition (E4) |

Design notes:
- The four disorder alternatives sit in one BOOL, so each isolated flip changes one legal condition and not one alternative of a disjunction.
- The two incapacity alternatives ("einzusehen" or "zu handeln") sit in one BOOL for the same reason. Under the rule as written, either alternative suffices.
- The statute states no number, so the cluster has no integer element.

## Three-valued verdict

- **Trigger:** `eingangsmerkmal` false → `Silent` (the norm is not engaged).
- **Holds:** `eingangsmerkmal` true and `bei_tatbegehung`, `wegen_eingangsmerkmal` and `einsicht_oder_steuerung_unfaehig` all true → `Holds`.
- **Negated:** `eingangsmerkmal` true and at least one of the other three false → `Negated`.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StgbS20`):
- `silent_witness` (no disorder), `negated_witness` (disorder without causal link), `holds_witness` (all four elements).
- `boundary_witness`: the same act with only `wegen_eingangsmerkmal` flipped moves the verdict from `Holds` to `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_disorder` as structural lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Tests

`tests/mirror_cases.json` holds six cases: the Holds vector, one isolated flip per element (Negated for E1, E3, E4; Silent for the trigger E2), and the all-false vector (Silent).

## Scope limits

- Only § 20 is modelled. Verminderte Schuldfähigkeit is a separate norm (§ 21) with its own cluster and is out of scope here.
- The slice states no thresholds, durations or amounts, so no integer element is modelled.
- Whether a given disorder falls under the four alternatives is an expert-evaluation question. The element records the answer as a Boolean input and does not decide it.
- The causal wording "wegen" and the reading of "einsehen" and "handeln" are doctrinal points. This cluster takes them as Boolean inputs and does not decide them.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
