# SGG § 158 — Verwerfung der unzulässigen Berufung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 158, 194204, 194713, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>Ist die Berufung nicht statthaft oder nicht in der gesetzlichen Frist oder nicht schriftlich oder nicht in elektronischer Form oder nicht zu Protokoll des Urkundsbeamten der Geschäftsstelle eingelegt, so ist sie als unzulässig zu verwerfen. Die Entscheidung kann durch Beschluß ergehen. Gegen den Beschluß steht den Beteiligten das Rechtsmittel zu, das zulässig wäre, wenn das Gericht durch Urteil entschieden hätte. Die Beteiligten sind über dieses Rechtsmittel zu belehren.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 158 Satz 1** (the sentence „Ist die Berufung nicht statthaft oder nicht in der gesetzlichen Frist oder nicht schriftlich oder nicht in elektronischer Form oder nicht zu Protokoll des Urkundsbeamten der Geschäftsstelle eingelegt, so ist sie als unzulässig zu verwerfen.“). The following sentences (Beschluss als Entscheidungsform, Rechtsmittel gegen den Beschluss, Pflicht zur Belehrung) are out of scope and are not modelled.

The legal consequence of Satz 1 („so ist sie als unzulässig zu verwerfen“) is not an element. `Holds` means that the consequence applies.

| Element id | Words of the slice (Satz 1) | Kind | Role |
|---|---|---|---|
| `berufung_eingelegt` | „Ist die Berufung … eingelegt“ | BOOL | `trigger` |
| `berufung_statthaft` | „nicht statthaft“ | BOOL | condition in `holds` (negated defect) |
| `in_gesetzlicher_frist` | „nicht in der gesetzlichen Frist“ | BOOL | condition in `holds` (negated defect) |
| `form_zulaessig` | „nicht schriftlich oder nicht in elektronischer Form oder nicht zu Protokoll des Urkundsbeamten der Geschäftsstelle“ | BOOL | condition in `holds` (negated defect) |

Reading of the form element: the slice lists three permitted forms (schriftlich, elektronische Form, zu Protokoll des Urkundsbeamten der Geschäftsstelle). The element is true when the appeal is lodged in at least one of them. The form defect therefore applies only when none of the three is met. Reading the three „nicht … oder“ clauses as separate defects would make a written appeal inadmissible merely because it was not electronic, and this model does not adopt that reading. The slice states no number, so no integer element is used. The period („gesetzliche Frist“) is a Boolean element, because the slice itself gives no day count.

## Verdict rule

- **`Silent`:** `berufung_eingelegt` is false. The rule is not engaged.
- **`Holds`:** the appeal is lodged, and at least one of `berufung_statthaft`, `in_gesetzlicher_frist` or `form_zulaessig` is false. The `holds` expression is `not(all[statthaft, Frist, Form])`.
- **`Negated`:** the appeal is lodged, and all three conditions are true.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six distinct vectors: Holds (three cases, one per defect), Negated (the boundary flip of the statthaft defect), and Silent (two cases). The isolated flips of the frist and form defects would both land on the same all-conditions-met vector, so they are not listed as separate cases.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case with only `berufung_statthaft` set to true, which gives Negated.
- `holds_requires_defect`: Holds implies that the appeal is lodged and at least one condition is false.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/berufungsfuehrer.json` (die Partei, die Berufung einlegt) and `seats/berufungsgegner.json` (die Gegenseite) map the same four core fields. The form question on each seat names all three permitted forms: schriftlich, in elektronischer Form, and zu Protokoll des Urkundsbeamten der Geschäftsstelle.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
