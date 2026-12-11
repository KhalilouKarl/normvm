# ArbGG § 46 — Grundsatz

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(arbgg, § 46, 70086, 71856, 50e6cb2e74891b81469a2c2cb370d1ac5eda662313436f10939fba74425c21a8) -->
```xml-slice
<Content><P>(1) Das Urteilsverfahren findet in den in § 2 Abs. 1 bis 4 bezeichneten bürgerlichen Rechtsstreitigkeiten Anwendung.</P><P>(2) Für das Urteilsverfahren des ersten Rechtszugs gelten die Vorschriften der Zivilprozeßordnung über das Verfahren vor den Amtsgerichten entsprechend, soweit dieses Gesetz nichts anderes bestimmt. Die Vorschriften über den frühen ersten Termin zur mündlichen Verhandlung und das schriftliche Vorverfahren (§§ 275 bis 277 der Zivilprozessordnung), über das vereinfachte Verfahren (§ 495a der Zivilprozessordnung), über den Urkunden- und Wechselprozess (§§ 592 bis 605a der Zivilprozessordnung), über die Entscheidung ohne mündliche Verhandlung (§ 128 Absatz 2 der Zivilprozessordnung), über die Förderung von Videoverhandlungen bei Terminsänderungsanträgen (§ 227 Absatz 1 Satz 3 und Absatz 4 der Zivilprozessordnung), über die Verlegung von Terminen in der Zeit vom 1. Juli bis 31. August (§ 227 Absatz 3 Satz 1 der Zivilprozessordnung) und die Äußerung über Bedenken gegen eine Videoverhandlung in der Klageschrift und der Klageerwiderung (§ 253 Absatz 3 Nummer 4 und § 277 Absatz 1 Satz 2 Nummer 2 der Zivilprozessordnung) finden keine Anwendung. § 127 Abs. 2 der Zivilprozessordnung findet mit der Maßgabe Anwendung, dass die sofortige Beschwerde bei Bestandsschutzstreitigkeiten unabhängig von dem Streitwert zulässig ist. Abweichend von § 160 Absatz 1 Nummer 4 der Zivilprozessordnung enthält das Protokoll die Namen der erschienenen Parteien, Nebenintervenienten, Vertreter, Bevollmächtigten, Beistände, Zeugen und Sachverständigen sowie im Fall der §§ 50a und 58 Absatz 4 die Angabe, wer an der Verhandlung oder der Beweisaufnahme per Bild- und Tonübertragung teilnimmt.</P></Content>
```

## Modelled subsection

This cluster models **§ 46 Abs. 2 Satz 1** only: "Für das Urteilsverfahren des ersten Rechtszugs gelten die Vorschriften der Zivilprozeßordnung über das Verfahren vor den Amtsgerichten entsprechend, soweit dieses Gesetz nichts anderes bestimmt." Out of scope: § 46 Abs. 1 (scope sentence referring to § 2 Abs. 1 bis 4), the list of excluded ZPO provisions and the § 127 Abs. 2 and § 160 Abs. 1 Nr. 4 modifications in Abs. 2 Satz 2 bis 4 (other sentences of the same subsection), and the consequence itself. `Holds` means that the ZPO provisions on Amtsgerichts procedure apply by analogy.

## Tatbestand → elements

| Element id | Statutory words (slice) | Role |
|---|---|---|
| `urteilsverfahren` | "Für das Urteilsverfahren" | E1, trigger |
| `erster_rechtszug` | "des ersten Rechtszugs" | E2 |
| `kein_abweichendes_arbgg` | "soweit dieses Gesetz nichts anderes bestimmt" | E3 |

All three elements are Boolean conditions. The consequence ("gelten die Vorschriften ... entsprechend") is not an element. The slice states no number, so no integer element is used.

## Verdict rule

- **`Silent`:** `urteilsverfahren` is false. § 46 Abs. 2 Satz 1 is not engaged (trigger).
- **`Holds`:** `urteilsverfahren`, `erster_rechtszug` and `kein_abweichendes_arbgg` all hold.
- **`Negated`:** `urteilsverfahren` holds, but at least one of `erster_rechtszug` and `kein_abweichendes_arbgg` fails.

`manifest.json` `holds` = `all` of the three elements; `trigger` = `urteilsverfahren`.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `holds_witness`, `negated_witness`, `silent_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsHolds` and `factsNegated` differ only in `erster_rechtszug` (true versus false), and the verdict flips from Holds to Negated.
- `holds_requires_all_elements`: Holds forces all three elements.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six cases with distinct input vectors: the Holds vector, one isolated flip per element from it (`ARBGG46-C2`, `ARBGG46-C3`, `ARBGG46-C4`), and two further vectors (`ARBGG46-C5`, `ARBGG46-C6`).

## Opposing seats

Two seats map the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Each seat question covers the statutory words of its element.

## Scope and limits

This is a formal model of the conditions in § 46 Abs. 2 Satz 1 as Boolean inputs. The inputs are supplied by the user and are not checked against any case file. The meaning of "Urteilsverfahren" and "Rechtszug" is taken from the slice's own wording and is not further defined here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
