# ZPO § 574 — Rechtsbeschwerde; Anschlussrechtsbeschwerde

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 574, 684510, 686177, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Gegen einen Beschluss ist die Rechtsbeschwerde statthaft, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">dies im Gesetz ausdrücklich bestimmt ist oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">das Beschwerdegericht, das Berufungsgericht oder das Oberlandesgericht im ersten Rechtszug sie in dem Beschluss zugelassen hat.</LA></DD> </DL>§ 542 Abs. 2 gilt entsprechend.</P><P>(2) In den Fällen des Absatzes 1 Nr. 1 ist die Rechtsbeschwerde nur zulässig, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Rechtssache grundsätzliche Bedeutung hat oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Fortbildung des Rechts oder die Sicherung einer einheitlichen Rechtsprechung eine Entscheidung des Rechtsbeschwerdegerichts erfordert.</LA></DD> </DL> </P><P>(3) In den Fällen des Absatzes 1 Nr. 2 ist die Rechtsbeschwerde zuzulassen, wenn die Voraussetzungen des Absatzes 2 vorliegen. Das Rechtsbeschwerdegericht ist an die Zulassung gebunden.</P><P>(4) Der Rechtsbeschwerdegegner kann sich bis zum Ablauf einer Notfrist von einem Monat nach der Zustellung der Begründungsschrift der Rechtsbeschwerde durch Einreichen der Rechtsbeschwerdeanschlussschrift beim Rechtsbeschwerdegericht anschließen, auch wenn er auf die Rechtsbeschwerde verzichtet hat, die Rechtsbeschwerdefrist verstrichen oder die Rechtsbeschwerde nicht zugelassen worden ist. Die Anschlussbeschwerde ist in der Anschlussschrift zu begründen. Die Anschließung verliert ihre Wirkung, wenn die Rechtsbeschwerde zurückgenommen oder als unzulässig verworfen wird.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 574 Abs. 2** (Zulässigkeitsvoraussetzungen der Rechtsbeschwerde in den Fällen des Abs. 1 Nr. 1). Sentence 1 of Abs. 2 carries the conditions of the rule (`In den Fällen des Absatzes 1 Nr. 1 ist die Rechtsbeschwerde nur zulässig, wenn`), with two statutory alternatives in Nr. 1 and Nr. 2.

Out of scope: Abs. 1 Nr. 2 (Zulassung by the Beschwerdegericht), which is a separate statutory route and is not modelled. Abs. 1 Satz 2 (`§ 542 Abs. 2 gilt entsprechend.`) is a cross-reference and is not modelled. Abs. 3 (binding admission in Nr. 2 cases) and Abs. 4 (Anschlussrechtsbeschwerde within a one-month Notfrist) are out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `rb_ausdruecklich_im_gesetz` (trigger) | BOOL | `dies im Gesetz ausdrücklich bestimmt ist` (Abs. 1 Nr. 1, referenced by `In den Fällen des Absatzes 1 Nr. 1`) | `rbAusdruecklichImGesetz` |
| `grundsaetzliche_bedeutung` | BOOL | `die Rechtssache grundsätzliche Bedeutung hat` (Abs. 2 Nr. 1) | `grundsaetzlicheBedeutung` |
| `fortbildung_oder_sicherung` | BOOL | `die Fortbildung des Rechts oder die Sicherung einer einheitlichen Rechtsprechung eine Entscheidung des Rechtsbeschwerdegerichts erfordert` (Abs. 2 Nr. 2) | `fortbildungOderSicherung` |

Both `Abs. 2` alternatives are kept as separate elements because each is a separate statutory alternative (Nr. 1 and Nr. 2). The phrase `Fortbildung des Rechts oder Sicherung einer einheitlichen Rechtsprechung` is one element, with both named alternatives covered in its seat question. No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`nur zulässig`) is not an input element. `Holds` means that the conditions of Abs. 2 are met.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `grundsaetzliche_bedeutung` or `fortbildung_oder_sicherung` holds (`holds` = `all` of the trigger and `any` of the two alternatives).
- **`Negated`:** the trigger holds but neither alternative holds.
- **`Silent`:** the trigger fails. The case is not an Abs. 1 Nr. 1 case, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS574`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same Abs. 1 Nr. 1 case with `grundsaetzliche_bedeutung` absent and `fortbildung_oder_sicherung` absent (`Negated`) versus with `grundsaetzliche_bedeutung` present (`Holds`) differ only in `grundsaetzliche_bedeutung`. The comparison is `Holds` versus `Negated` for the same case, differing in one element.
- `holds_requires_all_elements`: `Holds` forces the trigger and at least one of the two alternatives.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/rechtsbeschwerdefuehrer.json` (Rechtsbeschwerdeführer) and `seats/rechtsbeschwerdegegner.json` (Rechtsbeschwerdegegner). Both seat questions for the alternative element name both Nr. 2 alternatives (Fortbildung des Rechts and Sicherung einer einheitlichen Rechtsprechung). `tests/mirror_cases.json` holds all eight input vectors over the three elements, so each Holds vector is paired with its one-element flips: a trigger flip gives `Silent`, and each alternative flip gives `Holds` or `Negated` depending on whether the other alternative still holds.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts, for an Abs. 1 Nr. 1 case. It does not model whether a decision is of fundamental significance, whether the Rechtsbeschwerdegericht needs a decision for development of the law or uniform case law, the admission under Abs. 1 Nr. 2 or Abs. 3, or the Anschlussrechtsbeschwerde under Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
