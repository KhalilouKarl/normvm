# VwGO § 124a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 124a, 173639, 176104, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Das Verwaltungsgericht lässt die Berufung in dem Urteil zu, wenn die Gründe des § 124 Abs. 2 Nr. 3 oder Nr. 4 vorliegen. Das Oberverwaltungsgericht ist an die Zulassung gebunden. Zu einer Nichtzulassung der Berufung ist das Verwaltungsgericht nicht befugt.</P><P>(2) Die Berufung ist, wenn sie von dem Verwaltungsgericht zugelassen worden ist, innerhalb eines Monats nach Zustellung des vollständigen Urteils bei dem Verwaltungsgericht einzulegen. Die Berufung muss das angefochtene Urteil bezeichnen.</P><P>(3) Die Berufung ist in den Fällen des Absatzes 2 innerhalb von zwei Monaten nach Zustellung des vollständigen Urteils zu begründen. Die Begründung ist, sofern sie nicht zugleich mit der Einlegung der Berufung erfolgt, bei dem Oberverwaltungsgericht einzureichen. Die Begründungsfrist kann auf einen vor ihrem Ablauf gestellten Antrag von dem Vorsitzenden des Senats verlängert werden. Die Begründung muss einen bestimmten Antrag enthalten sowie die im Einzelnen anzuführenden Gründe der Anfechtung (Berufungsgründe). Mangelt es an einem dieser Erfordernisse, so ist die Berufung unzulässig.</P><P>(4) Wird die Berufung nicht in dem Urteil des Verwaltungsgerichts zugelassen, so ist die Zulassung innerhalb eines Monats nach Zustellung des vollständigen Urteils zu beantragen. Der Antrag ist bei dem Verwaltungsgericht zu stellen. Er muss das angefochtene Urteil bezeichnen. Innerhalb von zwei Monaten nach Zustellung des vollständigen Urteils sind die Gründe darzulegen, aus denen die Berufung zuzulassen ist. Die Begründung ist, soweit sie nicht bereits mit dem Antrag vorgelegt worden ist, bei dem Oberverwaltungsgericht einzureichen. Die Stellung des Antrags hemmt die Rechtskraft des Urteils.</P><P>(5) Über den Antrag entscheidet das Oberverwaltungsgericht durch Beschluss. Die Berufung ist zuzulassen, wenn einer der Gründe des § 124 Abs. 2 dargelegt ist und vorliegt. Der Beschluss soll kurz begründet werden. Mit der Ablehnung des Antrags wird das Urteil rechtskräftig. Lässt das Oberverwaltungsgericht die Berufung zu, wird das Antragsverfahren als Berufungsverfahren fortgesetzt; der Einlegung einer Berufung bedarf es nicht.</P><P>(6) Die Berufung ist in den Fällen des Absatzes 5 innerhalb eines Monats nach Zustellung des Beschlusses über die Zulassung der Berufung zu begründen. Die Begründung ist bei dem Oberverwaltungsgericht einzureichen. Absatz 3 Satz 3 bis 5 gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 124a Abs. 2 Satz 1 und 2** (Frist und Form der Berufung, wenn sie von dem Verwaltungsgericht zugelassen worden ist). Abs. 1, Abs. 3 bis 6 and the Zulassungsverfahren vor dem Oberverwaltungsgericht are out of scope for this cluster.

| Element id | Kind | Slice words (Abs. 2) | Role |
|---|---|---|---|
| `berufung_zugelassen` | BOOL | "wenn sie von dem Verwaltungsgericht zugelassen worden ist" | trigger (E1) |
| `filed_within_one_month` | BOOL | "innerhalb eines Monats nach Zustellung des vollständigen Urteils" | condition (E2) |
| `filed_at_verwaltungsgericht` | BOOL | "bei dem Verwaltungsgericht einzulegen" | condition (E3) |
| `names_angefochtenes_urteil` | BOOL | "Die Berufung muss das angefochtene Urteil bezeichnen" | condition (E4) |

The slice states the one-month period as a period in months, so it is modelled as a BOOL ("innerhalb eines Monats"), not as an integer. No integer element is used.

**Verdict rule**
- `Silent`: E1 is false. The Abs. 2 filing rule is not engaged.
- `Holds`: E1 is true and E2, E3 and E4 are all true.
- `Negated`: E1 is true and at least one of E2 to E4 is false.

**Witnesses** (`core.lean`): `silent_witness` (no admission), `negated_witness` (admitted, filed after one month), `holds_witness` (all four conditions). `boundary_witness` flips the one-month condition on the same admitted appeal, from 3 of 4 (Negated) to 4 of 4 (Holds). `holds_requires_all_elements` and `silent_requires_no_admission` are structural theorems. `export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

**Seats:** `seats/berufungsfuehrer.json` (appellant) and `seats/gegenseite.json` (respondent) map the same four core fields.

**Scope limits:** the Berufungsbegründung deadline in Abs. 3 and Abs. 6 (two months and one month), the Oberverwaltungsgericht filing place, the Zulassungsantrag in Abs. 4 and 5, and the consequence sentence "ist die Berufung unzulässig" are not modelled as elements. The consequence is not an input element.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
