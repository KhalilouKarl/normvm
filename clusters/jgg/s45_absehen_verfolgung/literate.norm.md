# JGG § 45 — Absehen von der Verfolgung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(jgg, § 45, 124990, 126185, 5049ffa276569e6e739d22458f55635219f467c2c1d84c2f1c70d6ed332eac85) -->
```xml-slice
<Content><P>(1) Der Staatsanwalt kann ohne Zustimmung des Richters von der Verfolgung absehen, wenn die Voraussetzungen des § 153 der Strafprozeßordnung vorliegen.</P><P>(2) Der Staatsanwalt sieht von der Verfolgung ab, wenn eine erzieherische Maßnahme bereits durchgeführt oder eingeleitet ist und er weder eine Beteiligung des Richters nach Absatz 3 noch die Erhebung der Anklage für erforderlich hält. Einer erzieherischen Maßnahme steht das Bemühen des Jugendlichen gleich, einen Ausgleich mit dem Verletzten zu erreichen.</P><P>(3) Der Staatsanwalt regt die Erteilung einer Ermahnung, von Weisungen nach § 10 Abs. 1 Satz 3 Nr. 4, 7 und 9 oder von Auflagen durch den Jugendrichter an, wenn der Beschuldigte geständig ist und der Staatsanwalt die Anordnung einer solchen richterlichen Maßnahme für erforderlich, die Erhebung der Anklage aber nicht für geboten hält. Entspricht der Jugendrichter der Anregung, so sieht der Staatsanwalt von der Verfolgung ab, bei Erteilung von Weisungen oder Auflagen jedoch nur, nachdem der Jugendliche ihnen nachgekommen ist. § 11 Abs. 3 und § 15 Abs. 3 Satz 2 sind nicht anzuwenden. § 47 Abs. 3 findet entsprechende Anwendung.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 45 Abs. 2** (Absehen von der Verfolgung durch den Staatsanwalt, wenn eine erzieherische Maßnahme bereits durchgeführt oder eingeleitet ist und weder eine Beteiligung des Richters nach Absatz 3 noch die Erhebung der Anklage für erforderlich gehalten wird). The other parts are out of scope: § 45 Abs. 1 (Absehen nach § 153 StPO ohne Zustimmung des Richters), § 45 Abs. 3 (Anregung einer Ermahnung, von Weisungen oder Auflagen durch den Jugendrichter, einschließlich der Nachkommenspflicht in Satz 2 und der Verweise in Satz 3 und 4). The legal consequence („sieht … von der Verfolgung ab“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 2) | Kind | Role |
|---|---|---|---|
| `erzieherische_massnahme` | „wenn eine erzieherische Maßnahme bereits durchgeführt oder eingeleitet ist“; gleichgestellt: „Einer erzieherischen Maßnahme steht das Bemühen des Jugendlichen gleich, einen Ausgleich mit dem Verletzten zu erreichen“ | BOOL | `trigger` |
| `richterbeteiligung_erforderlich` | „er weder eine Beteiligung des Richters nach Absatz 3 … für erforderlich hält“ | BOOL | negated condition in `holds` |
| `anklage_erforderlich` | „noch die Erhebung der Anklage für erforderlich hält“ | BOOL | negated condition in `holds` |

The slice of Abs. 2 states no number, so no integer element is used. The equivalence sentence („steht … gleich“) is part of the same element `erzieherische_massnahme`, not a separate fact. The subjective assessment of the prosecutor is modelled as Boolean input for each of the two negated conditions.

## Verdict rule

- **`Silent`:** `erzieherische_massnahme` is false. The rule is not engaged.
- **`Holds`:** `erzieherische_massnahme` is true, and both `richterbeteiligung_erforderlich` and `anklage_erforderlich` are false.
- **`Negated`:** `erzieherische_massnahme` is true, and at least one of the two negated conditions is true.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six distinct vectors: the Holds vector, one isolated flip per element from the Holds vector (trigger → Silent, judge → Negated, indictment → Negated), and two further vectors (both negated conditions set → Negated; trigger absent with both others set → Silent).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `anklage_erforderlich` set to true, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/staatsanwaltschaft.json` (Verfolgungsabsehen durch die Staatsanwaltschaft) and `seats/jugendlicher.json` (Jugendlicher bzw. Beschuldigter) map the same three core fields. The trigger question on each seat names every alternative of the trigger: „durchgeführt“, „eingeleitet“, and the gleichgestellte Bemühen um einen Ausgleich mit dem Verletzten. The judge question names „Absatz 3“; the indictment question names „Erhebung der Anklage“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
