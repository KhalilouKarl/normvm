# SGG § 78 — Vorverfahren

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 78, 116999, 117915, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Vor Erhebung der Anfechtungsklage sind Rechtmäßigkeit und Zweckmäßigkeit des Verwaltungsakts in einem Vorverfahren nachzuprüfen. Eines Vorverfahrens bedarf es nicht, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">ein Gesetz dies für besondere Fälle bestimmt oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Verwaltungsakt von einer obersten Bundesbehörde, einer obersten Landesbehörde oder von dem Vorstand der Bundesagentur für Arbeit erlassen worden ist, außer wenn ein Gesetz die Nachprüfung vorschreibt, oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">ein Land, ein Versicherungsträger oder einer seiner Verbände klagen will.</LA></DD></DL></P><P>(2) (weggefallen)</P><P>(3) Für die Verpflichtungsklage gilt Absatz 1 entsprechend, wenn der Antrag auf Vornahme des Verwaltungsakts abgelehnt worden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 78 Abs. 1** (Vorverfahren vor der Anfechtungsklage). Abs. 1 Satz 1 names the pre-litigation review as the step before an Anfechtungsklage; Abs. 1 Satz 2 lists the three cases in which „eines Vorverfahrens bedarf es nicht“. The other parts are out of scope: Abs. 2 (weggefallen) and Abs. 3 (Verweis auf Abs. 1 für die Verpflichtungsklage).

The legal consequence of Satz 1 (das Vorverfahren ist durchzuführen) is not an element. `Holds` means that the consequence applies, i.e. the Vorverfahren is required. The three exemption cases of Satz 2 are modelled as conditions whose presence negates the consequence.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `anfechtungsklage` | „Vor Erhebung der Anfechtungsklage“ | BOOL | `trigger` |
| `gesetz_besondere_faelle` | „ein Gesetz dies für besondere Fälle bestimmt“ (Nr. 1) | BOOL | exemption, negated in `holds` |
| `oberste_behoerde_ohne_nachpruefung` | „der Verwaltungsakt von einer obersten Bundesbehörde, einer obersten Landesbehörde oder von dem Vorstand der Bundesagentur für Arbeit erlassen worden ist, außer wenn ein Gesetz die Nachprüfung vorschreibt“ (Nr. 2) | BOOL | exemption, negated in `holds` |
| `land_versicherungstraeger_klagt` | „ein Land, ein Versicherungsträger oder einer seiner Verbände klagen will“ (Nr. 3) | BOOL | exemption, negated in `holds` |

Nr. 2 is modelled as one element. Its exception („außer wenn ein Gesetz die Nachprüfung vorschreibt“) is part of the same alternative, so the element is true only when the authority condition holds and no law prescribes a review.

The integer kinds are not used: the slice states no number, duration or amount in Abs. 1.

## Verdict rule

- **`Silent`:** `anfechtungsklage` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and none of the three exemption elements is true. The Vorverfahren is required.
- **`Negated`:** the trigger is true, and at least one exemption element is true. The Vorverfahren is not required.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: one Holds, two Silent, three isolated flips from the Holds vector (C4 to C6, one per exemption element; the trigger flip is C3), and one case with all exemptions true (Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `land_versicherungstraeger_klagt` set to true, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (Klägerseite) and `seats/behoerde.json` (beklagte Behörde) map the same four core fields. The exemption questions name every alternative of Abs. 1 Satz 2: the law for special cases (Nr. 1), the three supreme authorities and the Vorstand der Bundesagentur für Arbeit together with the Gesetzesvorbehalt (Nr. 2), and the Land, the insurance carrier and their associations (Nr. 3).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
