# ZPO § 568 — Originärer Einzelrichter

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 568, 677451, 678190, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Das Beschwerdegericht entscheidet durch eines seiner Mitglieder als Einzelrichter, wenn die angefochtene Entscheidung von einem Einzelrichter oder einem Rechtspfleger erlassen wurde. Der Einzelrichter überträgt das Verfahren dem Beschwerdegericht zur Entscheidung in der im Gerichtsverfassungsgesetz vorgeschriebenen Besetzung, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Sache besondere Schwierigkeiten tatsächlicher oder rechtlicher Art aufweist oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Rechtssache grundsätzliche Bedeutung hat.</LA></DD> </DL>Auf eine erfolgte oder unterlassene Übertragung kann ein Rechtsmittel nicht gestützt werden.</P></Content>
```

## Tatbestand → elements

Modelled sentence: **§ 568 Satz 2** (Übertragung des Verfahrens durch den Einzelrichter an das Beschwerdegericht in der im Gerichtsverfassungsgesetz vorgeschriebenen Besetzung, wenn Nr. 1 oder Nr. 2 vorliegt). The consequence (`überträgt das Verfahren`) is not an input element; `Holds` means that the transfer applies.

Out of scope: Satz 1 as a rule (the Beschwerdegericht decides through one of its members if the contested decision came from an Einzelrichter or Rechtspfleger), except for the presupposition described in the trigger below. Also out of scope: the final sentence (`Auf eine erfolgte oder unterlassene Übertragung kann ein Rechtsmittel nicht gestützt werden.`), which is a limit on appeals and not a condition of the transfer.

The trigger is taken from Satz 1 only as the presupposition of the transfer sentence, which speaks of `Der Einzelrichter`. It is the one element borrowed from another sentence of the same paragraph; see the scope notes.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `single_judge_appeal` (trigger) | BOOL | `entscheidet durch eines seiner Mitglieder als Einzelrichter, wenn die angefochtene Entscheidung von einem Einzelrichter oder einem Rechtspfleger erlassen wurde` (Satz 1) and `Der Einzelrichter` (Satz 2) | Norm engaged: a single judge is seised with the case |
| `besondere_schwierigkeiten` | BOOL | `die Sache besondere Schwierigkeiten tatsächlicher oder rechtlicher Art aufweist` (Satz 2, Nr. 1) | Alternative 1 |
| `grundsaetzliche_bedeutung` | BOOL | `die Rechtssache grundsätzliche Bedeutung hat` (Satz 2, Nr. 2) | Alternative 2 |

The two alternatives are joined by `oder` in the slice. They are modelled as two BOOL elements combined with `any`, so that each alternative has its own element and its own seat question. No element is an integer: the slice states no amount, period or count.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `besondere_schwierigkeiten` and `grundsaetzliche_bedeutung` holds (`holds` = `all` of the trigger and `any` of the two alternatives).
- **`Negated`:** the trigger holds but neither alternative holds.
- **`Silent`:** the trigger fails. No single judge is seised, so the transfer sentence is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS568`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsHolds` (only `besondere_schwierigkeiten` present) gives `Holds`; `factsNegated` (the same appeal with that alternative absent) gives `Negated`. Only `besondere_schwierigkeiten` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_single_judge`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/beschwerdefuehrer.json` (Beschwerdeführer) and `seats/beschwerdegegner.json` (Beschwerdegegner). Each statutory alternative has its own question in both seats.

`tests/mirror_cases.json` holds seven cases: two `Holds` vectors that each carry one alternative (C1, C3) and one with both (C2), one `Negated` vector with no alternative (C4), and three `Silent` vectors (C5, C6, C7). C4 is the isolated flip of `besondere_schwierigkeiten` from C1 and of `grundsaetzliche_bedeutung` from C3. Because both alternatives are joined by `any`, flipping one alternative from the Holds vector with both present does not change the verdict, which is why C2 is not used as a flip source for either alternative. C5 is the isolated trigger flip from C1.

## Scope and limits

The verdict only states whether the conditions of Satz 2 are met in the input facts, given that a single judge is seised. It does not model how the facts are established, whether a case is of special difficulty or of fundamental significance in a given dispute, the Gerichtsverfassungsgesetz composition that follows a transfer, or the appealability of a transfer or its omission.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
