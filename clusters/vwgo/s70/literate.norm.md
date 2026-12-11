# VwGO § 70 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 70, 103684, 104295, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Der Widerspruch ist innerhalb eines Monats, nachdem der Verwaltungsakt dem Beschwerten bekanntgegeben worden ist, schriftlich, in elektronischer Form nach § 3a Absatz 2 des Verwaltungsverfahrensgesetzes, schriftformersetzend nach § 3a Absatz 3 des Verwaltungsverfahrensgesetzes und § 9a Absatz 5 des Onlinezugangsgesetzes oder zur Niederschrift bei der Behörde zu erheben, die den Verwaltungsakt erlassen hat. Die Frist wird auch durch Einlegung bei der Behörde, die den Widerspruchsbescheid zu erlassen hat, gewahrt.</P><P>(2) §§ 58 und 60 Abs. 1 bis 4 gelten entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 70 Abs. 1** (Form und Frist des Widerspruchs). Sentence 1 carries the conditions of the rule (`Der Widerspruch ist innerhalb eines Monats, nachdem der Verwaltungsakt dem Beschwerten bekanntgegeben worden ist, schriftlich, in elektronischer Form … oder zur Niederschrift bei der Behörde zu erheben, die den Verwaltungsakt erlassen hat.`). Sentence 2 (`Die Frist wird auch durch Einlegung bei der Behörde, die den Widerspruchsbescheid zu erlassen hat, gewahrt.`) is modelled only as a second permitted place of filing inside the element `bei_zustaendiger_behoerde`.

Out of scope: **§ 70 Abs. 2** (`§§ 58 und 60 Abs. 1 bis 4 gelten entsprechend.`), which is a cross-reference only and is not modelled. The content of §§ 58 and 60 is not part of this cluster.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `widerspruch_erhoben` (trigger) | BOOL | `Der Widerspruch ist … zu erheben` | `widerspruchErhoben` |
| `innerhalb_eines_monats` | BOOL | `innerhalb eines Monats, nachdem der Verwaltungsakt dem Beschwerten bekanntgegeben worden ist` | `innerhalbEinesMonats` |
| `zulaessige_form` | BOOL | `schriftlich, in elektronischer Form nach § 3a Absatz 2 …, schriftformersetzend nach § 3a Absatz 3 … und § 9a Absatz 5 des Onlinezugangsgesetzes oder zur Niederschrift` (alternatives within one element) | `zulaessigeForm` |
| `bei_zustaendiger_behoerde` | BOOL | `bei der Behörde zu erheben, die den Verwaltungsakt erlassen hat` and, alternatively, `Einlegung bei der Behörde, die den Widerspruchsbescheid zu erlassen hat` (Satz 2) | `beiZustaendigerBehoerde` |

The period is stated in months, so it is a BOOL element (`innerhalb_eines_monats`) and not an integer. No element is an integer: the slice states no amount, day count or rate. The consequence of a filing (`gewahrt`) is not an input element. `Holds` means that the conditions of § 70 Abs. 1 are met for an objection that is raised.

## Verdict rule

- **`Holds`:** the trigger holds and `innerhalb_eines_monats`, `zulaessige_form` and `bei_zustaendiger_behoerde` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three conditions fails.
- **`Silent`:** the trigger fails. No objection is raised against an administrative act, so § 70 Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS70`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same objection filed within one month in a permitted form, `Holds`, versus the same objection filed after the month has ended, `Negated`. Only `innerhalb_eines_monats` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and all three conditions.
- `silent_requires_no_objection`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/widerspruchsfuehrer.json` (Widerspruchsführer, der Beschwerte) and `seats/behoerde.json` (Behörde). Each alternative of `zulaessige_form` and of `bei_zustaendiger_behoerde` is named in the seat question. `tests/mirror_cases.json` holds seven cases: `Holds`, `Silent` (trigger absent), `Negated` (period, form and authority each failing in turn), `Silent` (all false) and `Negated` (two failures). The isolated flip of each element from the `Holds` vector is covered by C2 (trigger, `Silent`), C3 (period), C4 (form) and C5 (authority), each `Negated`.

## Scope and limits

The verdict only states whether the conditions of § 70 Abs. 1 are met in the input facts. It does not model how the facts are established, whether the administrative act was validly notified, the applicable exceptions in §§ 58 and 60 VwGO, or any procedural consequence of a filing.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
