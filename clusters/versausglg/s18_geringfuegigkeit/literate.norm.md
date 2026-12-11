# VersAusglG § 18 — Geringfügigkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(versausglg, § 18, 33553, 34178, b3b278f690226ba1419b2038a126a9581726121d4cff0d922a60f914fe333866) -->
```xml-slice
<Content><P>(1) Das Familiengericht soll beiderseitige Anrechte gleicher Art nicht ausgleichen, wenn die Differenz ihrer Ausgleichswerte gering ist.</P><P>(2) Einzelne Anrechte mit einem geringen Ausgleichswert soll das Familiengericht nicht ausgleichen.</P><P>(3) Ein Wertunterschied nach Absatz 1 oder ein Ausgleichswert nach Absatz 2 ist gering, wenn er am Ende der Ehezeit bei einem Rentenbetrag als maßgeblicher Bezugsgröße höchstens 1 Prozent, in allen anderen Fällen als Kapitalwert höchstens 120 Prozent der monatlichen Bezugsgröße nach § 18 Abs. 1 des Vierten Buches Sozialgesetzbuch beträgt.</P></Content>
```

## Modelled subsection and scope

Modelled: **§ 18 Abs. 1** (Ausgleich unterbleibt bei beiderseitigen Anrechten gleicher Art mit geringer Wertdifferenz), with the threshold rule of **§ 18 Abs. 3**. Out of scope: **§ 18 Abs. 2** (einzelne Anrechte mit geringem Ausgleichswert) and the Ausgleichswert-Alternative of Abs. 1 and 2, which the kernel does not model here.

## Tatbestand → elements

| Element id | Kind | Statutory words in the slice | Role |
|---|---|---|---|
| `anrechte_gleicher_art` | BOOL | "beiderseitige Anrechte gleicher Art" (Abs. 1) | `trigger` |
| `rentenbetrag_bezugsgroesse` | BOOL | "bei einem Rentenbetrag als maßgeblicher Bezugsgröße" (Abs. 3, erster Fall); its negation is "in allen anderen Fällen als Kapitalwert" (Abs. 3, zweiter Fall) | selects the threshold |
| `wertdifferenz_bps` | BPS (0 to 100000000) | "Wertunterschied nach Absatz 1" ... "höchstens 1 Prozent" (Rentenbetrag) and "höchstens 120 Prozent" (Kapitalwert), expressed in basis points (1 Prozent = 100 bps, 120 Prozent = 12000 bps) | compared with the threshold |

The upper bound 100000000 bps is a technical domain bound of the integer kind, not a statutory value. The slice states no other numbers for this subsection.

## Verdict rule

- **`Silent`:** `anrechte_gleicher_art` is false. § 18 Abs. 1 is not engaged.
- **`Holds`:** `anrechte_gleicher_art` is true and either (a) `rentenbetrag_bezugsgroesse` is true and `wertdifferenz_bps` ≤ 100, or (b) `rentenbetrag_bezugsgroesse` is false and `wertdifferenz_bps` ≤ 12000. `Holds` means the condition of the rule "gering" is met; the consequence in the text ("soll ... nicht ausgleichen") is not an element.
- **`Negated`:** otherwise.

## Verified witnesses

`core.lean` proves `silent_witness`, `holds_witness`, `negated_witness`, the boundary theorems `boundary_witness` (12000 holds, 12001 negated, capital case) and `boundary_rente_witness` (100 holds, 101 negated, pension case), and the structural lemmas `holds_requires_anrechte` and `silent_requires_no_anrechte`. `export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/ausgleichspflichtig.json` (person owing the offset) and `seats/ausgleichsberechtigt.json` (person entitled to the offset) map the same three core fields. The Rentenbetrag question states both alternatives of Abs. 3 (pension amount; all other cases, capital value).

## Scope limits

- Only § 18 Abs. 1 with Abs. 3 is modelled. § 18 Abs. 2 is out of scope.
- Whether a value difference is "gering" in a concrete case depends on the actual Ausgleichswerte and on the Bezugsgröße of the year, which are not modelled. The element `wertdifferenz_bps` is an input, not a computed value.
- The Familiengericht's decision is discretionary ("soll"). The verdict models only the statutory condition set.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
