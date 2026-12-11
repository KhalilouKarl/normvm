# BVFG § 99 — Pflichtverletzung von Verwaltungsangehörigen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bvfg, § 99, 54101, 54391, a85b27087d32cd86f2551399430405dc1247cb2441c0d5c0eac1187d9652f238) -->
```xml-slice
<Content><P>Mit Freiheitsstrafe bis zu fünf Jahren oder mit Geldstrafe wird bestraft, wer als Verwaltungsangehöriger bei der Durchführung dieses Gesetzes Bescheinigungen für Personen ausstellt, von denen er weiß, dass sie kein Recht auf Erteilung der Bescheinigung haben.</P></Content>
```

## Tatbestand → elements

Modelled sentence: the sole operative sentence of **§ 99** (`Mit Freiheitsstrafe bis zu fünf Jahren oder mit Geldstrafe wird bestraft, wer …`). The slice has no Absatz numbering, so the whole pinned sentence is modelled. The penalty clause (`Mit Freiheitsstrafe bis zu fünf Jahren oder mit Geldstrafe wird bestraft`) is the legal consequence and is not an input element. `Holds` means that the conditions of the sentence are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `issues_certificate` (trigger) | BOOL | `wer … Bescheinigungen für Personen ausstellt` | `issuesCertificate` |
| `official_executing_act` | BOOL | `als Verwaltungsangehöriger bei der Durchführung dieses Gesetzes` | `officialExecutingAct` |
| `knows_no_entitlement` | BOOL | `von denen er weiß, dass sie kein Recht auf Erteilung der Bescheinigung haben` | `knowsNoEntitlement` |

No element is an integer: the slice states no amount, period or count. The penalty (`Freiheitsstrafe bis zu fünf Jahren`, `Geldstrafe`) is not modelled.

## Verdict rule

- **`Holds`:** `issues_certificate`, `official_executing_act` and `knows_no_entitlement` all hold (`holds` = `all` of the three).
- **`Negated`:** a certificate is issued but the actor is not acting as an administrative official in the execution of this Act, or does not know that the recipients have no entitlement.
- **`Silent`:** no certificate is issued for a person (trigger fails). The sentence is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.BvfgS99`):
- `holds_witness`, `negated_witness`, `silent_witness` (decided by kernel evaluation).
- `boundary_witness`: the same official who issues the certificate while knowing that no entitlement exists, `Holds`, versus the same act with the knowledge condition absent, `Negated`. Only `knows_no_entitlement` differs.
- `holds_requires_all_elements`: `Holds` forces all three conditions.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/anklagebehoerde.json` (Anklagebehörde) and `seats/beschuldigter.json` (Beschuldigter). `tests/mirror_cases.json` holds eight cases, which is the complete truth table over the three elements: one `Holds` case, three isolated flips of the `Holds` vector (trigger flip gives `Silent`, the two other flips give `Negated`), and the remaining four vectors.

## Scope and limits

Out of scope: the penalty clause, the content of the Bescheinigung and the entitlement requirements that are referred to (`Recht auf Erteilung der Bescheinigung`) but not defined in this sentence, and the other sections of BVFG. The verdict only states whether the conditions of the sentence are met in the input facts. It does not model how the facts are established or any intent beyond the knowledge stated in the sentence.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
