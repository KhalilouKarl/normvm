# SGG § 151 — Berufungsfrist und Form der Berufung (Abs. 1)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 151, 186899, 187613, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Die Berufung ist bei dem Landessozialgericht innerhalb eines Monats nach Zustellung des Urteils schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle einzulegen.</P><P>(2) Die Berufungsfrist ist auch gewahrt, wenn die Berufung innerhalb der Frist bei dem Sozialgericht schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle eingelegt wird. In diesem Fall legt das Sozialgericht die Berufungsschrift oder das Protokoll mit seinen Akten unverzüglich dem Landessozialgericht vor.</P><P>(3) Die Berufungsschrift soll das angefochtene Urteil bezeichnen, einen bestimmten Antrag enthalten und die zur Begründung dienenden Tatsachen und Beweismittel angeben.</P></Content>
```

## Tatbestand → elements

This cluster models **Abs. 1 only**, the first sentence of the slice. Abs. 2 (Fristwahrung bei Einreichung beim Sozialgericht und Vorlage) and Abs. 3 (Inhalt der Berufungsschrift) are out of scope.

### Element mapping (Abs. 1)

| Element id | Slice words (Abs. 1) | Kind | Role |
|---|---|---|---|
| `berufung_eingelegt` | „Die Berufung ist … einzulegen" | BOOL | trigger (E1) |
| `bei_landessozialgericht` | „bei dem Landessozialgericht" | BOOL | condition (E2) |
| `innerhalb_eines_monats` | „innerhalb eines Monats nach Zustellung des Urteils" | BOOL | condition (E3) |
| `schriftlich_oder_protokoll` | „schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle" | BOOL | condition (E4) |

- The one-month period is a period in months, so it is a BOOL element and not an integer (no month count is modelled).
- `schriftlich_oder_protokoll` covers both statutory alternatives (written form and record form) in one BOOL.
- The service date and the period computation are not modelled. `innerhalb_eines_monats` is taken as an input fact.

### Verdict rule

- **`Silent`:** `berufung_eingelegt` is false. § 151 Abs. 1 is not engaged.
- **`Holds`:** `berufung_eingelegt`, `bei_landessozialgericht`, `innerhalb_eines_monats` and `schriftlich_oder_protokoll` all hold.
- **`Negated`:** the trigger holds but at least one of E2 to E4 fails.

### Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness` (appeal outside the one-month period), `holds_witness`, each decided by kernel evaluation.
- `boundary_witness`: two facts that differ only in `innerhalb_eines_monats` (false → Negated, true → Holds).
- `holds_requires_all_elements` and `silent_requires_no_appeal` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds seven cases: one Holds, four Negated (each condition flipped in isolation, plus one trigger-only vector) and two Silent (trigger flipped in isolation, and all-false).

### Opposing seats

`seats/klaeger.json` (Kläger, Berufungsführer) and `seats/beklagter.json` (Beklagter, Berufungsgegner) both map the same four core fields. Each seat question covers both alternatives of E4.

### Scope limits

- Abs. 2 (Fristwahrung durch Einreichung beim Sozialgericht) and Abs. 3 (Inhalt der Berufungsschrift) are not modelled.
- Zustellung, Fristberechnung and the Berufungsfähigkeit of the judgment are taken as input facts, not derived.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
