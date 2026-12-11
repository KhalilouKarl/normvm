# SGB 3 § 119 — Übergangsgeld

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgb_3, § 119, 340904, 342304, d2b9c815c462ea1ef24326b859d502a39e916b0f76fe6072a680720c68043a1a) -->
```xml-slice
<Content><P>Menschen mit Behinderungen haben Anspruch auf Übergangsgeld, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Voraussetzung der Vorbeschäftigungszeit für das Übergangsgeld erfüllt ist und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">sie an einer Maßnahme der Berufsausbildung, der Berufsvorbereitung einschließlich einer wegen der Behinderung erforderlichen Grundausbildung, der individuellen betrieblichen Qualifizierung im Rahmen der Unterstützten Beschäftigung nach § 55 des Neunten Buches, einer Maßnahme im Eingangsverfahren oder Berufsbildungsbereich einer Werkstatt für behinderte Menschen oder bei einem anderen Leistungsanbieter nach § 60 des Neunten Buches oder an einer Maßnahme der beruflichen Weiterbildung teilnehmen, für die die besonderen Leistungen erbracht werden.</LA></DD></DL>Im Übrigen gelten die Vorschriften des Kapitels 11 des Teils 1 des Neunten Buches, soweit in diesem Buch nichts Abweichendes bestimmt ist. Besteht bei Teilnahme an einer Maßnahme, für die die allgemeinen Leistungen erbracht werden, kein Anspruch auf Arbeitslosengeld bei beruflicher Weiterbildung, erhalten Menschen mit Behinderungen Übergangsgeld in Höhe des Arbeitslosengeldes, wenn sie bei Teilnahme an einer Maßnahme, für die die besonderen Leistungen erbracht werden, Übergangsgeld erhalten würden.</P></Content>
```

## Tatbestand → elements

Modelled sentence: **§ 119 Satz 2** (the second sentence of the paragraph, beginning „Besteht bei Teilnahme an einer Maßnahme, für die die allgemeinen Leistungen erbracht werden, kein Anspruch auf Arbeitslosengeld bei beruflicher Weiterbildung …“). Out of scope: the Anspruch rule of the first sentence (Abs. 1 Nr. 1 and 2: „Anspruch auf Übergangsgeld, wenn …“ with the Vorbeschäftigungszeit and the Maßnahmenkatalog) and the cross-reference „Im Übrigen gelten die Vorschriften des Kapitels 11 …“. The first sentence was not modelled because it has only two conditions, which cannot yield the required six distinct test vectors without inventing elements.

The legal consequence of Satz 2 („erhalten Menschen mit Behinderungen Übergangsgeld in Höhe des Arbeitslosengeldes“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Satz 2) | Kind | Role |
|---|---|---|---|
| `teilnahme_allgemeine_leistungen` | „Besteht bei Teilnahme an einer Maßnahme, für die die allgemeinen Leistungen erbracht werden“ | BOOL | `trigger` |
| `kein_anspruch_arbeitslosengeld_weiterbildung` | „kein Anspruch auf Arbeitslosengeld bei beruflicher Weiterbildung“ | BOOL | condition in `holds` |
| `uebergangsgeld_bei_besonderen_leistungen` | „wenn sie bei Teilnahme an einer Maßnahme, für die die besonderen Leistungen erbracht werden, Übergangsgeld erhalten würden“ | BOOL | condition in `holds` |

The slice states no number in Satz 2, so no integer element is used.

## Verdict rule

- **`Silent`:** `teilnahme_allgemeine_leistungen` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `kein_anspruch_arbeitslosengeld_weiterbildung` and `uebergangsgeld_bei_besonderen_leistungen` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six distinct input vectors: Holds, Negated (three cases), and Silent, including one isolated flip per element from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `kein_anspruch_arbeitslosengeld_weiterbildung` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/leistungstraeger.json` (Leistungsträger, the body deciding on the benefit) and `seats/betroffene_person.json` (betroffene Person) map the same three core fields.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
