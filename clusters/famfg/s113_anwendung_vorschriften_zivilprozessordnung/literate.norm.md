# FamFG § 113 — Anwendung von Vorschriften der Zivilprozessordnung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 113, 258934, 261260, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) In Ehesachen und Familienstreitsachen sind die §§ 2 bis 22, 23 bis 37, 40 bis 45, 46 Absatz 1 Satz 1 und 2 und Absatz 2 sowie die §§ 47 und 48 sowie 76 bis 96 nicht anzuwenden. Es gelten die Allgemeinen Vorschriften der Zivilprozessordnung und die Vorschriften der Zivilprozessordnung über das Verfahren vor den Landgerichten entsprechend.</P><P>(2) In Familienstreitsachen gelten die Vorschriften der Zivilprozessordnung über den Urkunden- und Wechselprozess und über das Mahnverfahren entsprechend.</P><P>(3) In Ehesachen und Familienstreitsachen ist § 227 Abs. 3 der Zivilprozessordnung nicht anzuwenden.</P><P>(4) In Ehesachen sind die Vorschriften der Zivilprozessordnung über <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Folgen der unterbliebenen oder verweigerten Erklärung über Tatsachen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Voraussetzungen einer Klageänderung,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Bestimmung der Verfahrensweise, den frühen ersten Termin, das schriftliche Vorverfahren und die Klageerwiderung,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die Güteverhandlung,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">die Wirkung des gerichtlichen Geständnisses,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">das Anerkenntnis,</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">die Folgen der unterbliebenen oder verweigerten Erklärung über die Echtheit von Urkunden,</LA></DD><DT>8.</DT><DD Font="normal"><LA Size="normal">den Verzicht auf die Beeidigung des Gegners sowie von Zeugen oder Sachverständigen</LA></DD></DL>nicht anzuwenden.</P><P>(5) Bei der Anwendung der Zivilprozessordnung tritt an die Stelle der Bezeichnung <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Prozess oder Rechtsstreit die Bezeichnung Verfahren,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Klage die Bezeichnung Antrag,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Kläger die Bezeichnung Antragsteller,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Beklagter die Bezeichnung Antragsgegner,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Partei die Bezeichnung Beteiligter.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **Abs. 1 Satz 1** (`In Ehesachen und Familienstreitsachen sind die §§ 2 bis 22, 23 bis 37, 40 bis 45, 46 Absatz 1 Satz 1 und 2 und Absatz 2 sowie die §§ 47 und 48 sowie 76 bis 96 nicht anzuwenden.`). Abs. 1 Satz 2, Abs. 2, Abs. 3, Abs. 4 and Abs. 5 are out of scope for this cluster.

| Element id | Kind | Statutory words (verbatim slice) | Meaning |
|---|---|---|---|
| `ehesache` (E1) | BOOL | `In Ehesachen` | the proceeding is a marriage case |
| `familienstreitsache` (E2) | BOOL | `Familienstreitsachen` | the proceeding is a family dispute case |
| `vorschrift_in_abs1_liste` (E3) | BOOL | `die §§ 2 bis 22, 23 bis 37, 40 bis 45, 46 Absatz 1 Satz 1 und 2 und Absatz 2 sowie die §§ 47 und 48 sowie 76 bis 96` | the provision belongs to the listed group |

The consequence words `sind ... nicht anzuwenden` are not an element. They are the Rechtsfolge that `Holds` already expresses.

## Verdict rule

- **Trigger:** `any [E1, E2]`. If neither Ehesache nor Familienstreitsache holds, the verdict is `Silent` (Abs. 1 Satz 1 is not engaged).
- **Holds:** `all [any [E1, E2], E3]`. The scope is engaged and the provision is one of the listed ones, so the exclusion applies.
- **Negated:** the scope is engaged but E3 is false (the provision is not in the listed group).

## Witnesses

`core.lean`:
- `silent_witness`, `negated_witness`, `holds_witness` (decided by `decide`).
- `boundary_witness`: `factsNegated` and `factsHolds` differ only in E3, and the verdict moves from Negated to Holds.
- `holds_requires_all_elements` (Holds forces E1 or E2, and E3) and `silent_requires_no_scope`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Scope limits

- Only the three conditions above are modelled. The concrete content of each listed provision (`§§ 2 bis 22` and the rest) is not formalized; it is a Boolean input.
- The two scope alternatives E1 and E2 are kept as separate elements because the text names them separately. Their meaning (what counts as Ehesache or Familienstreitsache) is not defined in the verbatim slice and is not decided here.
- Abs. 1 Satz 2 (`Es gelten die Allgemeinen Vorschriften ... entsprechend`) and Abs. 2 through Abs. 5 are separate rules and are not part of this verdict.

## Opposing seats

`seats/antragsteller.json` and `seats/antragsgegner.json` map the same three element ids (E1, E2, E3) with each seat's own wording. Both seats cover the full list of alternatives in E3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
