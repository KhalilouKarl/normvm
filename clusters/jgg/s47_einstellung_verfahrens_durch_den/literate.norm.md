# JGG § 47 — Einstellung des Verfahrens durch den Richter

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(jgg, § 47, 128115, 129980, 5049ffa276569e6e739d22458f55635219f467c2c1d84c2f1c70d6ed332eac85) -->
```xml-slice
<Content><P>(1) Ist die Anklage eingereicht, so kann der Richter das Verfahren einstellen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Voraussetzungen des § 153 der Strafprozeßordnung vorliegen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">eine erzieherische Maßnahme im Sinne des § 45 Abs. 2, die eine Entscheidung durch Urteil entbehrlich macht, bereits durchgeführt oder eingeleitet ist,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">der Richter eine Entscheidung durch Urteil für entbehrlich hält und gegen den geständigen Jugendlichen eine in § 45 Abs. 3 Satz 1 bezeichnete Maßnahme anordnet oder</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">der Angeklagte mangels Reife strafrechtlich nicht verantwortlich ist.</LA></DD></DL>In den Fällen von Satz 1 Nr. 2 und 3 kann der Richter mit Zustimmung des Staatsanwalts das Verfahren vorläufig einstellen und dem Jugendlichen eine Frist von höchstens sechs Monaten setzen, binnen der er den Auflagen, Weisungen oder erzieherischen Maßnahmen nachzukommen hat. Die Entscheidung ergeht durch Beschluß. Der Beschluß ist nicht anfechtbar. Kommt der Jugendliche den Auflagen, Weisungen oder erzieherischen Maßnahmen nach, so stellt der Richter das Verfahren ein. § 11 Abs. 3 und § 15 Abs. 3 Satz 2 sind nicht anzuwenden.</P><P>(2) Die Einstellung bedarf der Zustimmung des Staatsanwalts, soweit er nicht bereits der vorläufigen Einstellung zugestimmt hat. Der Einstellungsbeschluß kann auch in der Hauptverhandlung ergehen. Er wird mit Gründen versehen und ist nicht anfechtbar. Die Gründe werden dem Angeklagten nicht mitgeteilt, soweit davon Nachteile für die Erziehung zu befürchten sind.</P><P>(3) Wegen derselben Tat kann nur auf Grund neuer Tatsachen oder Beweismittel von neuem Anklage erhoben werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 47 Abs. 1 Satz 1** (Einstellung des Verfahrens durch den Richter, wenn die Anklage eingereicht ist und einer der Gründe Nr. 1 bis 4 vorliegt). The other parts are out of scope: § 47 Abs. 1 Satz 2 (vorläufige Einstellung mit Zustimmung des Staatsanwalts und Frist von höchstens sechs Monaten), § 47 Abs. 1 Satz 3 to 6 (Beschluss, Unanfechtbarkeit, Einstellung nach Erfüllung der Auflagen), § 47 Abs. 2 (Zustimmung des Staatsanwalts, Begründung) and § 47 Abs. 3 (Verbot erneuter Anklage wegen derselben Tat). The legal consequence of Satz 1 (der Richter kann das Verfahren einstellen) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1 Satz 1) | Kind | Role |
|---|---|---|---|
| `anklage_eingereicht` | „Ist die Anklage eingereicht“ | BOOL | `trigger` |
| `grund_153_stpo_voraussetzungen` | „die Voraussetzungen des § 153 der Strafprozeßordnung vorliegen“ (Nr. 1) | BOOL | alternative in `holds` |
| `grund_erzieherische_massnahme` | „eine erzieherische Maßnahme im Sinne des § 45 Abs. 2, die eine Entscheidung durch Urteil entbehrlich macht, bereits durchgeführt oder eingeleitet ist“ (Nr. 2) | BOOL | alternative in `holds` |
| `grund_entbehrlich_und_massnahme_45_3` | „der Richter eine Entscheidung durch Urteil für entbehrlich hält und gegen den geständigen Jugendlichen eine in § 45 Abs. 3 Satz 1 bezeichnete Maßnahme anordnet“ (Nr. 3) | BOOL | alternative in `holds` |
| `grund_mangelnde_reife` | „der Angeklagte mangels Reife strafrechtlich nicht verantwortlich ist“ (Nr. 4) | BOOL | alternative in `holds` |

Nr. 3 is kept as one element, because its two clauses (Richter hält für entbehrlich; Anordnung einer Maßnahme nach § 45 Abs. 3 Satz 1) form one alternative of the list. The slice states no number in Abs. 1 Satz 1 (no Frist and no amount), so no integer element is used. The six-month Frist in Satz 2 is out of scope.

## Verdict rule

- **`Silent`:** `anklage_eingereicht` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and at least one of `grund_153_stpo_voraussetzungen`, `grund_erzieherische_massnahme`, `grund_entbehrlich_und_massnahme_45_3`, `grund_mangelnde_reife` is true.
- **`Negated`:** the trigger is true, and none of the four alternatives is true.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: Holds (Nr. 1, Nr. 2, Nr. 3 and Nr. 4 each alone), Negated, Silent, and one trigger flip. The isolated flips of Nr. 2 to Nr. 4 start from the Negated vector, because in a disjunction a flip from the Holds vector would not change the verdict.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Negated case, and the same case with only `grund_mangelnde_reife` set to true, which gives Holds.
- `holds_requires_trigger_and_ground` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/staatsanwaltschaft.json` (Anklagebehörde, Zustimmung zur Einstellung) and `seats/angeklagter.json` (Angeklagter, Jugendlicher) map the same five core fields. The seat questions name every alternative: § 153 StPO (Nr. 1), the educational measure under § 45 Abs. 2 (Nr. 2), the judgment being unnecessary together with a § 45 Abs. 3 Satz 1 measure (Nr. 3), and lack of maturity (Nr. 4).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
