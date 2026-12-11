# BauNVO § 23 — Überbaubare Grundstücksfläche

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 23, 64799, 66024, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Die überbaubaren Grundstücksflächen können durch die Festsetzung von Baulinien, Baugrenzen oder Bebauungstiefen bestimmt werden. § 16 Absatz 5 ist entsprechend anzuwenden.</P><P>(2) Ist eine Baulinie festgesetzt, so muss auf dieser Linie gebaut werden. Ein Vor- oder Zurücktreten von Gebäudeteilen in geringfügigem Ausmaß kann zugelassen werden. Im Bebauungsplan können weitere nach Art und Umfang bestimmte Ausnahmen vorgesehen werden.</P><P>(3) Ist eine Baugrenze festgesetzt, so dürfen Gebäude und Gebäudeteile diese nicht überschreiten. Ein Vortreten von Gebäudeteilen in geringfügigem Ausmaß kann zugelassen werden. Absatz 2 Satz 3 gilt entsprechend.</P><P>(4) Ist eine Bebauungstiefe festgesetzt, so gilt Absatz 3 entsprechend. Die Bebauungstiefe ist von der tatsächlichen Straßengrenze ab zu ermitteln, sofern im Bebauungsplan nichts anderes festgesetzt ist.</P><P>(5) Wenn im Bebauungsplan nichts anderes festgesetzt ist, können auf den nicht überbaubaren Grundstücksflächen Nebenanlagen im Sinne des § 14 zugelassen werden. Das Gleiche gilt für bauliche Anlagen, soweit sie nach Landesrecht in den Abstandsflächen zulässig sind oder zugelassen werden können.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 23 Abs. 5 Satz 1** (Nebenanlagen im Sinne des § 14 auf den nicht überbaubaren Grundstücksflächen, sofern im Bebauungsplan nichts anderes festgesetzt ist). Out of scope: § 23 Abs. 1 (Bestimmung durch Baulinien, Baugrenzen oder Bebauungstiefen), Abs. 2 (Baulinie), Abs. 3 (Baugrenze), Abs. 4 (Bebauungstiefe), and the second sentence of Abs. 5 (bauliche Anlagen in den Abstandsflächen nach Landesrecht). The legal consequence of Satz 1 („können ... zugelassen werden“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 5 Satz 1) | Kind | Role |
|---|---|---|---|
| `bebauungsplan_ohne_abweichung` | „Wenn im Bebauungsplan nichts anderes festgesetzt ist“ | BOOL | `trigger` |
| `nebenanlage_im_sinne_des_s14` | „können auf den nicht überbaubaren Grundstücksflächen Nebenanlagen im Sinne des § 14 zugelassen werden“ (kind of structure) | BOOL | condition in `holds` |
| `nicht_ueberbaubare_grundstuecksflaeche` | „auf den nicht überbaubaren Grundstücksflächen“ (location) | BOOL | condition in `holds` |

The slice states no number in Abs. 5 Satz 1, so no integer element is used.

## Verdict rule

- **`Silent`:** `bebauungsplan_ohne_abweichung` is false. The development plan stipulates something else, so Satz 1 is not engaged.
- **`Holds`:** the trigger is true, and both `nebenanlage_im_sinne_des_s14` and `nicht_ueberbaubare_grundstuecksflaeche` are true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Silent (one fully unengaged, one trigger flip from the Holds vector), and three Negated (two isolated flips of the Holds vector and one base case).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `nebenanlage_im_sinne_des_s14` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/baubehoerde.json` (Baubehörde, Vollzug des Bebauungsplans) and `seats/bauherr.json` (Bauherr) map the same three core fields. The trigger question on each seat names the statutory condition „nichts anderes festgesetzt“. The ancillary-structure question names „Nebenanlagen im Sinne des § 14“ and the location question names „nicht überbaubare Grundstücksflächen“. The statute gives one alternative for each element, so no further alternatives are listed.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
