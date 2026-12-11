# BVFG § 4 — Spätaussiedler

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bvfg, § 4, 9034, 11236, a85b27087d32cd86f2551399430405dc1247cb2441c0d5c0eac1187d9652f238) -->
```xml-slice
<Content><P>(1) Spätaussiedler ist in der Regel ein deutscher Volkszugehöriger, der die Republiken der ehemaligen Sowjetunion nach dem 31. Dezember 1992 im Wege des Aufnahmeverfahrens verlassen und innerhalb von sechs Monaten im Geltungsbereich des Gesetzes seinen ständigen Aufenthalt genommen hat, wenn er zuvor <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">seit dem 8. Mai 1945 oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">nach seiner Vertreibung oder der Vertreibung eines Elternteils seit dem 31. März 1952 oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">seit seiner Geburt, wenn er vor dem 1. Januar 1993 geboren ist und von einer Person abstammt, die die Stichtagsvoraussetzung des 8. Mai 1945 nach Nummer 1 oder des 31. März 1952 nach Nummer 2 erfüllt, es sei denn, dass Eltern oder Voreltern ihren Wohnsitz erst nach dem 31. März 1952 in die Aussiedlungsgebiete verlegt haben,</LA></DD></DL>seinen Wohnsitz in den Aussiedlungsgebieten hatte.</P><P>(2) Spätaussiedler ist auch ein deutscher Volkszugehöriger aus den Aussiedlungsgebieten des § 1 Abs. 2 Nr. 3 außer den in Absatz 1 genannten Staaten, der die übrigen Voraussetzungen des Absatzes 1 erfüllt und glaubhaft macht, dass er am 31. Dezember 1992 oder danach Benachteiligungen oder Nachwirkungen früherer Benachteiligungen auf Grund deutscher Volkszugehörigkeit unterlag.</P><P>(3) Der Spätaussiedler ist Deutscher im Sinne des Artikels 116 Abs. 1 des Grundgesetzes. Ehegatten oder Abkömmlinge von Spätaussiedlern, die nach § 27 Abs. 1 Satz 2 in den Aufnahmebescheid einbezogen worden sind, erwerben, sofern die Einbeziehung nicht unwirksam geworden ist, diese Rechtsstellung mit ihrer Aufnahme im Geltungsbereich des Gesetzes.</P><P>(4) Das Bundesministerium des Innern und für Heimat wird ermächtigt, durch Rechtsverordnung ohne Zustimmung des Bundesrates festzulegen, unter welchen Voraussetzungen der Wohnsitz im Sinne von Absatz 1 bei länger als sechs Monate dauerndem kriegsbedingten Aufenthalt außerhalb der Aussiedlungsgebiete als fortbestehend gilt. Mögliche Kriterien sind etwa das Aussiedlungsgebiet oder die Aufenthaltsdauer.</P></Content>
```

## Modelled subsection

Modelled: **§ 4 Abs. 1** (Spätaussiedler, Regelfall). Abs. 2 (Aussiedlungsgebiete außerhalb der Staaten des Abs. 1), Abs. 3 (Erwerb der Deutscheneigenschaft für Ehegatten und Abkömmlinge) und Abs. 4 (Verordnungsermächtigung) sind out of scope and are not modelled.

## Tatbestand → elements

| Element id | Statutory words in the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `ussr_exit_aufnahme` (E1) | „die Republiken der ehemaligen Sowjetunion nach dem 31. Dezember 1992 im Wege des Aufnahmeverfahrens verlassen" | BOOL | trigger |
| `settled_within_six_months` (E2) | „innerhalb von sechs Monaten im Geltungsbereich des Gesetzes seinen ständigen Aufenthalt genommen hat" | BOOL | holds |
| `stichtag_criterion` (E3) | „wenn er zuvor" Nr. 1 „seit dem 8. Mai 1945 oder", Nr. 2 „nach seiner Vertreibung oder der Vertreibung eines Elternteils seit dem 31. März 1952 oder", Nr. 3 „seit seiner Geburt, wenn er vor dem 1. Januar 1993 geboren ist und von einer Person abstammt, die die Stichtagsvoraussetzung … nach Nummer 1 oder … nach Nummer 2 erfüllt" | BOOL | holds |
| `wohnsitz_aussiedlungsgebiete` (E4) | „seinen Wohnsitz in den Aussiedlungsgebieten hatte" | BOOL | holds |

Element E3 is one BOOL that is true when any of the three alternatives Nr. 1, Nr. 2 or Nr. 3 is met. The alternatives are not split into separate elements, so the seat questions cover each of them.

No integer element is used. The slice states dates and one period ("innerhalb von sechs Monaten"). The period in months is modelled as the BOOL E2, following the protocol rule for months and years. The dates serve as statutory anchors inside the BOOL definitions and are not counted.

## Three-valued verdict

- **`Holds`:** E1 to E4 all hold. The Abs. 1 conditions are met.
- **`Negated`:** E1 holds but at least one of E2 to E4 fails.
- **`Silent`:** E1 fails. The person did not leave via the admission procedure after 31 December 1992, so Abs. 1 is not engaged (trigger).

`holds = all(E1, E2, E3, E4)`; `trigger = E1`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: two inputs that differ only in E4 (`wohnsitz_aussiedlungsgebiete`). With E4 false the verdict is `Negated`; with E4 true it is `Holds`.
- `holds_requires_all_elements` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six fixtures: the Holds vector, one isolated flip per element (three Negated, one Silent for the trigger E1), and one Negated vector with only E1 set.

## Opposing seats

Two seats map the same four core fields under distinct terminology: `seats/antragsteller.json` (applicant) and `seats/behoerde.json` (reviewing authority). Each seat covers all three Stichtag alternatives in its E3 question.

## Scope and open points

- Only § 4 Abs. 1 is modelled. The presumption wording „in der Regel" at the start of Abs. 1 is not modelled as a separate element.
- The exception in Nr. 3 („es sei denn, dass Eltern oder Voreltern ihren Wohnsitz erst nach dem 31. März 1952 in die Aussiedlungsgebiete verlegt haben") is not modelled as an element. E3 is taken as met when the Nr. 3 condition is met as a whole, so the exception is outside this formalization.
- The dates are not modelled as Lean dates. They appear as statutory anchors inside the BOOL definitions.
- Abs. 2 (Glaubhaftmachung von Benachteiligungen) is not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
