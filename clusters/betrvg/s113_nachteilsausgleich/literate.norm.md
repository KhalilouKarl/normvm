# BetrVG § 113 — Nachteilsausgleich

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 113, 204594, 205491, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>(1) Weicht der Unternehmer von einem Interessenausgleich über die geplante Betriebsänderung ohne zwingenden Grund ab, so können Arbeitnehmer, die infolge dieser Abweichung entlassen werden, beim Arbeitsgericht Klage erheben mit dem Antrag, den Arbeitgeber zur Zahlung von Abfindungen zu verurteilen; § 10 des Kündigungsschutzgesetzes gilt entsprechend.</P><P>(2) Erleiden Arbeitnehmer infolge einer Abweichung nach Absatz 1 andere wirtschaftliche Nachteile, so hat der Unternehmer diese Nachteile bis zu einem Zeitraum von zwölf Monaten auszugleichen.</P><P>(3) Die Absätze 1 und 2 gelten entsprechend, wenn der Unternehmer eine geplante Betriebsänderung nach § 111 durchführt, ohne über sie einen Interessenausgleich mit dem Betriebsrat versucht zu haben, und infolge der Maßnahme Arbeitnehmer entlassen werden oder andere wirtschaftliche Nachteile erleiden.</P></Content>
```

## Tatbestand → elements

This cluster models **§ 113 Abs. 2** only. Abs. 1 (Klage vor dem Arbeitsgericht auf Abfindungen) and Abs. 3 (Betriebsänderung nach § 111 ohne Interessenausgleich-Versuch) are out of scope and are not modelled here.

Abs. 2 contains three conditions. Its first condition refers to Abs. 1 (`Abweichung nach Absatz 1`), so the deviation condition is taken from Abs. 1 as cited.

| Element id | Kind | Statutory words (verbatim fragments of the slice) |
|---|---|---|
| `deviation` (E1, trigger) | BOOL | "Weicht der Unternehmer von einem Interessenausgleich über die geplante Betriebsänderung ohne zwingenden Grund ab" (Abs. 1, referred to in Abs. 2 as "eine Abweichung nach Absatz 1") |
| `economic_disadvantage` (E2) | BOOL | "Erleiden Arbeitnehmer infolge einer Abweichung nach Absatz 1 andere wirtschaftliche Nachteile" |
| `within_twelve_months` (E3) | BOOL | "bis zu einem Zeitraum von zwölf Monaten" |

Element notes:
- `deviation` is the trigger. When it is false the norm is not engaged, and the verdict is `Silent`.
- `economic_disadvantage` covers the words "andere wirtschaftliche Nachteile" and the causal link "infolge" to the deviation.
- `within_twelve_months` is recorded as a BOOL because the period is stated in months. The kernel has no month kind, and the cluster does not count months as an integer. The condition is "Nachteile fallen in den Zeitraum von bis zu zwölf Monaten".

The words "so hat der Unternehmer diese Nachteile ... auszugleichen" state the legal consequence. They are not an element. `Holds` already means that the consequence applies.

## Verdict rule

- **`Silent`:** `deviation` is false. § 113 Abs. 2 is not engaged.
- **`Holds`:** `deviation` is true and `economic_disadvantage` and `within_twelve_months` are both true.
- **`Negated`:** `deviation` is true and at least one of `economic_disadvantage` and `within_twelve_months` is false.

## Witnesses

`core.lean` (namespace `NormVM.Clusters.BetrvgS113`):
- `silent_witness`: no deviation, verdict `Silent`.
- `negated_witness`: deviation without economic disadvantage, verdict `Negated`.
- `holds_witness`: deviation, disadvantage within twelve months, verdict `Holds`.
- `boundary_witness`: the `Holds` input and the `Negated` input differ only in `economic_disadvantage`, and the verdicts differ.
- `holds_requires_all_elements` and `silent_requires_no_deviation` as structural lemmas.

`export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/arbeitnehmer.json` (employee, claimant) and `seats/unternehmer.json` (employer, defendant) map the three core fields. Each element has one seat question per seat.

## Scope limits

- Only § 113 Abs. 2 is modelled. The consequence of the disadvantage (compensation duty) is not an element.
- The content of "zwingender Grund" and "wirtschaftliche Nachteile" is not defined here. Each is a Boolean input.
- No doctrinal split (*Streitstand*) is recorded in this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
