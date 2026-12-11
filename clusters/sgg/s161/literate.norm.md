# SGG § 161 — Sprungrevision gegen Urteile der Sozialgerichte

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 161, 199599, 201050, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Gegen das Urteil eines Sozialgerichts steht den Beteiligten die Revision unter Übergehung der Berufungsinstanz zu, wenn der Gegner schriftlich zustimmt und wenn sie von dem Sozialgericht im Urteil oder auf Antrag durch Beschluß zugelassen wird. Der Antrag ist innerhalb eines Monats nach Zustellung des Urteils schriftlich zu stellen. Die Zustimmung des Gegners ist dem Antrag oder, wenn die Revision im Urteil zugelassen ist, der Revisionsschrift beizufügen.</P><P>(2) Die Revision ist nur zuzulassen, wenn die Voraussetzungen des § 160 Abs. 2 Nr. 1 oder 2 vorliegen. Das Bundessozialgericht ist an die Zulassung gebunden. Die Ablehnung der Zulassung ist unanfechtbar.</P><P>(3) Lehnt das Sozialgericht den Antrag auf Zulassung der Revision durch Beschluß ab, so beginnt mit der Zustellung dieser Entscheidung der Lauf der Berufungsfrist oder der Frist für die Beschwerde gegen die Nichtzulassung der Berufung von neuem, sofern der Antrag in der gesetzlichen Form und Frist gestellt und die Zustimmungserklärung des Gegners beigefügt war. Läßt das Sozialgericht die Revision durch Beschluß zu, so beginnt mit der Zustellung dieser Entscheidung der Lauf der Revisionsfrist.</P><P>(4) Die Revision kann nicht auf Mängel des Verfahrens gestützt werden.</P><P>(5) Die Einlegung der Revision und die Zustimmung des Gegners gelten als Verzicht auf die Berufung, wenn das Sozialgericht die Revision zugelassen hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 161 Abs. 1 Satz 1** (Revision gegen das Urteil eines Sozialgerichts unter Übergehung der Berufungsinstanz, wenn der Gegner schriftlich zustimmt und das Sozialgericht die Revision im Urteil oder auf Antrag durch Beschluss zulässt). Out of scope: Abs. 1 Satz 2 (Antragsfrist von einem Monat und Form des Antrags), Abs. 1 Satz 3 (Beifügung der Zustimmungserklärung), Abs. 2 (Voraussetzungen nach § 160 Abs. 2 Nr. 1 oder 2 und Bindung an die Zulassung), Abs. 3 (Beginn der Fristen nach Zustellung) and Abs. 4 and 5. The legal consequence of Satz 1 (die Revision steht den Beteiligten zu) is not an input element; the verdict `Holds` already means that the consequence applies.

| Element id | Words of the slice (Abs. 1 Satz 1) | Kind | Role |
|---|---|---|---|
| `urteil_sozialgericht` | „Gegen das Urteil eines Sozialgerichts“ | BOOL | `trigger` |
| `gegner_zustimmung` | „wenn der Gegner schriftlich zustimmt“ | BOOL | condition in `holds` |
| `revision_zugelassen` | „wenn sie von dem Sozialgericht im Urteil oder auf Antrag durch Beschluß zugelassen wird“ | BOOL | condition in `holds` |

The slice states no number in Abs. 1 Satz 1, so no integer element is used. The alternatives of the admission („im Urteil“ or „auf Antrag durch Beschluß“) are modelled as one Boolean element (`revision_zugelassen`), which is true if the Sozialgericht admits the revision by either route.

## Verdict rule

- **`Silent`:** `urteil_sozialgericht` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `gegner_zustimmung` and `revision_zugelassen` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: `SGG161-C1` (Holds), `SGG161-C2` (Silent, no judgment), `SGG161-C3` (Negated, consent and admission missing), `SGG161-C4` (Silent, isolated flip of the trigger), `SGG161-C5` (Negated, isolated flip of the consent) and `SGG161-C6` (Negated, isolated flip of the admission).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `gegnerZustimmung` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (Kläger, Revisionsführer) and `seats/beklagter.json` (Beklagter, Revisionsgegner) map the same three core fields. The trigger question names the Sozialgericht judgment. The consent question names the opposing party in writing. The admission question names both routes of admission: „im Urteil“ and „auf Antrag durch Beschluss“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
