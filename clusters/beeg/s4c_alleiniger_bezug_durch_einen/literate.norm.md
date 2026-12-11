# BEEG § 4c — Alleiniger Bezug durch einen Elternteil

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(beeg, § 4c, 45832, 47443, 4b4f14b75f9b03433133aa4fc348f1ae753aeb5f92c3fbc44a8b8c857f2bad55) -->
```xml-slice
<Content><P>(1) Ein Elternteil kann abweichend von § 4 Absatz 4 Satz 1 zusätzlich auch das Elterngeld für die Partnermonate nach § 4 Absatz 3 Satz 2 beziehen, wenn das Einkommen aus Erwerbstätigkeit für zwei Lebensmonate gemindert ist und <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei diesem Elternteil die Voraussetzungen für den Entlastungsbetrag für Alleinerziehende nach § 24b Absatz 1 und 3 des Einkommensteuergesetzes vorliegen und der andere Elternteil weder mit ihm noch mit dem Kind in einer Wohnung lebt,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">mit der Betreuung durch den anderen Elternteil eine Gefährdung des Kindeswohls im Sinne von § 1666 Absatz 1 und 2 des Bürgerlichen Gesetzbuchs verbunden wäre oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Betreuung durch den anderen Elternteil unmöglich ist, insbesondere, weil er wegen einer schweren Krankheit oder einer Schwerbehinderung sein Kind nicht betreuen kann; für die Feststellung der Unmöglichkeit der Betreuung bleiben wirtschaftliche Gründe und Gründe einer Verhinderung wegen anderweitiger Tätigkeiten außer Betracht.</LA></DD></DL></P><P>(2) Liegt eine der Voraussetzungen des Absatzes 1 Nummer 1 bis 3 vor, so hat ein Elternteil, der in mindestens zwei bis höchstens vier aufeinander folgenden Lebensmonaten nicht weniger als 24 und nicht mehr als 32 Wochenstunden im Durchschnitt des Lebensmonats erwerbstätig ist, für diese Lebensmonate Anspruch auf zusätzliche Monatsbeträge Elterngeld Plus. § 4b Absatz 5 gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 4c Abs. 1 Satz 1** (`Ein Elternteil kann ... zusätzlich auch das Elterngeld für die Partnermonate ... beziehen, wenn das Einkommen aus Erwerbstätigkeit für zwei Lebensmonate gemindert ist und` Nr. 1 to 3). The conditions of this sentence are the `wenn`-clause and the alternatives Nr. 1 to 3. Nr. 1 contains two statements joined by `und`; they are modelled as one alternative element.

Out of scope: Abs. 2 (`Liegt eine der Voraussetzungen des Absatzes 1 Nummer 1 bis 3 vor ...`, the Wochenstunden and Elterngeld Plus rule, and the cross-reference to § 4b Absatz 5). The closing clause of Nr. 3 (`für die Feststellung der Unmöglichkeit der Betreuung bleiben wirtschaftliche Gründe ... außer Betracht`) is an assessment rule for establishing the fact and is not an input element. The consequence (`beziehen`) is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `income_reduced` (trigger) | BOOL | `das Einkommen aus Erwerbstätigkeit für zwei Lebensmonate gemindert ist` | `incomeReduced` |
| `alleinerziehend_nr1` | BOOL | `bei diesem Elternteil die Voraussetzungen für den Entlastungsbetrag für Alleinerziehende nach § 24b Absatz 1 und 3 des Einkommensteuergesetzes vorliegen und der andere Elternteil weder mit ihm noch mit dem Kind in einer Wohnung lebt` (Nr. 1) | `alleinerziehendNr1` |
| `kindeswohl_gefaehrdung_nr2` | BOOL | `eine Gefährdung des Kindeswohls im Sinne von § 1666 Absatz 1 und 2 des Bürgerlichen Gesetzbuchs verbunden wäre` (Nr. 2) | `kindeswohlGefaehrdungNr2` |
| `betreuung_unmoeglich_nr3` | BOOL | `die Betreuung durch den anderen Elternteil unmöglich ist` (Nr. 3) | `betreuungUnmoeglichNr3` |

No element is an integer. The slice states `zwei Lebensmonate` as a count of months; per the protocol it is modelled as the Boolean `income_reduced` and not as an integer.

## Verdict rule

- **`Holds`:** `income_reduced` holds and at least one of `alleinerziehend_nr1`, `kindeswohl_gefaehrdung_nr2`, `betreuung_unmoeglich_nr3` holds (`holds` = `all` of the trigger and `any` of the three alternatives).
- **`Negated`:** the trigger holds but no alternative holds. Example: `BEEG4C-C5-NO-ALTERNATIVE-NEGATED`.
- **`Silent`:** the trigger fails. Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.BeegS4c`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsHolds` (Nr. 1 present) versus `factsNoAlternative` (Nr. 1 absent, all else equal), giving `Holds` and `Negated`.
- `holds_requires_all_elements`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_income_reduction`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/party_a.json` (antragstellender Elternteil) and `seats/party_b.json` (Elterngeldstelle). Each seat asks one question per element, covering Nr. 1, Nr. 2 and Nr. 3 separately.

`tests/mirror_cases.json` holds seven cases: `Holds` for each alternative alone (C1 to C3) and for all alternatives (C4), `Negated` (C5), and `Silent` (C6, C7). The isolated flips from the single-alternative `Holds` vectors are C5 (Nr. 1, 2 or 3 removed; the three flips produce the same input vector, so it is stated once) and C6 (trigger removed from C1).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, the entitlement amounts, the Partnermonate calculation, or the rules of Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
