# ZPO § 39 — Zuständigkeit infolge rügeloser Verhandlung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 39, 165990, 166271, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Die Zuständigkeit eines Gerichts des ersten Rechtszuges wird ferner dadurch begründet, dass der Beklagte, ohne die Unzuständigkeit geltend zu machen, zur Hauptsache mündlich verhandelt. Dies gilt nicht, wenn die Belehrung nach § 504 unterblieben ist.</P></Content>
```

## Tatbestand → elements

Modelled rule: **§ 39 Satz 1** (Zuständigkeit eines Gerichts des ersten Rechtszuges durch rügelose mündliche Verhandlung des Beklagten zur Hauptsache). The consequence (`wird ... begründet`) is not an input element. The second sentence (`Dies gilt nicht, wenn die Belehrung nach § 504 unterblieben ist.`) is modelled as the Boolean exception `belehrung_504_unterblieben`. The reference to § 504 is only a cross-reference; its content is not modelled. The § 39 text contains no numeric thresholds, so every element is BOOL.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `beklagter_hauptsache_muendlich` (trigger) | BOOL | `der Beklagte, ... zur Hauptsache mündlich verhandelt` | `beklagterHauptsacheMuendlich` |
| `unzustaendigkeit_gerugt` | BOOL | `ohne die Unzuständigkeit geltend zu machen` (negated in `holds`) | `unzustaendigkeitGerugt` |
| `belehrung_504_unterblieben` | BOOL | `Dies gilt nicht, wenn die Belehrung nach § 504 unterblieben ist.` (exception, negated in `holds`) | `belehrung504Unterblieben` |

## Verdict rule

- **`Holds`:** the trigger holds, the defendant did not raise the lack of jurisdiction, and the instruction under § 504 was not omitted (`holds` = trigger `and` `not` of the two negative elements).
- **`Negated`:** the trigger holds, but the lack of jurisdiction was raised or the exception applies.
- **`Silent`:** the trigger fails. The defendant did not negotiate the main matter orally, so § 39 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS39`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same oral hearing without a raised objection and without the exception, `Holds`, versus the same case with the lack of jurisdiction raised, `Negated`. Only `unzustaendigkeitGerugt` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and the absence of both negative elements.
- `silent_requires_no_appeal_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds seven distinct input vectors: `Holds`, `Negated` (objection raised, exception present, and both), `Silent` (trigger absent, with and without the other facts), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

Only Satz 1 and the exception sentence of § 39 are modelled. Other subsections of § 39 and the content of § 504 are out of scope. The verdict only states whether the conditions of § 39 Satz 1 are met in the input facts. It does not model how the facts are established, whether a Belehrung was given, or the consequences for the court's jurisdiction beyond the statutory wording.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
