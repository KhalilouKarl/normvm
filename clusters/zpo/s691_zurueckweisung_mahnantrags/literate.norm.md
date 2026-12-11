# ZPO § 691 — Zurückweisung des Mahnantrags

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 691, 731248, 732457, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Der Antrag wird zurückgewiesen: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn er den Vorschriften der §§ 688, 689, 690, 702 Absatz 2, § 703c Abs. 2 nicht entspricht;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wenn der Mahnbescheid nur wegen eines Teiles des Anspruchs nicht erlassen werden kann.</LA></DD></DL>Vor der Zurückweisung ist der Antragsteller zu hören.</P><P>(2) Sollte durch die Zustellung des Mahnbescheids eine Frist gewahrt werden oder die Verjährung neu beginnen oder nach § 204 des Bürgerlichen Gesetzbuchs gehemmt werden, so tritt die Wirkung mit der Einreichung oder Anbringung des Antrags auf Erlass des Mahnbescheids ein, wenn innerhalb eines Monats seit der Zustellung der Zurückweisung des Antrags Klage eingereicht und diese demnächst zugestellt wird.</P><P>(3) Gegen die Zurückweisung findet die sofortige Beschwerde statt, wenn der Antrag in einer nur maschinell lesbaren Form übermittelt und mit der Begründung zurückgewiesen worden ist, dass diese Form dem Gericht für seine maschinelle Bearbeitung nicht geeignet erscheine. Im Übrigen sind Entscheidungen nach Absatz 1 unanfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 691 Abs. 2**. Its condition clause is `Sollte durch die Zustellung des Mahnbescheids eine Frist gewahrt werden oder die Verjährung neu beginnen oder nach § 204 des Bürgerlichen Gesetzbuchs gehemmt werden`, and its further conditions are `wenn innerhalb eines Monats seit der Zustellung der Zurückweisung des Antrags Klage eingereicht und diese demnächst zugestellt wird`. The consequence (`so tritt die Wirkung mit der Einreichung oder Anbringung des Antrags auf Erlass des Mahnbescheids ein`) is not an input.

Out of scope: Abs. 1 (rejection grounds under Nr. 1 and Nr. 2 and the duty to hear the applicant; the rejection is presupposed here), Abs. 3 (sofortige Beschwerde against a rejection). Abs. 2 is presupposed to run after a `Zurückweisung des Antrags`; that rejection is not modelled as an element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `service_has_effect` (trigger) | BOOL | `Sollte durch die Zustellung des Mahnbescheids eine Frist gewahrt werden oder die Verjährung neu beginnen oder nach § 204 des Bürgerlichen Gesetzbuchs gehemmt werden` | `serviceHasEffect` |
| `suit_filed_within_month` | BOOL | `innerhalb eines Monats seit der Zustellung der Zurückweisung des Antrags Klage eingereicht` | `suitFiledWithinMonth` |
| `suit_served_demnaechst` | BOOL | `diese demnächst zugestellt wird` | `suitServedDemnaechst` |

No element is an integer: the one-month period is a BOOL (`innerhalb eines Monats`), and no amount or count is stated in the slice.

## Verdict rule

- **`Holds`:** `service_has_effect` holds, `suit_filed_within_month` holds and `suit_served_demnaechst` holds (`holds` = `all` of the three elements).
- **`Negated`:** `service_has_effect` holds but the suit was not filed within one month, or was not served demnächst (or both).
- **`Silent`:** `service_has_effect` does not hold. Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS691`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with the suit filed within one month (`Holds`) versus filed too late (`Negated`). Only `suit_filed_within_month` differs.
- `holds_requires_all_elements`: `Holds` forces all three elements.
- `silent_requires_no_effect`: `Silent` is reached only when `service_has_effect` fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). The seat question for `service_has_effect` names all three alternatives of the slice (Frist gewahrt, Verjährung neu beginnt, § 204 BGB gehemmt). `tests/mirror_cases.json` holds six cases: `Holds`, two `Negated` cases (one per suit element failing), two `Silent` cases (trigger absent, with and without the suit elements true), and a `Negated` case where both suit elements fail. Each of the three elements has an isolated flip from the `Holds` vector: the trigger flip gives `Silent`, the other two give `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model whether a Zurückweisung was issued, whether the Mahnbescheid was in fact served, how the one-month period is computed, or what `demnächst` means in a given case.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
