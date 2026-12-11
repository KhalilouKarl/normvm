# JGG § 30 — Verhängung der Jugendstrafe; Tilgung des Schuldspruchs

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(jgg, § 30, 96581, 97208, 5049ffa276569e6e739d22458f55635219f467c2c1d84c2f1c70d6ed332eac85) -->
```xml-slice
<Content><P>(1) Stellt sich vor allem durch schlechte Führung des Jugendlichen während der Bewährungszeit heraus, daß die in dem Schuldspruch mißbilligte Tat auf schädliche Neigungen von einem Umfang zurückzuführen ist, daß eine Jugendstrafe erforderlich ist, so erkennt das Gericht auf die Strafe, die es im Zeitpunkt des Schuldspruchs bei sicherer Beurteilung der schädlichen Neigungen des Jugendlichen ausgesprochen hätte. § 26 Absatz 3 Satz 3 gilt entsprechend.</P><P>(2) Liegen die Voraussetzungen des Absatzes 1 Satz 1 nach Ablauf der Bewährungszeit nicht vor, so wird der Schuldspruch getilgt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 30 Abs. 1 Satz 1** (Verhängung der Jugendstrafe nach Feststellung schlechter Führung während der Bewährungszeit). The other parts are out of scope: § 30 Abs. 1 Satz 2 (Verweis auf § 26 Abs. 3 Satz 3, entsprechende Geltung), and § 30 Abs. 2 (Tilgung des Schuldspruchs, wenn die Voraussetzungen nach Ablauf der Bewährungszeit nicht vorliegen). The legal consequence of Satz 1 (das Gericht erkennt auf die Strafe) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1 Satz 1) | Kind | Role |
|---|---|---|---|
| `bewaehrungszeit_fuehrung_herausgestellt` | „Stellt sich vor allem durch schlechte Führung des Jugendlichen während der Bewährungszeit heraus“ | BOOL | `trigger` |
| `tat_auf_schaedliche_neigungen_zurueckzufuehren` | „daß die in dem Schuldspruch mißbilligte Tat auf schädliche Neigungen … zurückzuführen ist“ | BOOL | condition in `holds` |
| `umfang_jugendstrafe_erforderlich` | „von einem Umfang zurückzuführen ist, daß eine Jugendstrafe erforderlich ist“ | BOOL | condition in `holds` |

The slice states no number in Abs. 1 Satz 1, so no integer element is used. The words „vor allem“ are kept in the trigger label as written; the trigger is modelled as the finding in the statute's words, not as a separate evidential test.

## Verdict rule

- **`Silent`:** `bewaehrungszeit_fuehrung_herausgestellt` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `tat_auf_schaedliche_neigungen_zurueckzufuehren` and `umfang_jugendstrafe_erforderlich` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six distinct input vectors: one Holds, one Silent with all conditions false, one Silent with the trigger flipped from the Holds vector, two Negated (one per condition flipped from the Holds vector), and one Negated with both conditions false.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `tat_auf_schaedliche_neigungen_zurueckzufuehren` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/jugendgericht.json` (erkennendes Jugendgericht) and `seats/jugendlicher.json` (betroffene Person) map the same three core fields. The trigger question on each seat names the evidential basis „vor allem durch schlechte Führung … während der Bewährungszeit“. The attribution question names the „mißbilligte Tat“ and „schädliche Neigungen“. The extent question names both limbs of „von einem Umfang … daß eine Jugendstrafe erforderlich ist“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
