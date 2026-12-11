# StGB § 263 — Betrug

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 263, 658571, 660745, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>(1) Wer in der Absicht, sich oder einem Dritten einen rechtswidrigen Vermögensvorteil zu verschaffen, das Vermögen eines anderen dadurch beschädigt, daß er durch Vorspiegelung falscher oder durch Entstellung oder Unterdrückung wahrer Tatsachen einen Irrtum erregt oder unterhält, wird mit Freiheitsstrafe bis zu fünf Jahren oder mit Geldstrafe bestraft.</P><P>(2) Der Versuch ist strafbar.</P><P>(3) In besonders schweren Fällen ist die Strafe Freiheitsstrafe von sechs Monaten bis zu zehn Jahren. Ein besonders schwerer Fall liegt in der Regel vor, wenn der Täter <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">gewerbsmäßig oder als Mitglied einer Bande handelt, die sich zur fortgesetzten Begehung von Urkundenfälschung oder Betrug verbunden hat,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">einen Vermögensverlust großen Ausmaßes herbeiführt oder in der Absicht handelt, durch die fortgesetzte Begehung von Betrug eine große Zahl von Menschen in die Gefahr des Verlustes von Vermögenswerten zu bringen,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">eine andere Person in wirtschaftliche Not bringt,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">seine Befugnisse oder seine Stellung als Amtsträger oder Europäischer Amtsträger mißbraucht oder</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">einen Versicherungsfall vortäuscht, nachdem er oder ein anderer zu diesem Zweck eine Sache von bedeutendem Wert in Brand gesetzt oder durch eine Brandlegung ganz oder teilweise zerstört oder ein Schiff zum Sinken oder Stranden gebracht hat.</LA></DD></DL></P><P>(4) § 243 Abs. 2 sowie die §§ 247 und 248a gelten entsprechend.</P><P>(5) Mit Freiheitsstrafe von einem Jahr bis zu zehn Jahren, in minder schweren Fällen mit Freiheitsstrafe von sechs Monaten bis zu fünf Jahren wird bestraft, wer den Betrug als Mitglied einer Bande, die sich zur fortgesetzten Begehung von Straftaten nach den §§ 263 bis 264 oder 267 bis 269 verbunden hat, gewerbsmäßig begeht.</P><P>(6) Das Gericht kann Führungsaufsicht anordnen (§ 68 Abs. 1).</P><P>(7) (weggefallen)</P></Content>
```

## Modelled subsection

Modelled: `§ 263 Abs. 1` (the sentence beginning "Wer in der Absicht"). Out of scope: `Abs. 2` (Versuch), `Abs. 3` (besonders schwere Fälle), `Abs. 4` (Verweis auf § 243 Abs. 2, §§ 247, 248a), `Abs. 5` (Bande), `Abs. 6` (Führungsaufsicht) and `Abs. 7`. The penalty words in Abs. 1 ("Freiheitsstrafe bis zu fünf Jahren", "Geldstrafe") are consequences, not conditions, and are not modelled. The text of Abs. 1 states no number, so no integer element is used.

## Tatbestand → elements

| Element | Statutory words (verbatim from the slice) | Kind |
|---|---|---|
| `intent_unlawful_gain` (E1) | "in der Absicht, sich oder einem Dritten einen rechtswidrigen Vermögensvorteil zu verschaffen" | BOOL |
| `deception_act` (E2) | "durch Vorspiegelung falscher oder durch Entstellung oder Unterdrückung wahrer Tatsachen" | BOOL |
| `error_induced` (E3) | "einen Irrtum erregt oder unterhält" | BOOL |
| `property_damage` (E4) | "das Vermögen eines anderen dadurch beschädigt" | BOOL |

E2 covers the three alternatives of the statute (Vorspiegelung falscher Tatsachen, Entstellung wahrer Tatsachen, Unterdrückung wahrer Tatsachen) as one Boolean. E3 covers both verbs (erregt, unterhält) as one Boolean. The word "dadurch" in E4 is the causal link to E2 and E3 and is kept as a condition of E4.

## Verdict rule

- **`Silent`:** `deception_act` is false (`trigger`). The norm is not engaged.
- **`Holds`:** `deception_act`, `intent_unlawful_gain`, `error_induced` and `property_damage` all hold (`holds.all`).
- **`Negated`:** `deception_act` holds but at least one of E1, E3, E4 fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 3 of 4 conditions (no property damage, `Negated`) versus 4 of 4 conditions (`Holds`), with the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_deception` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and test vectors

Two seats project onto the same four core fields: `seats/anklage.json` (Anklagebehörde) and `seats/beschuldigte.json` (beschuldigte Person). Each seat question covers every alternative of its element. `tests/mirror_cases.json` holds seven vectors: the Holds vector, one isolated flip of each element from the Holds vector (E2 flip gives `Silent`, the other three give `Negated`), the all-false vector (`Silent`), and one further `Negated` vector.

## Scope limits

- Only Abs. 1 is modelled. The consequences in Abs. 1 and the aggravating and mitigating rules of Abs. 3 and Abs. 5 are not inputs.
- E4 is modelled as a plain Boolean. The statute's "Vermögen" concept and its measurement are not decided here.
- No intent, error or damage is inferred from any fact pattern. The Boolean inputs are supplied by the user of the calculator.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
