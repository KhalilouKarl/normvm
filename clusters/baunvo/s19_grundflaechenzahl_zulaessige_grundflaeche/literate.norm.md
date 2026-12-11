# BauNVO § 19 — Grundflächenzahl, zulässige Grundfläche

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 19, 55649, 58069, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Die Grundflächenzahl gibt an, wieviel Quadratmeter Grundfläche je Quadratmeter Grundstücksfläche im Sinne des Absatzes 3 zulässig sind.</P><P>(2) Zulässige Grundfläche ist der nach Absatz 1 errechnete Anteil des Baugrundstücks, der von baulichen Anlagen überdeckt werden darf.</P><P>(3) Für die Ermittlung der zulässigen Grundfläche ist die Fläche des Baugrundstücks maßgebend, die im Bauland und hinter der im Bebauungsplan festgesetzten Straßenbegrenzungslinie liegt. Ist eine Straßenbegrenzungslinie nicht festgesetzt, so ist die Fläche des Baugrundstücks maßgebend, die hinter der tatsächlichen Straßengrenze liegt oder die im Bebauungsplan als maßgebend für die Ermittlung der zulässigen Grundfläche festgesetzt ist.</P><P>(4) Bei der Ermittlung der Grundfläche sind die Grundflächen von <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Garagen und Stellplätzen mit ihren Zufahrten,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Nebenanlagen im Sinne des § 14,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">baulichen Anlagen unterhalb der Geländeoberfläche, durch die das Baugrundstück lediglich unterbaut wird,</LA></DD></DL>mitzurechnen. Die zulässige Grundfläche darf durch die Grundflächen der in Satz 1 bezeichneten Anlagen bis zu 50 vom Hundert überschritten werden, höchstens jedoch bis zu einer Grundflächenzahl von 0,8; weitere Überschreitungen in geringfügigem Ausmaß können zugelassen werden. Im Bebauungsplan können von Satz 2 abweichende Bestimmungen getroffen werden. Soweit der Bebauungsplan nichts anderes festsetzt, kann im Einzelfall von der Einhaltung der sich aus Satz 2 ergebenden Grenzen abgesehen werden <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei Überschreitungen mit geringfügigen Auswirkungen auf die natürlichen Funktionen des Bodens oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wenn die Einhaltung der Grenzen zu einer wesentlichen Erschwerung der zweckentsprechenden Grundstücksnutzung führen würde.</LA></DD></DL></P><P>(5) Soweit der Bebauungsplan nichts anderes festsetzt, darf die zulässige Grundfläche in Gewerbe-, Industrie- und sonstigen Sondergebieten durch die Grundflächen von Anlagen zur Erzeugung von Strom und Wärme aus solarer Strahlungsenergie und Windenergie überschritten werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 19 Abs. 4 Satz 2** (Überschreitung der zulässigen Grundfläche durch die Grundflächen der in Satz 1 bezeichneten Anlagen, begrenzt auf 50 vom Hundert und auf eine Grundflächenzahl von 0,8). The other parts are out of scope: § 19 Abs. 1 and 2 (Begriffsbestimmungen der Grundflächenzahl und der zulässigen Grundfläche), Abs. 3 (Maßstab der Grundstücksfläche), the Satz 1 enumeration of Nr. 1 to 3 (referred to by the trigger, not split into elements), the Satz 3 and Satz 4 deviations by Bebauungsplan or in the individual case, the discretionary extension for „weitere Überschreitungen in geringfügigem Ausmaß“ at the end of Satz 2, and Abs. 5 (Gewerbe-, Industrie- und Sondergebiete, Strom- und Wärmeerzeugung). The consequence of Satz 2 (die zulässige Grundfläche darf überschritten werden) is not an element; `Holds` means that the overrun lies within the two caps of Satz 2.

Integer elements use Basispunkte (1 = 0,01 %), because the slice states percentages and ratios and no euro amounts or days. „50 vom Hundert“ is 5000, and the Grundflächenzahl „0,8“ is 8000.

| Element id | Words of the slice (Abs. 4 Satz 1 and 2) | Kind | Role |
|---|---|---|---|
| `anlagen_satz1_ueberschreitung` | „Die zulässige Grundfläche darf durch die Grundflächen der in Satz 1 bezeichneten Anlagen … überschritten werden“ | BOOL | `trigger` |
| `ueberschreitung_bps` | „bis zu 50 vom Hundert überschritten werden“ (upper limit 5000 Basispunkte) | BPS | condition in `holds`, `le 5000` |
| `grz_bps` | „höchstens jedoch bis zu einer Grundflächenzahl von 0,8“ (upper limit 8000 Basispunkte) | BPS | condition in `holds`, `le 8000` |

The trigger refers to the installations of Satz 1 (Nr. 1 Garagen und Stellplätze mit ihren Zufahrten, Nr. 2 Nebenanlagen im Sinne des § 14, Nr. 3 bauliche Anlagen unterhalb der Geländeoberfläche, durch die das Baugrundstück lediglich unterbaut wird). The enumeration is referenced, not split into elements. Each Nr. is an alternative of the trigger, and the seat questions cover all three.

## Verdict rule

- **`Silent`:** `anlagen_satz1_ueberschreitung` is false. The overrun is not caused by the installations of Satz 1, and the rule is not engaged.
- **`Holds`:** the trigger is true, `ueberschreitung_bps` is at most 5000, and `grz_bps` is at most 8000.
- **`Negated`:** the trigger is true, and at least one of the two caps is exceeded.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: one Holds at both caps, one low-overrun Holds, one Silent, two single-cap Negated cases (one per integer element, each one step over the cap), one Negated case in which only the Grundflächenzahl cap is exceeded, and one Silent case that flips the trigger from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds vector (5000 Basispunkte) and the same vector with `ueberschreitung_bps` set to 5001, which gives Negated.
- `holds_requires_all_elements`: Holds implies the trigger and both caps.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/bauherr.json` (Bauherrschaft / Antragstellende) and `seats/bauaufsicht.json` (Bauaufsichtsbehörde) map the same three core fields. The trigger question on each seat names all three alternatives of Satz 1 (Garagen und Stellplätze mit Zufahrten, Nebenanlagen nach § 14, unterirdische Unterbauung). The two cap questions name the 50 vom Hundert limit and the Grundflächenzahl 0,8 limit.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
