# FamGKG § 59 — Beschwerde gegen die Festsetzung des Verfahrenswerts

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famgkg, § 59, 79192, 80797, 2e8974b9acf3e4e385f40006eedf66e534651a482eab424d85894f6d456c9cd3) -->
```xml-slice
<Content><P>(1) Gegen den Beschluss des Familiengerichts, durch den der Verfahrenswert für die Gerichtsgebühren festgesetzt worden ist (§ 55 Abs. 2), findet die Beschwerde statt, wenn der Wert des Beschwerdegegenstands 300 Euro übersteigt. Die Beschwerde findet auch statt, wenn sie das Familiengericht wegen der grundsätzlichen Bedeutung der zur Entscheidung stehenden Frage in dem Beschluss zulässt. Die Beschwerde ist nur zulässig, wenn sie innerhalb der in § 55 Abs. 3 Satz 2 bestimmten Frist eingelegt wird; ist der Verfahrenswert später als einen Monat vor Ablauf dieser Frist festgesetzt worden, kann sie noch innerhalb eines Monats nach Zustellung oder formloser Mitteilung des Festsetzungsbeschlusses eingelegt werden. Im Fall der formlosen Mitteilung gilt der Beschluss mit dem vierten Tag nach Aufgabe zur Post als bekannt gemacht. § 57 Abs. 3, 4 Satz 1, 2 und 4, Abs. 5 und 7 ist entsprechend anzuwenden.</P><P>(2) War der Beschwerdeführer ohne sein Verschulden verhindert, die Frist einzuhalten, ist ihm auf Antrag vom Oberlandesgericht Wiedereinsetzung in den vorigen Stand zu gewähren, wenn er die Beschwerde binnen zwei Wochen nach der Beseitigung des Hindernisses einlegt und die Tatsachen, welche die Wiedereinsetzung begründen, glaubhaft macht. Ein Fehlen des Verschuldens wird vermutet, wenn eine Rechtsbehelfsbelehrung unterblieben oder fehlerhaft ist. Nach Ablauf eines Jahres, von dem Ende der versäumten Frist an gerechnet, kann die Wiedereinsetzung nicht mehr beantragt werden.</P><P>(3) Die Verfahren sind gebührenfrei. Kosten werden nicht erstattet.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 59 Abs. 1** (Beschwerde gegen den Beschluss des Familiengerichts, durch den der Verfahrenswert festgesetzt worden ist). The other parts are out of scope: § 59 Abs. 2 (Wiedereinsetzung in den vorigen Stand, Antrag beim Oberlandesgericht), § 59 Abs. 3 (Gebührenfreiheit und Kostenerstattung) and the cross-reference in the last sentence of Abs. 1 („§ 57 Abs. 3, 4 Satz 1, 2 und 4, Abs. 5 und 7 ist entsprechend anzuwenden“). The deeming rule in Abs. 1 Satz 3 (Bekanntgabe mit dem vierten Tag nach Aufgabe zur Post) is not modelled as a separate element; it is only relevant to the date arithmetic behind the follow-on period, which is folded into `fristgerecht_eingelegt` as a single Boolean.

The legal consequence („findet die Beschwerde statt“, „ist nur zulässig“) is not an element. `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `festsetzungsbeschluss_familiengericht` | „Gegen den Beschluss des Familiengerichts, durch den der Verfahrenswert für die Gerichtsgebühren festgesetzt worden ist (§ 55 Abs. 2)“ | BOOL | `trigger` |
| `beschwerdewert_cents` | „wenn der Wert des Beschwerdegegenstands 300 Euro übersteigt“ (threshold 300 Euro = 30000 cents, strict) | EUR_CENTS | condition in `holds` (`gt`) |
| `zulassung_grundsatz` | „Die Beschwerde findet auch statt, wenn sie das Familiengericht wegen der grundsätzlichen Bedeutung der zur Entscheidung stehenden Frage in dem Beschluss zulässt“ | BOOL | condition in `holds` (alternative to the value) |
| `fristgerecht_eingelegt` | „Die Beschwerde ist nur zulässig, wenn sie innerhalb der in § 55 Abs. 3 Satz 2 bestimmten Frist eingelegt wird; ist der Verfahrenswert später als einen Monat vor Ablauf dieser Frist festgesetzt worden, kann sie noch innerhalb eines Monats nach Zustellung oder formloser Mitteilung des Festsetzungsbeschlusses eingelegt werden“ | BOOL | condition in `holds` |

The first two statutory sentences of Abs. 1 give two alternatives for the appeal to be available: the value exceeding 300 Euro, or the admission by the family court. They are combined in `holds` as `any`. The third sentence gives the timeliness requirement, which is a condition of admissibility. The value threshold is the only numeric statement in the modelled text, so it is the only integer element. No period in months or years is an integer: the one-month follow-on period is part of the Boolean `fristgerecht_eingelegt`.

## Verdict rule

- **`Silent`:** `festsetzungsbeschluss_familiengericht` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `beschwerdewert_cents` is greater than 30000 or `zulassung_grundsatz` is true, and `fristgerecht_eingelegt` is true.
- **`Negated`:** the trigger is true, but neither value nor admission is present, or the appeal is not timely.

`export.lean` implements `evalVerdict` in manifest element order. `tests/mirror_cases.json` holds nine cases: three Holds (H1 by value, H2 by admission, B2 at 30001 cents), four Negated (N1, N3, B1, N4), and two Silent (N2, S1). Isolated flips: `festsetzungsbeschluss_familiengericht` (N2, Silent), `fristgerecht_eingelegt` (N1, from H1), `zulassung_grundsatz` (N3, from H2 with value 0), and the value boundary (B1 at 30000, from H1 at 50000; B2 at 30001 Holds).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the case with value 30001 cents gives Holds, and the same case with value 30000 cents gives Negated.
- `holds_requires_trigger_and_timeliness` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/party_a.json` (Beschwerdeführer) and `seats/party_b.json` (anderer Verfahrensbeteiligter) map the same four core fields. The trigger question names the decision of the family court and the value fixing under § 55 Abs. 2. The value question names the 300 Euro threshold and its alternative admission. The timeliness question names both alternatives of the statute: the period of § 55 Abs. 3 Satz 2, and the one-month follow-on period after service or informal notice.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
