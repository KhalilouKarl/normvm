# ZPO § 751 — Bedingungen für Vollstreckungsbeginn

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 751, 797826, 798396, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Ist die Geltendmachung des Anspruchs von dem Eintritt eines Kalendertages abhängig, so darf die Zwangsvollstreckung nur beginnen, wenn der Kalendertag abgelaufen ist.</P><P>(2) Hängt die Vollstreckung von einer dem Gläubiger obliegenden Sicherheitsleistung ab, so darf mit der Zwangsvollstreckung nur begonnen oder sie nur fortgesetzt werden, wenn die Sicherheitsleistung durch eine öffentliche oder öffentlich beglaubigte Urkunde nachgewiesen und eine Abschrift dieser Urkunde bereits zugestellt ist oder gleichzeitig zugestellt wird.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 751 Abs. 2** (Vollstreckung bei einer dem Gläubiger obliegenden Sicherheitsleistung). Abs. 1 (Kalendertag) is out of scope: its only condition beyond the trigger is the expiry of a calendar day, which gives fewer than three genuine conditions, so it is not modelled. The second sentence of Abs. 2 (the wording of the consequence `begonnen oder fortgesetzt`) is part of the consequence and is not an input.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `sicherheitsleistung_vollstreckung` (trigger) | BOOL | `Hängt die Vollstreckung von einer dem Gläubiger obliegenden Sicherheitsleistung ab` | `sicherheitsleistungVollstreckung` |
| `urkunde_nachgewiesen` | BOOL | `die Sicherheitsleistung durch eine öffentliche oder öffentlich beglaubigte Urkunde nachgewiesen` | `urkundeNachgewiesen` |
| `abschrift_zugestellt` | BOOL | `eine Abschrift dieser Urkunde bereits zugestellt ist oder gleichzeitig zugestellt wird` | `abschriftZugestellt` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`darf ... nur begonnen oder ... fortgesetzt werden`) is not an input element. `Holds` means that the conditions of Abs. 2 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `urkunde_nachgewiesen` holds and `abschrift_zugestellt` holds (`holds` = `all` of the two conditions).
- **`Negated`:** the trigger holds but the proof by a public or publicly certified document or the service of a copy is missing.
- **`Silent`:** the trigger fails. Enforcement does not depend on a security to be provided by the creditor, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS751`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with the copy served (`Holds`) versus the same facts without service of the copy (`Negated`). Only `abschrift_zugestellt` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger.json` (Vollstreckungsgläubiger) and `seats/schuldner.json` (Vollstreckungsschuldner). `tests/mirror_cases.json` holds eight cases, covering every input vector of the three elements: `Holds`, `Negated` (proof missing, service missing, both missing), `Silent` (trigger absent), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the two conditions give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model whether the security is adequate, the amount of the security, the content of the document, or the procedural consequences of a service under Abs. 2. Abs. 1 is not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
