# SGG § 54 — Klage gegen Verwaltungsakt (Abs. 1)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 54, 64460, 65955, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Durch Klage kann die Aufhebung eines Verwaltungsakts oder seine Abänderung sowie die Verurteilung zum Erlaß eines abgelehnten oder unterlassenen Verwaltungsakts begehrt werden. Soweit gesetzlich nichts anderes bestimmt ist, ist die Klage zulässig, wenn der Kläger behauptet, durch den Verwaltungsakt oder durch die Ablehnung oder Unterlassung eines Verwaltungsakts beschwert zu sein.</P><P>(2) Der Kläger ist beschwert, wenn der Verwaltungsakt oder die Ablehnung oder Unterlassung eines Verwaltungsakts rechtswidrig ist. Soweit die Behörde, Körperschaft oder Anstalt des öffentlichen Rechts ermächtigt ist, nach ihrem Ermessen zu handeln, ist Rechtswidrigkeit auch gegeben, wenn die gesetzlichen Grenzen dieses Ermessens überschritten sind oder von dem Ermessen in einer dem Zweck der Ermächtigung nicht entsprechenden Weise Gebrauch gemacht ist.</P><P>(3) Eine Körperschaft oder eine Anstalt des öffentlichen Rechts kann mit der Klage die Aufhebung einer Anordnung der Aufsichtsbehörde begehren, wenn sie behauptet, daß die Anordnung das Aufsichtsrecht überschreite.</P><P>(4) Betrifft der angefochtene Verwaltungsakt eine Leistung, auf die ein Rechtsanspruch besteht, so kann mit der Klage neben der Aufhebung des Verwaltungsakts gleichzeitig die Leistung verlangt werden.</P><P>(5) Mit der Klage kann die Verurteilung zu einer Leistung, auf die ein Rechtsanspruch besteht, auch dann begehrt werden, wenn ein Verwaltungsakt nicht zu ergehen hatte.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 54 Abs. 1 Satz 1 und Satz 2** (Klage auf Aufhebung, Abänderung oder Verurteilung zum Erlass; Zulässigkeit bei behaupteter Beschwer). Out of scope: Abs. 2 (Rechtswidrigkeit und Ermessen), Abs. 3 (Körperschaft oder Anstalt, Aufsichtsanordnung), Abs. 4 (Leistung neben der Aufhebung) and Abs. 5 (Leistungsklage ohne Verwaltungsakt).

| Element | Kind | Statutory words (verbatim slice) | Role |
|---|---|---|---|
| `klagebegehren` | BOOL | "Durch Klage kann die Aufhebung eines Verwaltungsakts oder seine Abänderung sowie die Verurteilung zum Erlaß eines abgelehnten oder unterlassenen Verwaltungsakts begehrt werden." (Satz 1) | trigger |
| `keine_anderslautende_gesetzliche_bestimmung` | BOOL | "Soweit gesetzlich nichts anderes bestimmt ist" (Satz 2) | condition |
| `behauptet_beschwert` | BOOL | "ist die Klage zulässig, wenn der Kläger behauptet, durch den Verwaltungsakt oder durch die Ablehnung oder Unterlassung eines Verwaltungsakts beschwert zu sein." (Satz 2) | condition |

The consequence "ist die Klage zulässig" is not an input element. `Holds` means that the consequence applies.

The model has no integer element. The modelled subsection states no number, so no threshold is used.

## Verdict rule

- trigger `klagebegehren` false: `Silent`. § 54 Abs. 1 is not engaged.
- trigger true and both conditions true: `Holds`.
- trigger true and at least one condition false: `Negated`.

`holds` is `all` of the three elements. `Negated` means the Satz 2 consequence is not established by these inputs. It does not decide that the Klage is unzulässig under any other provision.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the single element `behauptet_beschwert` flips the verdict from `Negated` (false) to `Holds` (true), with the trigger and the other condition unchanged.
- `holds_requires_all_elements` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six fixtures covering Holds, Negated (two causes), Silent (two cases), and the boundary pair C1 versus C2.

## Opposing seats

`seats/klaeger.json` (plaintiff) and `seats/beklagter.json` (defendant authority) project onto the same three core fields `klagebegehren`, `keine_anderslautende_gesetzliche_bestimmung` and `behauptet_beschwert`.

## Scope limits

- Only the three conditions of Abs. 1 are modelled. Whether a plaintiff is in fact aggrieved (Abs. 2) is not decided here; `behauptet_beschwert` records only the claim.
- The cluster does not decide the merits, the time limits, the Vorverfahren or any other admissibility requirement.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
