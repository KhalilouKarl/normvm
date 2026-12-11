# PStG § 27 — Feststellung und Änderung des Personenstandes, sonstige Fortführung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(pstg, § 27, 54093, 56448, 747253b1b7c3774ad3ae5afd15859cdb3120efb50ca9b541e75ddf502b8a4c1e) -->
```xml-slice
<Content><P>(1) Wird die Vaterschaft nach der Beurkundung der Geburt des Kindes anerkannt oder gerichtlich festgestellt, so ist dies beim Geburtseintrag zu beurkunden. Über den Vater werden die in § 21 Abs. 1 Nr. 4 genannten Angaben eingetragen; auf die Beurkundung seiner Geburt wird hingewiesen.</P><P>(2) Die Anerkennung der Mutterschaft zu einem Kinde wird auf mündlichen oder schriftlichen Antrag der Mutter oder des Kindes beim Geburtseintrag beurkundet, wenn geltend gemacht wird, dass die Mutter oder der Mann, dessen Vaterschaft anerkannt oder rechtskräftig festgestellt ist oder von dem das Kind nach Angabe der Mutter stammt, eine fremde Staatsangehörigkeit besitzt und das Heimatrecht dieses Elternteils eine Anerkennung der Mutterschaft vorsieht.</P><P>(3) Außerdem sind Folgebeurkundungen zum Geburtseintrag aufzunehmen über <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">jede sonstige Änderung des Personenstandes des Kindes; bei einer Annahme als Kind gilt § 21 Abs. 1 Nr. 4 entsprechend,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Änderung der Namensführung der Eltern oder eines Elternteils, wenn auch das Kind den geänderten Namen führt,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Feststellung des Namens des Kindes mit allgemein verbindlicher Wirkung,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die nachträgliche Angabe des einzutragenden Geschlechts oder die Änderung des Geschlechtseintrags des Kindes,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">die Änderung des Geschlechtseintrags und der Vornamen eines Elternteils nach der Geburt des Kindes,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">die Berichtigung des Eintrags.</LA></DD></DL></P><P>(4) Für die aus Anlass der Beurkundungen nach den Absätzen 1 und 3 aufzunehmenden Hinweise gilt § 21 Abs. 3 entsprechend. Im Übrigen wird hingewiesen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">auf die Ehe oder die Lebenspartnerschaft des Kindes,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">auf die Geburt eines Kindes,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">auf den Tod des Kindes oder eine das Kind betreffende Todeserklärung oder gerichtliche Feststellung der Todeszeit.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 27 Abs. 2** (Anerkennung der Mutterschaft zu einem Kinde, die auf Antrag beim Geburtseintrag beurkundet wird, wenn die dort genannten Voraussetzungen vorliegen). Abs. 2 was chosen because it has the most explicit conditions in the slice. Abs. 1 has only two conditions and could not yield six distinct test vectors. Abs. 3 (Folgebeurkundungen Nr. 1 bis 6) and Abs. 4 (Hinweise) are out of scope. The consequence of Abs. 2 (die Anerkennung der Mutterschaft wird beim Geburtseintrag beurkundet) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 2) | Kind | Role |
|---|---|---|---|
| `mutterschaft_anerkannt` | „Die Anerkennung der Mutterschaft zu einem Kinde“ | BOOL | `trigger` |
| `antrag_mutter_oder_kind` | „auf mündlichen oder schriftlichen Antrag der Mutter oder des Kindes“ | BOOL | condition in `holds` |
| `auslaendische_staatsangehoerigkeit_geltend` | „wenn geltend gemacht wird, dass die Mutter oder der Mann, … eine fremde Staatsangehörigkeit besitzt“ | BOOL | condition in `holds` |
| `heimatrecht_anerkennung_vorgesehen` | „das Heimatrecht dieses Elternteils eine Anerkennung der Mutterschaft vorsieht“ | BOOL | condition in `holds` |

The slice states no number in Abs. 2, so no integer element is used. The Elternteil alternatives (Mutter; Mann, dessen Vaterschaft anerkannt oder rechtskräftig festgestellt ist; Mann, von dem das Kind nach Angabe der Mutter stammt) are carried inside the single element `auslaendische_staatsangehoerigkeit_geltend`, and the seats name all three alternatives. The alternatives „mündlich“ and „schriftlich“ are carried inside `antrag_mutter_oder_kind`.

## Verdict rule

- **`Silent`:** `mutterschaft_anerkannt` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and all three conditions (`antrag_mutter_oder_kind`, `auslaendische_staatsangehoerigkeit_geltend`, `heimatrecht_anerkennung_vorgesehen`) are true.
- **`Negated`:** the trigger is true, but at least one of the three conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: one Holds, two Silent, and four Negated. The four Negated and Silent cases that flip one element of the Holds vector are isolated boundary cases, one per element.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `heimatrecht_anerkennung_vorgesehen` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/party_a.json` (Standesamt, beurkundende Stelle) and `seats/party_b.json` (antragstellende Person: Mutter oder Kind) map the same four core fields. The nationality question on both seats names all three alternatives of the Elternteil (Mutter; Mann, dessen Vaterschaft anerkannt oder rechtskräftig festgestellt ist; Mann, von dem das Kind nach Angabe der Mutter stammt). The application question on both seats names both alternatives „mündlich“ and „schriftlich“, and both „Mutter“ and „Kind“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
