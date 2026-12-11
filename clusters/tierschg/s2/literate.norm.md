# TierSchG § 2 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tierschg, § 2, 3312, 4037, 97f1c4bf8cf136d3e5646dfa27a911e8d8df0e7dce8729f48e4642db90b93c1c) -->
```xml-slice
<Content><P>Wer ein Tier hält, betreut oder zu betreuen hat, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">muss das Tier seiner Art und seinen Bedürfnissen entsprechend angemessen ernähren, pflegen und verhaltensgerecht unterbringen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">darf die Möglichkeit des Tieres zu artgemäßer Bewegung nicht so einschränken, dass ihm Schmerzen oder vermeidbare Leiden oder Schäden zugefügt werden,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">muss über die für eine angemessene Ernährung, Pflege und verhaltensgerechte Unterbringung des Tieres erforderlichen Kenntnisse und Fähigkeiten verfügen.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: the single operative sentence of `§ 2` in the slice above, with its three numbered duties (Nr. 1 to Nr. 3). The slice contains no other subsection, so no other part of § 2 is modelled here. The trigger is the lead-in clause `Wer ein Tier hält, betreut oder zu betreuen hat`.

The model describes conditions only. Each Boolean element records whether one stated condition holds for one person and one animal. The legal consequence of the sentence is not an input.

| Element id | Kind | Slice words | Role |
|---|---|---|---|
| `holds_or_cares_for_animal` | BOOL | `Wer ein Tier hält, betreut oder zu betreuen hat` | trigger |
| `appropriate_nutrition_care_housing` | BOOL | `muss das Tier seiner Art und seinen Bedürfnissen entsprechend angemessen ernähren, pflegen und verhaltensgerecht unterbringen` (Nr. 1) | condition |
| `movement_not_restricted_to_harm` | BOOL | `darf die Möglichkeit des Tieres zu artgemäßer Bewegung nicht so einschränken, dass ihm Schmerzen oder vermeidbare Leiden oder Schäden zugefügt werden` (Nr. 2) | condition, true when the restriction does not reach that threshold |
| `required_knowledge_skills` | BOOL | `muss über die für eine angemessene Ernährung, Pflege und verhaltensgerechte Unterbringung des Tieres erforderlichen Kenntnisse und Fähigkeiten verfügen` (Nr. 3) | condition |

The slice states no numbers, so all four elements are BOOL. No integer kind (`EUR_CENTS`, `DAYS`, `BPS`) is used.

## Verdict rule

- **`Silent`:** `holds_or_cares_for_animal` is false. The trigger is absent and the sentence is not engaged.
- **`Holds`:** the trigger holds and `appropriate_nutrition_care_housing`, `movement_not_restricted_to_harm` and `required_knowledge_skills` all hold.
- **`Negated`:** the trigger holds and at least one of the three conditions fails.

Here `Holds` means that the stated conditions are all satisfied in the given facts. It is not a finding that any person is liable.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.TierschgS2`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: two keepers that differ only in `required_knowledge_skills` (false gives `Negated`, true gives `Holds`).
- `holds_requires_all_elements` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/halter.json` (animal keeper or carer) and `seats/behoerde.json` (competent authority) map the same four core fields. Each seat question covers every alternative of its element: `hält`, `betreut` and `zu betreuen hat`; `ernähren`, `pflegen` and `verhaltensgerecht unterbringen`; `Schmerzen`, `vermeidbare Leiden` and `Schäden`; `Kenntnisse` and `Fähigkeiten`.

## Test vectors

`tests/mirror_cases.json` holds eight fixtures. They include one Holds vector, one Silent base vector and Negated base vector, a Silent vector with other conditions met, and one isolated flip per element from the Holds vector (trigger flip gives Silent, each Nr. 1 to Nr. 3 flip gives Negated).

## Scope limits

- Only the operative sentence of § 2 with Nr. 1 to Nr. 3 is modelled. The slice does not contain further subsections.
- The elements are formal Booleans. The model does not decide how a concrete situation is to be classified under `angemessen`, `artgemäß`, `vermeidbar` or `erforderlich`. Those judgments are inputs.
- No threshold numbers are stated in the slice, so no boundary witness uses an integer.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
