# JGG § 55 — Anfechtung von Entscheidungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(jgg, § 55, 142114, 143440, 5049ffa276569e6e739d22458f55635219f467c2c1d84c2f1c70d6ed332eac85) -->
```xml-slice
<Content><P>(1) Eine Entscheidung, in der lediglich Erziehungsmaßregeln oder Zuchtmittel angeordnet oder die Auswahl und Anordnung von Erziehungsmaßregeln dem Familiengericht überlassen sind, kann nicht wegen des Umfangs der Maßnahmen und nicht deshalb angefochten werden, weil andere oder weitere Erziehungsmaßregeln oder Zuchtmittel hätten angeordnet werden sollen oder weil die Auswahl und Anordnung der Erziehungsmaßregeln dem Familiengericht überlassen worden sind. Diese Vorschrift gilt nicht, wenn der Richter angeordnet hat, Hilfe zur Erziehung nach § 12 Nr. 2 in Anspruch zu nehmen.</P><P>(2) Wer eine zulässige Berufung eingelegt hat, kann gegen das Berufungsurteil nicht mehr Revision einlegen. Hat der Angeklagte, der Erziehungsberechtigte oder der gesetzliche Vertreter eine zulässige Berufung eingelegt, so steht gegen das Berufungsurteil keinem von ihnen das Rechtsmittel der Revision zu.</P><P>(3) Der Erziehungsberechtigte oder der gesetzliche Vertreter kann das von ihm eingelegte Rechtsmittel nur mit Zustimmung des Angeklagten zurücknehmen.</P><P>(4) Soweit ein Beteiligter nach Absatz 1 Satz 1 an der Anfechtung einer Entscheidung gehindert ist oder nach Absatz 2 kein Rechtsmittel gegen die Berufungsentscheidung einlegen kann, gilt § 356a der Strafprozessordnung entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 55 Abs. 1 Satz 1 and Satz 2** (Ausschluss der Anfechtung einer Entscheidung, in der lediglich Erziehungsmaßregeln oder Zuchtmittel angeordnet sind oder die Auswahl und Anordnung dem Familiengericht überlassen ist, wegen des Umfangs oder weil andere oder weitere Maßnahmen hätten angeordnet werden sollen; Ausnahme, wenn der Richter Hilfe zur Erziehung nach § 12 Nr. 2 angeordnet hat). Out of scope: § 55 Abs. 2 (Ausschluss der Revision nach zulässiger Berufung), Abs. 3 (Zurücknahme nur mit Zustimmung des Angeklagten) and Abs. 4 (entsprechende Anwendung des § 356a StPO). The legal consequence of Satz 1 (die Entscheidung „kann nicht … angefochten werden“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `entscheidung_nur_erziehungsmassregeln_oder_zuchtmittel` | „Eine Entscheidung, in der lediglich Erziehungsmaßregeln oder Zuchtmittel angeordnet oder die Auswahl und Anordnung von Erziehungsmaßregeln dem Familiengericht überlassen sind“ | BOOL | `trigger` |
| `anfechtung_umfang_oder_andere_massnahmen` | „kann nicht wegen des Umfangs der Maßnahmen und nicht deshalb angefochten werden, weil andere oder weitere Erziehungsmaßregeln oder Zuchtmittel hätten angeordnet werden sollen oder weil die Auswahl und Anordnung der Erziehungsmaßregeln dem Familiengericht überlassen worden sind“ (the contest grounds named in the bar) | BOOL | condition in `holds` |
| `richter_hilfe_zur_erziehung_angeordnet` | „Diese Vorschrift gilt nicht, wenn der Richter angeordnet hat, Hilfe zur Erziehung nach § 12 Nr. 2 in Anspruch zu nehmen.“ (Satz 2, exception) | BOOL | negated condition in `holds` |

The slice states no number in Abs. 1, so no integer element is used. Abs. 1 is a Boolean rule with three conditions; the contest grounds are modelled as one element because the statute names them as alternatives of the same bar.

## Verdict rule

- **`Silent`:** `entscheidung_nur_erziehungsmassregeln_oder_zuchtmittel` is false. The bar is not engaged.
- **`Holds`:** the trigger is true, the contest rests on one of the grounds named in Satz 1, and the Satz 2 exception does not apply.
- **`Negated`:** the trigger is true, but the contest does not rest on a named ground, or the Satz 2 exception applies.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: one Holds, three Negated, three Silent, and one isolated flip per element from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `richter_hilfe_zur_erziehung_angeordnet` set to true, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/anfechtender.json` (anfechtende Partei) and `seats/entscheidendes_gericht.json` (erlassendes Gericht) map the same three core fields. The trigger question on each seat names both alternatives: „lediglich Erziehungsmaßregeln oder Zuchtmittel angeordnet“ and „Auswahl und Anordnung dem Familiengericht überlassen“. The contest-ground question names all three alternatives: Umfang der Maßnahmen, andere oder weitere Maßnahmen, and Überlassung an das Familiengericht. The exception question names the Richter order under § 12 Nr. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
