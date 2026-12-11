# VwGO § 43 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 43, 42330, 42874, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Durch Klage kann die Feststellung des Bestehens oder Nichtbestehens eines Rechtsverhältnisses oder der Nichtigkeit eines Verwaltungsakts begehrt werden, wenn der Kläger ein berechtigtes Interesse an der baldigen Feststellung hat (Feststellungsklage).</P><P>(2) Die Feststellung kann nicht begehrt werden, soweit der Kläger seine Rechte durch Gestaltungs- oder Leistungsklage verfolgen kann oder hätte verfolgen können. Dies gilt nicht, wenn die Feststellung der Nichtigkeit eines Verwaltungsakts begehrt wird.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 43 Abs. 2** (Ausschluss der Feststellungsklage, soweit eine Gestaltungs- oder Leistungsklage möglich ist oder war, mit Ausnahme der Nichtigkeitsfeststellung eines Verwaltungsakts). Sentence 1 carries the condition (`Die Feststellung kann nicht begehrt werden, soweit der Kläger seine Rechte durch Gestaltungs- oder Leistungsklage verfolgen kann oder hätte verfolgen können.`). Sentence 2 carries the exception (`Dies gilt nicht, wenn die Feststellung der Nichtigkeit eines Verwaltungsakts begehrt wird.`).

Out of scope: Abs. 1 (the Feststellungsklage itself, including the berechtigtes Interesse an der baldigen Feststellung). Abs. 1 has only two conditions, which do not yield six distinct test vectors, so it was not modelled as the operative rule. The Feststellungsklage named in Abs. 2 enters only through the trigger element `feststellung_begehrt`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `feststellung_begehrt` (trigger) | BOOL | `Die Feststellung` (Abs. 2 Satz 1, referring to the Feststellung in Abs. 1) | `feststellungBegehrt` |
| `rechte_durch_leistung_oder_gestaltung` | BOOL | `soweit der Kläger seine Rechte durch Gestaltungs- oder Leistungsklage verfolgen kann oder hätte verfolgen können` | `rechteDurchLeistungOderGestaltung` |
| `nichtigkeit_va_begehrt` | BOOL | `Dies gilt nicht, wenn die Feststellung der Nichtigkeit eines Verwaltungsakts begehrt wird` (Ausnahme, Satz 2) | `nichtigkeitVaBegehrt` |

No element is an integer: the slice states no amount, period or count. The consequence (`kann nicht begehrt werden`) is not an input element. `Holds` means that the conditions of Abs. 2 Satz 1 are met and the Satz 2 exception does not apply.

Element 2 covers both alternatives named in Satz 1 (Gestaltungsklage and Leistungsklage) and the past alternative (`hätte verfolgen können`) in one Boolean fact, so that the seat questions match the single core field.

## Verdict rule

- **`Holds`:** `feststellung_begehrt` holds, `rechte_durch_leistung_oder_gestaltung` holds, and `nichtigkeit_va_begehrt` does not hold (`holds` = `all` of the trigger, the subsidiarity condition and `not` of the exception).
- **`Negated`:** the trigger holds but the subsidiarity condition fails, or the Satz 2 exception applies. Example: `Negated` with the exception present (`factsExcluded`).
- **`Silent`:** the trigger fails. No determination is sought, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS43`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same request with the subsidiarity condition and no exception, `Holds`, versus the same request with the Satz 2 exception present, `Negated`. Only `nichtigkeit_va_begehrt` differs.
- `holds_requires_all_elements`: `Holds` forces the determination sought, the subsidiarity condition and the absence of the exception.
- `silent_requires_no_determination`: `Silent` is reached only when no determination is sought.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagte_behoerde.json` (Beklagte, Behörde). Each seat asks about both alternatives of Satz 1 and about the Satz 2 exception.

`tests/mirror_cases.json` holds seven cases: `Holds`; `Negated` with the Satz 2 exception; `Negated` without the subsidiarity condition; `Silent` with no determination sought; `Silent` with the trigger absent and the exception present; `Negated` with multiple failures; and an isolated trigger flip from the `Holds` vector (`Silent`). The `Holds` vector flipped per element gives `Negated` (exception), `Negated` (subsidiarity) and `Silent` (trigger), and these three are all present in the set. No two inputs are identical.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model whether a subsidiary action is in fact available or was available, how the facts are established, whether the Feststellungsklage under Abs. 1 is admissible in other respects (such as the berechtigtes Interesse an der baldigen Feststellung), or the procedural consequences of a finding under Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
