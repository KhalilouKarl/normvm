# BDG § 13 — Bemessung der Disziplinarmaßnahme

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bdg, § 13, 42681, 45481, 0d93a519b6be6b9dac276c39cbb92bb34378ac5996fd8f23476241a8e4f74426) -->
```xml-slice
<Content><P>(1) Die Disziplinarmaßnahme ist nach der Schwere des Dienstvergehens zu bemessen. Das Persönlichkeitsbild des Beamten ist angemessen zu berücksichtigen. Ferner soll berücksichtigt werden, in welchem Umfang der Beamte das Vertrauen des Dienstherrn oder der Allgemeinheit beeinträchtigt hat.</P><P>(2) Um den Beamten zur Pflichterfüllung anzuhalten, kann als Disziplinarmaßnahme ausgesprochen werden: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">ein Verweis, wenn der Beamte durch ein leichtes Dienstvergehen das Vertrauen des Dienstherrn oder der Allgemeinheit in die pflichtgemäße Amtsführung geringfügig beeinträchtigt hat,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">eine Geldbuße, wenn der Beamte durch ein leichtes bis mittelschweres Dienstvergehen das Vertrauen des Dienstherrn oder der Allgemeinheit in die pflichtgemäße Amtsführung nicht nur geringfügig beeinträchtigt hat,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">eine Kürzung der Dienstbezüge, wenn der Beamte durch ein mittelschweres Dienstvergehen das Vertrauen des Dienstherrn oder der Allgemeinheit in die pflichtgemäße Amtsführung erheblich beeinträchtigt hat,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">eine Kürzung des Ruhegehalts, wenn der Ruhestandsbeamte ein mittelschweres Dienstvergehen begangen hat, das geeignet ist, das Ansehen des öffentlichen Dienstes oder des Berufsbeamtentums erheblich zu beeinträchtigen,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">eine Zurückstufung, wenn der Beamte durch ein mittelschweres bis schweres Dienstvergehen das Vertrauen des Dienstherrn oder der Allgemeinheit in die pflichtgemäße Amtsführung nachhaltig erschüttert hat.</LA></DD></DL>Eine Kürzung des Ruhegehalts kann auch ausgesprochen werden, wenn das Dienstvergehen ganz oder teilweise vor dem Eintritt des Beamten in den Ruhestand begangen wurde. Eine Zurückstufung darf unter den Voraussetzungen des Satzes 1 Nummer 5 auch ausgesprochen werden, wenn das Verbleiben des Beamten im bisherigen Amt dem Dienstherrn oder der Allgemeinheit nicht zugemutet werden kann.</P><P>(3) Ein schweres Dienstvergehen liegt in der Regel bei einer Mitgliedschaft in einer vom Bundesverfassungsgericht für verfassungswidrig erklärten Partei oder einer unanfechtbar verbotenen Vereinigung oder einer Ersatzorganisation einer solchen Partei oder Vereinigung vor.</P><P>(4) Ein Beamter, der durch ein schweres Dienstvergehen das Vertrauen des Dienstherrn oder der Allgemeinheit endgültig verloren hat, ist aus dem Beamtenverhältnis zu entfernen. Dem Ruhestandsbeamten wird das Ruhegehalt aberkannt, wenn er als noch im Dienst befindlicher Beamter aus dem Beamtenverhältnis hätte entfernt werden müssen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 13 Abs. 4 Satz 1 BDG** (the sentence "Ein Beamter, der durch ein schweres Dienstvergehen das Vertrauen des Dienstherrn oder der Allgemeinheit endgültig verloren hat, ist aus dem Beamtenverhältnis zu entfernen."). Out of scope: Abs. 1, Abs. 2 (Nr. 1 to 5 and the Sätze 2 and 3), Abs. 3, and Abs. 4 Satz 2 (Ruhestandsbeamter).

| Element id | Kind | Words of the slice (Abs. 4 Satz 1) | Role |
|---|---|---|---|
| `beamter` | BOOL | "Ein Beamter" | condition |
| `schweres_dienstvergehen` | BOOL | "durch ein schweres Dienstvergehen" | trigger |
| `vertrauen_endgueltig_verloren` | BOOL | "das Vertrauen des Dienstherrn oder der Allgemeinheit endgültig verloren hat" | condition |

The legal consequence "ist aus dem Beamtenverhältnis zu entfernen" is not an element. `Holds` means that this consequence applies.

Seat questions cover both alternatives of the trust element: "des Dienstherrn oder der Allgemeinheit".

## Verdict rule

- **`Silent`:** `schweres_dienstvergehen` is false. The norm is not engaged.
- **`Holds`:** `schweres_dienstvergehen` is true, and `beamter` and `vertrauen_endgueltig_verloren` are both true.
- **`Negated`:** `schweres_dienstvergehen` is true, and at least one of `beamter` and `vertrauen_endgueltig_verloren` is false.

## Witnesses

`core.lean`: `silent_witness`, `negated_witness`, `holds_witness`, `boundary_witness` (two inputs differing only in `vertrauen_endgueltig_verloren`, Negated versus Holds), `holds_requires_all_elements` and `silent_requires_no_offence`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds six vectors: all conditions, each single condition flipped from the Holds vector (two Negated, one Silent for the trigger), an all-false vector (Silent), and a vector with two conditions false (Negated).

## Scope and limits

- The Bool `schweres_dienstvergehen` is taken as an input. The presumption in Abs. 3 (Mitgliedschaft in einer für verfassungswidrig erklärten Partei) is not modelled.
- Degrees of severity (leicht, mittelschwer, schwer) are not modelled, because only the Abs. 4 condition is in scope.
- No integer elements: the sentence states no number.

## Verbatim-source note

The `@ref` block above is the pinned slice. The element words in the table are copied from that slice.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
