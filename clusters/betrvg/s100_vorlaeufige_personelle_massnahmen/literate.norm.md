# BetrVG § 100 — Vorläufige personelle Maßnahmen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 100, 176844, 178207, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>(1) Der Arbeitgeber kann, wenn dies aus sachlichen Gründen dringend erforderlich ist, die personelle Maßnahme im Sinne des § 99 Abs. 1 Satz 1 vorläufig durchführen, bevor der Betriebsrat sich geäußert oder wenn er die Zustimmung verweigert hat. Der Arbeitgeber hat den Arbeitnehmer über die Sach- und Rechtslage aufzuklären.</P><P>(2) Der Arbeitgeber hat den Betriebsrat unverzüglich von der vorläufigen personellen Maßnahme zu unterrichten. Bestreitet der Betriebsrat, dass die Maßnahme aus sachlichen Gründen dringend erforderlich ist, so hat er dies dem Arbeitgeber unverzüglich mitzuteilen. In diesem Fall darf der Arbeitgeber die vorläufige personelle Maßnahme nur aufrechterhalten, wenn er innerhalb von drei Tagen beim Arbeitsgericht die Ersetzung der Zustimmung des Betriebsrats und die Feststellung beantragt, dass die Maßnahme aus sachlichen Gründen dringend erforderlich war.</P><P>(3) Lehnt das Gericht durch rechtskräftige Entscheidung die Ersetzung der Zustimmung des Betriebsrats ab oder stellt es rechtskräftig fest, dass offensichtlich die Maßnahme aus sachlichen Gründen nicht dringend erforderlich war, so endet die vorläufige personelle Maßnahme mit Ablauf von zwei Wochen nach Rechtskraft der Entscheidung. Von diesem Zeitpunkt an darf die personelle Maßnahme nicht aufrechterhalten werden.</P></Content>
```

## Modelled subsection

This cluster models **§ 100 Abs. 2 Satz 3** only, the sentence that conditions the maintenance of a provisional personnel measure on an application to the labour court within three days. Abs. 1 (conditions for taking the measure), Abs. 2 Satz 1 and 2 (notification and dispute), and Abs. 3 (end of the measure after a final decision) are out of scope.

## Tatbestand → elements

The statutory words are quoted from the slice above; each element is a condition, and the legal consequence ("darf ... aufrechterhalten werden") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `bestritten` (trigger) | BOOL | "Bestreitet der Betriebsrat, dass die Maßnahme aus sachlichen Gründen dringend erforderlich ist" | The works council disputes urgency. If false the verdict is `Silent`. |
| `beim_arbeitsgericht` | BOOL | "beim Arbeitsgericht" | The application is filed with the labour court. |
| `ersetzung_und_feststellung` | BOOL | "die Ersetzung der Zustimmung des Betriebsrats und die Feststellung beantragt, dass die Maßnahme aus sachlichen Gründen dringend erforderlich war" | The application covers both requests. |
| `frist_tage` | DAYS (0 to 365) | "innerhalb von drei Tagen" | Days until the application is filed. The threshold is `le 3`. |

## Verdict rule

- **`Silent`:** `bestritten` is false. § 100 Abs. 2 Satz 3 is not engaged.
- **`Holds`:** `bestritten` is true and `beim_arbeitsgericht`, `ersetzung_und_feststellung` and `frist_tage ≤ 3` all hold.
- **`Negated`:** `bestritten` is true and at least one of the other three conditions fails.

The integer threshold is the only numeric statement in the slice ("drei Tagen"). Its boundary is 3 (Holds) versus 4 (Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `silent_witness`, `negated_witness` and `holds_witness`; `boundary_witness` (3 days versus 4 days, differing only in `frist_tage`); and `holds_requires_all_elements` and `silent_requires_no_dispute` as general lemmas. `export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/arbeitgeber.json` and `seats/betriebsrat.json` map the same four core fields under the employer's and the works council's terminology. Both cover every statutory alternative of each element, including the two requests joined by "und" in `ersetzung_und_feststellung`.

## Scope limits

- Only Abs. 2 Satz 3 is modelled. Abs. 1, Abs. 2 Satz 1 and 2, and Abs. 3 are out of scope.
- The verdict does not decide whether the measure was in fact urgent on objective grounds, nor whether the court grants the application.
- The cluster does not model the Zustimmungsverfahren of § 99 that § 100 refers to.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
