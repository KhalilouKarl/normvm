# ZPO § 511 — Statthaftigkeit der Berufung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 511, 617320, 618474, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Die Berufung findet gegen die im ersten Rechtszug erlassenen Endurteile der Amts- und Landgerichte statt.</P><P>(2) Die Berufung ist nur zulässig, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Wert des Beschwerdegegenstandes 1 000 Euro übersteigt oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">das Gericht des ersten Rechtszuges die Berufung im Urteil zugelassen hat.</LA></DD></DL></P><P>(3) Der Berufungskläger hat den Wert nach Absatz 2 Nr. 1 glaubhaft zu machen; zur Versicherung an Eides statt darf er nicht zugelassen werden.</P><P>(4) Das Gericht des ersten Rechtszuges lässt die Berufung zu, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Rechtssache grundsätzliche Bedeutung hat oder die Fortbildung des Rechts oder die Sicherung einer einheitlichen Rechtsprechung eine Entscheidung des Berufungsgerichts erfordert und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Partei durch das Urteil mit nicht mehr als 1 000 Euro beschwert ist.</LA></DD></DL>Das Berufungsgericht ist an die Zulassung gebunden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 511 Abs. 2** (Zulässigkeit der Berufung). The sentence `Die Berufung ist nur zulässig, wenn` and its two numbered alternatives carry the conditions. Abs. 1 (scope of appeal), Abs. 3 (burden to show the value), and Abs. 4 (admission by the first-instance court) are out of scope and are not modelled.

The trigger `appeal_against_first_instance_judgment` is the object restriction that Abs. 2 presupposes: the appeal is directed against an Endurteil of the first instance, as stated in Abs. 1 (`im ersten Rechtszug erlassenen Endurteile`). It is included only so that the norm is engaged for a first-instance final judgment; it is not a further condition of Abs. 2.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `appeal_against_first_instance_judgment` (trigger) | BOOL | `Die Berufung` against `Endurteile … im ersten Rechtszug` (Abs. 1) | `appealAgainstFirstInstanceJudgment` |
| `appeal_value_cents` | EUR_CENTS | `der Wert des Beschwerdegegenstandes 1 000 Euro übersteigt` (Nr. 1) | `appealValueCents` |
| `allowed_by_first_instance` | BOOL | `das Gericht des ersten Rechtszuges die Berufung im Urteil zugelassen hat` (Nr. 2) | `allowedByFirstInstance` |

The threshold `1 000 Euro` is stated in the slice and is modelled as the integer `100000` Cent, with the strict comparison `übersteigt` (`gt`). `appeal_value_cents` is an integer in cents, bounded to `0 … 100000000`.

The consequence (`ist nur zulässig`) is not an input element. `Holds` means that the admissibility conditions of Abs. 2 are met.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of Nr. 1 (`appeal_value_cents` > 100000) or Nr. 2 (`allowed_by_first_instance`) holds. The `holds` expression is `all` of the trigger and `any` of the two alternatives.
- **`Negated`:** the trigger holds, but neither Nr. 1 nor Nr. 2 holds. Example: a value of 100000 Cent (exactly 1 000 Euro) with no admission.
- **`Silent`:** the trigger fails. No appeal against a first-instance Endurteil exists, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS511`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same appeal with the value 100001 Cent gives `Holds`, and with the value 100000 Cent gives `Negated`. Only `appeal_value_cents` differs, and the strict comparison `übersteigt` is what separates the two.
- `holds_requires_trigger_and_condition`: `Holds` forces the trigger and the disjunction of Nr. 1 and Nr. 2.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/berufungsklaeger.json` (Berufungskläger) and `seats/berufungsbeklagter.json` (Berufungsbeklagter). Each seat asks about the trigger, the value (Nr. 1) and the admission (Nr. 2).

`tests/mirror_cases.json` holds seven cases: two `Holds` base vectors (by amount, by admission), `Negated` after flipping the admission, `Silent` with no first-instance judgment, `Negated` at the exact threshold, and `Silent` after flipping the trigger from each `Holds` base.

## Scope and limits

The verdict only states whether the admissibility conditions of Abs. 2 are met in the input facts. It does not model how the value is established (Abs. 3), the admission under Abs. 4, the time limits, or any other requirement for an appeal.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
