# StGB § 266 — Untreue

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 266, 678820, 679439, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>(1) Wer die ihm durch Gesetz, behördlichen Auftrag oder Rechtsgeschäft eingeräumte Befugnis, über fremdes Vermögen zu verfügen oder einen anderen zu verpflichten, mißbraucht oder die ihm kraft Gesetzes, behördlichen Auftrags, Rechtsgeschäfts oder eines Treueverhältnisses obliegende Pflicht, fremde Vermögensinteressen wahrzunehmen, verletzt und dadurch dem, dessen Vermögensinteressen er zu betreuen hat, Nachteil zufügt, wird mit Freiheitsstrafe bis zu fünf Jahren oder mit Geldstrafe bestraft.</P><P>(2) § 243 Abs. 2 und die §§ 247, 248a und 263 Abs. 3 gelten entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: § 266 **Abs. 1** (both alternatives of the first sentence, combined). Out of scope: Abs. 2 (reference to § 243 Abs. 2, §§ 247, 248a and 263 Abs. 3), the penalty range of Abs. 1, and any question of intent, proof or sentencing.

## Element mapping

| Element id | Kind | Words of the slice | Statutory role |
|---|---|---|---|
| `power_or_duty` (trigger) | BOOL | "die ihm durch Gesetz, behördlichen Auftrag oder Rechtsgeschäft eingeräumte Befugnis, über fremdes Vermögen zu verfügen oder einen anderen zu verpflichten" or "die ihm kraft Gesetzes, behördlichen Auftrags, Rechtsgeschäfts oder eines Treueverhältnisses obliegende Pflicht, fremde Vermögensinteressen wahrzunehmen" | E1: the actor holds either the Befugnis or the Pflicht (both alternatives are one condition) |
| `misuse_or_breach` | BOOL | "mißbraucht" (Befugnis) or "verletzt" (Pflicht) | E2: the actor misuses the Befugnis or breaches the Pflicht (both alternatives are one condition) |
| `damage_to_principal` | BOOL | "dadurch dem, dessen Vermögensinteressen er zu betreuen hat, Nachteil zufügt" | E3: the conduct thereby causes a disadvantage to the person whose asset interests are to be safeguarded |

Integer elements: none. The slice states no numeric threshold in Abs. 1 that is a condition of the offence.

## Verdict rule

- **Silent:** `power_or_duty` is false. The norm is not engaged.
- **Holds:** `power_or_duty`, `misuse_or_breach` and `damage_to_principal` are all true.
- **Negated:** `power_or_duty` is true and at least one of `misuse_or_breach` or `damage_to_principal` is false.

## Witnesses

`core.lean`:
- `silent_witness`: no power or duty (all false).
- `negated_witness`: power or duty and misuse or breach, but no disadvantage.
- `holds_witness`: all three conditions.
- `boundary_witness`: `damage_to_principal` flipped from false to true, Negated becomes Holds.
- `holds_requires_all_elements` and `silent_requires_no_power_or_duty` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

`seats/anklage.json` (prosecution) and `seats/beschuldigte.json` (accused person) map the same three core fields. Each seat question covers both alternatives of E1 (Befugnis and Pflicht) and both alternatives of E2 (mißbraucht and verletzt).

## Tests

`tests/mirror_cases.json` holds six cases: Holds (C1), three isolated flips of C1, one per element (C2 misuse, C3 damage, C4 power or duty), and two further vectors (C5 Negated, C6 Silent).

## Scope and context

The conditions are modelled as written in the slice. Whether a given conduct meets them is a question the cluster does not decide; the cluster records only the Boolean inputs. No doctrinal split (*Streitstand*) is recorded in `registers/forks.json` by this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
