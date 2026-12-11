# StPO § 267 — Urteilsgründe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stpo, § 267, 671181, 675328, c2ee21be59fb0cabc9570e8f5577fa1a105acce6b59e7689a4bb5e324ea393f9) -->
```xml-slice
<Content><P>(1) Wird der Angeklagte verurteilt, so müssen die Urteilsgründe die für erwiesen erachteten Tatsachen angeben, in denen die gesetzlichen Merkmale der Straftat gefunden werden. Soweit der Beweis aus anderen Tatsachen gefolgert wird, sollen auch diese Tatsachen angegeben werden. Auf Abbildungen, die sich bei den Akten befinden, kann hierbei wegen der Einzelheiten verwiesen werden.</P><P>(2) Waren in der Verhandlung vom Strafgesetz besonders vorgesehene Umstände behauptet worden, welche die Strafbarkeit ausschließen, vermindern oder erhöhen, so müssen die Urteilsgründe sich darüber aussprechen, ob diese Umstände für festgestellt oder für nicht festgestellt erachtet werden.</P><P>(3) Die Gründe des Strafurteils müssen ferner das zur Anwendung gebrachte Strafgesetz bezeichnen und die Umstände anführen, die für die Zumessung der Strafe bestimmend gewesen sind. Macht das Strafgesetz Milderungen von dem Vorliegen minder schwerer Fälle abhängig, so müssen die Urteilsgründe ergeben, weshalb diese Umstände angenommen oder einem in der Verhandlung gestellten Antrag entgegen verneint werden; dies gilt entsprechend für die Verhängung einer Freiheitsstrafe in den Fällen des § 47 des Strafgesetzbuches. Die Urteilsgründe müssen auch ergeben, weshalb ein besonders schwerer Fall nicht angenommen wird, wenn die Voraussetzungen erfüllt sind, unter denen nach dem Strafgesetz in der Regel ein solcher Fall vorliegt; liegen diese Voraussetzungen nicht vor, wird aber gleichwohl ein besonders schwerer Fall angenommen, so gilt Satz 2 entsprechend. Die Urteilsgründe müssen ferner ergeben, weshalb die Strafe zur Bewährung ausgesetzt oder einem in der Verhandlung gestellten Antrag entgegen nicht ausgesetzt worden ist; dies gilt entsprechend für die Verwarnung mit Strafvorbehalt und das Absehen von Strafe. Ist dem Urteil eine Verständigung (§ 257c) vorausgegangen, ist auch dies in den Urteilsgründen anzugeben.</P><P>(4) Verzichten alle zur Anfechtung Berechtigten auf Rechtsmittel oder wird innerhalb der Frist kein Rechtsmittel eingelegt, so müssen die erwiesenen Tatsachen, in denen die gesetzlichen Merkmale der Straftat gefunden werden, und das angewendete Strafgesetz angegeben werden; bei Urteilen, die nur auf Geldstrafe lauten oder neben einer Geldstrafe ein Fahrverbot oder die Entziehung der Fahrerlaubnis und damit zusammen die Einziehung des Führerscheins anordnen, oder bei Verwarnungen mit Strafvorbehalt kann hierbei auf den zugelassenen Anklagesatz, auf die Anklage gemäß § 418 Abs. 3 Satz 2 oder den Strafbefehl sowie den Strafbefehlsantrag verwiesen werden. Absatz 3 Satz 5 gilt entsprechend. Den weiteren Inhalt der Urteilsgründe bestimmt das Gericht unter Berücksichtigung der Umstände des Einzelfalls nach seinem Ermessen. Die Urteilsgründe können innerhalb der in § 275 Abs. 1 Satz 2 vorgesehenen Frist ergänzt werden, wenn gegen die Versäumung der Frist zur Einlegung des Rechtsmittels Wiedereinsetzung in den vorigen Stand gewährt wird.</P><P>(5) Wird der Angeklagte freigesprochen, so müssen die Urteilsgründe ergeben, ob der Angeklagte für nicht überführt oder ob und aus welchen Gründen die für erwiesen angenommene Tat für nicht strafbar erachtet worden ist. Verzichten alle zur Anfechtung Berechtigten auf Rechtsmittel oder wird innerhalb der Frist kein Rechtsmittel eingelegt, so braucht nur angegeben zu werden, ob die dem Angeklagten zur Last gelegte Straftat aus tatsächlichen oder rechtlichen Gründen nicht festgestellt worden ist. Absatz 4 Satz 4 ist anzuwenden.</P><P>(6) Die Urteilsgründe müssen auch ergeben, weshalb eine Maßregel der Besserung und Sicherung angeordnet, eine Entscheidung über die Sicherungsverwahrung vorbehalten oder einem in der Verhandlung gestellten Antrag entgegen nicht angeordnet oder nicht vorbehalten worden ist. Ist die Fahrerlaubnis nicht entzogen oder eine Sperre nach § 69a Abs. 1 Satz 3 des Strafgesetzbuches nicht angeordnet worden, obwohl dies nach der Art der Straftat in Betracht kam, so müssen die Urteilsgründe stets ergeben, weshalb die Maßregel nicht angeordnet worden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 267 Abs. 2 Satz 1** (Urteilsgründe zu in der Verhandlung behaupteten Umständen). The other subsections (Abs. 1, Abs. 3 to Abs. 6) are out of scope and are not modelled in this cluster.

| Element id | Words of the slice (Abs. 2 Satz 1) | Role |
|---|---|---|
| `umstand_behauptet` | „Waren in der Verhandlung … behauptet worden“ | trigger |
| `gesetzlich_besonders_vorgesehen` | „vom Strafgesetz besonders vorgesehene Umstände“ | holds |
| `wirkt_auf_strafbarkeit` | „welche die Strafbarkeit ausschließen, vermindern oder erhöhen“ | holds |

The three alternatives of the last element (ausschließen, vermindern, erhöhen) are one Boolean input; the seat questions cover all three.

Consequence (not an element): „so müssen die Urteilsgründe sich darüber aussprechen, ob diese Umstände für festgestellt oder für nicht festgestellt erachtet werden“. `Holds` means this consequence applies.

## Verdict rule

- **Silent:** `umstand_behauptet` is false. Abs. 2 Satz 1 is not engaged.
- **Holds:** `umstand_behauptet`, `gesetzlich_besonders_vorgesehen` and `wirkt_auf_strafbarkeit` are all true.
- **Negated:** `umstand_behauptet` is true and at least one of the two other elements is false.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`): `silent_witness`, `negated_witness`, `holds_witness`, `boundary_witness` (two inputs differing only in `gesetzlich_besonders_vorgesehen`, Negated versus Holds), `holds_requires_all_elements`, `silent_requires_no_claim`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json`: six cases with distinct inputs, covering Holds, Negated and Silent, and one isolated flip per element.

## Scope and limits

- The model takes the three conditions as Boolean inputs. It does not decide whether a given circumstance is a Strafbarkeitsumstand or whether it was proven.
- Abs. 1 (Tatsachen, Beweis aus anderen Tatsachen), Abs. 3 (Strafzumessung, minder schwerer Fall), Abs. 4 (Rechtsmittelverzicht), Abs. 5 (Freispruch) and Abs. 6 (Maßregeln) are out of scope.
- Seat questions are neutral information prompts for the two parties; they are not advice.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
