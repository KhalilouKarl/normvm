# VwGO § 68 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 68, 102419, 103209, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Vor Erhebung der Anfechtungsklage sind Rechtmäßigkeit und Zweckmäßigkeit des Verwaltungsakts in einem Vorverfahren nachzuprüfen. Einer solchen Nachprüfung bedarf es nicht, wenn ein Gesetz dies bestimmt oder wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Verwaltungsakt von einer obersten Bundesbehörde oder von einer obersten Landesbehörde erlassen worden ist, außer wenn ein Gesetz die Nachprüfung vorschreibt, oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Abhilfebescheid oder der Widerspruchsbescheid erstmalig eine Beschwer enthält.</LA></DD></DL></P><P>(2) Für die Verpflichtungsklage gilt Absatz 1 entsprechend, wenn der Antrag auf Vornahme des Verwaltungsakts abgelehnt worden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 68 Abs. 1 Satz 1** (Vorverfahren vor der Anfechtungsklage). The rule is the sentence `Vor Erhebung der Anfechtungsklage sind Rechtmäßigkeit und Zweckmäßigkeit des Verwaltungsakts in einem Vorverfahren nachzuprüfen.` together with the two exemptions that follow it (`Einer solchen Nachprüfung bedarf es nicht, wenn ein Gesetz dies bestimmt oder wenn` Nr. 1 and Nr. 2).

Out of scope: Abs. 2 (`Für die Verpflichtungsklage gilt Absatz 1 entsprechend`), which applies this rule to the Verpflichtungsklage and is not modelled as a separate case. Also out of scope: the content of the procedure in the Vorverfahren, the time limits, and the authority that decides the objection.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `anfechtungsklage_erhoben` (trigger) | BOOL | `Vor Erhebung der Anfechtungsklage` | `anfechtungsklageErhoben` |
| `gesetz_bestimmt_entfall` | BOOL | `Einer solchen Nachprüfung bedarf es nicht, wenn ein Gesetz dies bestimmt` | `gesetzBestimmtEntfall` |
| `oberste_behoerde_ohne_gesetzliche_nachpruefung` | BOOL | `der Verwaltungsakt von einer obersten Bundesbehörde oder von einer obersten Landesbehörde erlassen worden ist, außer wenn ein Gesetz die Nachprüfung vorschreibt` (Nr. 1) | `oberstBehoerdeOhneNachpruefung` |
| `erstmalige_beschwer` | BOOL | `der Abhilfebescheid oder der Widerspruchsbescheid erstmalig eine Beschwer enthält` (Nr. 2) | `erstmaligeBeschwer` |

No element is an integer: the slice states no amount, period or count. The element `oberste_behoerde_ohne_gesetzliche_nachpruefung` folds the Nr. 1 exception into one condition (issued by a supreme authority, and no law prescribes the review), so that the exemption is a single Boolean. The consequence (`nachzuprüfen`, that a Vorverfahren must take place) is not an input element. `Holds` means that the consequence applies, i.e. the Vorverfahren is required.

The seats cover both statutory alternatives of each element: Bundes- and Landesbehörde for Nr. 1, and Abhilfebescheid and Widerspruchsbescheid for Nr. 2.

## Verdict rule

- **`Holds`:** the trigger holds and none of the three exemptions holds (`holds` = `all` of the negations of `gesetz_bestimmt_entfall`, `oberste_behoerde_ohne_gesetzliche_nachpruefung` and `erstmalige_beschwer`).
- **`Negated`:** the trigger holds and at least one exemption holds, so the review in the Vorverfahren is not required.
- **`Silent`:** the trigger fails. No Anfechtungsklage is brought, so § 68 Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS68`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same action with no exemption, `Holds`, versus the same action with Nr. 2 present, `Negated`. Only `erstmalige_beschwer` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and the absence of every exemption.
- `silent_requires_no_action`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds seven cases: `Holds`, `Silent` (no action, with and without all exemptions), `Negated` (one isolated exemption per element, and all exemptions together). The trigger flip from the `Holds` vector gives `Silent`; each exemption flip gives `Negated`.

## Scope and limits

The verdict only states whether the conditions of § 68 Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, whether an exemption was correctly applied by an authority, or the procedural consequences of a missing Vorverfahren.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
