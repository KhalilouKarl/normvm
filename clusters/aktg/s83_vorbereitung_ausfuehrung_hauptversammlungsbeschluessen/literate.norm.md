# AktG § 83 — Vorbereitung und Ausführung von Hauptversammlungsbeschlüssen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 83, 163936, 164527, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Der Vorstand ist auf Verlangen der Hauptversammlung verpflichtet, Maßnahmen, die in die Zuständigkeit der Hauptversammlung fallen, vorzubereiten. Das gleiche gilt für die Vorbereitung und den Abschluß von Verträgen, die nur mit Zustimmung der Hauptversammlung wirksam werden. Der Beschluß der Hauptversammlung bedarf der Mehrheiten, die für die Maßnahmen oder für die Zustimmung zu dem Vertrag erforderlich sind.</P><P>(2) Der Vorstand ist verpflichtet, die von der Hauptversammlung im Rahmen ihrer Zuständigkeit beschlossenen Maßnahmen auszuführen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 83 Abs. 1** (Pflicht des Vorstands, auf Verlangen der Hauptversammlung Maßnahmen und Verträge vorzubereiten). Sentence 1 carries the duty and its trigger (`auf Verlangen der Hauptversammlung`) and the first alternative (`Maßnahmen, die in die Zuständigkeit der Hauptversammlung fallen`). Sentence 2 (`Das gleiche gilt für die Vorbereitung und den Abschluß von Verträgen, die nur mit Zustimmung der Hauptversammlung wirksam werden.`) is the second alternative.

Out of scope: Abs. 1 Satz 3 (`Der Beschluß der Hauptversammlung bedarf der Mehrheiten ...`), which states a majority requirement for the resolution rather than a condition of the preparation duty, and Abs. 2 (duty to execute resolutions). The consequence `ist ... verpflichtet` is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `on_hv_demand` (trigger) | BOOL | `auf Verlangen der Hauptversammlung` (Satz 1) | `onHvDemand` |
| `measure_in_hv_competence` | BOOL | `Maßnahmen, die in die Zuständigkeit der Hauptversammlung fallen` (Satz 1) | `measureInHvCompetence` |
| `contract_requires_hv_consent` | BOOL | `Verträgen, die nur mit Zustimmung der Hauptversammlung wirksam werden` (Satz 2) | `contractRequiresHvConsent` |

No element is an integer: the slice states no amount, period or count for this subsection. The two alternatives of the subject (measure or contract) are joined by `any`.

## Verdict rule

- **`Holds`:** `on_hv_demand` holds and at least one of `measure_in_hv_competence` and `contract_requires_hv_consent` holds (`holds` = `all` of the trigger and `any` of the two alternatives).
- **`Negated`:** the demand is made but neither alternative holds. Example: `factsNegated`.
- **`Silent`:** the trigger fails. The Hauptversammlung has made no demand, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS83`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same demand with the measure within competence, `Holds`, versus the same demand with the measure outside competence, `Negated`. Only `measure_in_hv_competence` differs.
- `holds_requires_demand_and_alternative`: `Holds` forces the demand and at least one alternative.
- `silent_requires_no_demand`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/aktionaer.json` (Aktionär) and `seats/vorstand.json` (Vorstand). `tests/mirror_cases.json` holds six cases: three `Holds` (both alternatives, and the isolated flip of the contract element from the base vector), one `Negated` (isolated flip of the measure element), and two `Silent` (isolated flip of the trigger, and no demand). Because the two alternatives are joined by `any`, flipping the contract element alone from the `Holds` base vector keeps the verdict `Holds`; that case is recorded as such rather than as `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how a demand is formed, the majority requirements of Abs. 1 Satz 3, the content of the measures or contracts, or the duty of Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
