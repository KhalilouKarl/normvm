# BGB § 9 — Wohnsitz eines Soldaten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 9, 49271, 49629, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Ein Soldat hat seinen Wohnsitz am Standort. Als Wohnsitz eines Soldaten, der im Inland keinen Standort hat, gilt der letzte inländische Standort.</P><P>(2) Diese Vorschriften finden keine Anwendung auf Soldaten, die nur auf Grund der Wehrpflicht Wehrdienst leisten oder die nicht selbständig einen Wohnsitz begründen können.</P></Content>
```

## Modelled subsection

This cluster models **§ 9 Abs. 1 Satz 2** together with the exception of Abs. 2: a soldier without a domestic garrison is treated as domiciled at the last domestic garrison. Abs. 1 Satz 1 is left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("gilt der letzte inländische Standort") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `kein_inlandsstandort` (trigger) | BOOL | "der im Inland keinen Standort hat" | The soldier has no garrison in Germany. If false the verdict is `Silent`. |
| `nur_wehrpflicht` | BOOL | "nur auf Grund der Wehrpflicht Wehrdienst leisten" | Exception of Abs. 2: the soldier serves only because of conscription. |
| `nicht_wohnsitzfaehig` | BOOL | "nicht selbständig einen Wohnsitz begründen können" | Exception of Abs. 2: the soldier lacks the capacity to establish a domicile independently. |

## Verdict rule

- **`Silent`:** the trigger `kein_inlandsstandort` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and not (`nur_wehrpflicht` or `nicht_wohnsitzfaehig`) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/soldat.json` (Soldier) and `seats/dritter.json` (Third party) map the same 3 core fields.

## Scope limits

- Only Abs. 1 Satz 2 with the Abs. 2 exceptions is modelled.
- Which garrison was the last domestic one is not decided.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
