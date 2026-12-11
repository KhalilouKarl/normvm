# SGG § 160 — Zulassung der Revision (Abs. 2, Formal Specification)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 160, 196172, 197460, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Gegen das Urteil eines Landessozialgerichts und gegen den Beschluss nach § 55a Absatz 5 Satz 1 steht den Beteiligten die Revision an das Bundessozialgericht nur zu, wenn sie in der Entscheidung des Landessozialgerichts oder in dem Beschluß des Bundessozialgerichts nach § 160a Abs. 4 Satz 1 zugelassen worden ist.</P><P>(2) Sie ist nur zuzulassen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Rechtssache grundsätzliche Bedeutung hat oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">das Urteil von einer Entscheidung des Bundessozialgerichts, des Gemeinsamen Senats der obersten Gerichtshöfe des Bundes oder des Bundesverfassungsgerichts abweicht und auf dieser Abweichung beruht oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">ein Verfahrensmangel geltend gemacht wird, auf dem die angefochtene Entscheidung beruhen kann; der geltend gemachte Verfahrensmangel kann nicht auf eine Verletzung der §§ 109 und 128 Abs. 1 Satz 1 und auf eine Verletzung des § 103 nur gestützt werden, wenn er sich auf einen Beweisantrag bezieht, dem das Landessozialgericht ohne hinreichende Begründung nicht gefolgt ist.</LA></DD></DL></P><P>(3) Das Bundessozialgericht ist an die Zulassung gebunden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 160 Abs. 2** (Zulassungsgründe der Revision). Out of scope: Abs. 1 (Revision only if admitted in the judgment or in the Beschluss under § 160a Abs. 4 Satz 1) is used only as the trigger context via E1; Abs. 3 (binding effect of the admission) is not modelled.

The `@ref` slice quotes Abs. 1 to Abs. 3. Only the text of Abs. 2 is mapped below.

| Element | Statutory words (Abs. 2 unless stated) | Kind | Role |
|---|---|---|---|
| E1 `lsg_decision_under_review` | Urteil eines Landessozialgerichts; Beschluss nach § 55a Abs. 5 Satz 1 (Abs. 1 Satzbeginn) | BOOL | trigger |
| E2 `grundsaetzliche_bedeutung` | „die Rechtssache grundsätzliche Bedeutung hat“ (Nr. 1) | BOOL | ground |
| E3 `abweichung_beruht` | „das Urteil von einer Entscheidung des Bundessozialgerichts, des Gemeinsamen Senats der obersten Gerichtshöfe des Bundes oder des Bundesverfassungsgerichts abweicht und auf dieser Abweichung beruht“ (Nr. 2) | BOOL | ground |
| E4 `verfahrensmangel_erheblich` | „ein Verfahrensmangel geltend gemacht wird, auf dem die angefochtene Entscheidung beruhen kann“ (Nr. 3, Satz 1) | BOOL | ground (part) |
| E5 `beweisrecht_ruege_ausgeschlossen` | „kann nicht auf eine Verletzung der §§ 109 und 128 Abs. 1 Satz 1 und auf eine Verletzung des § 103 nur gestützt werden, wenn er sich auf einen Beweisantrag bezieht, dem das Landessozialgericht ohne hinreichende Begründung nicht gefolgt ist“ (Nr. 3, Satz 2) | BOOL | restriction |

Integer elements: none. The slice states no amount, day, count or percentage that acts as a threshold in Abs. 2. Section numbers are identifiers, not thresholds, and are not modelled as numbers.

E5 is `true` when the restriction of Nr. 3 Satz 2 applies, that is, the defect rests only on §§ 109, 128 Abs. 1 Satz 1 or § 103 and is not tied to a Beweisantrag which the Landessozialgericht disregarded without sufficient reason. E5 is `false` when the defect is not restricted in this way.

## Verdict rule

- `trigger` = E1. When E1 is false the verdict is **Silent**.
- `holds` = `all [E1, any [E2, E3, all [E4, not E5]]]`.
- **Holds**: E1 holds and at least one admission ground applies.
- **Negated**: E1 holds and no admission ground applies.

The Lean function `NormVM.Clusters.SggS160.Export.evalVerdict` takes the five elements in element order and returns `StatutoryVerdict`. `scripts/verify_tatbestand.py` checks it against the Rust kernel on every vector.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: E1 false with E2 true (the ground does not matter without a judgment under review).
- `negated_witness`: E1 true, no ground.
- `holds_witness`: E1 and E2 true.
- `boundary_witness`: E5 is the only difference between two procedural cases. With E5 true the verdict is Negated; with E5 false it is Holds.
- `holds_requires_trigger_and_ground` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/revisionsklaeger.json` (party seeking admission) and `seats/revisionsbeklagter.json` (opposing party). `tests/mirror_cases.json` holds ten fixtures covering Holds (each ground separately, and all grounds together), Negated (no ground, and the Satz 2 restriction alone) and Silent (trigger off with grounds present, and all false).

## Scope limits

- Only Abs. 2 is modelled. Abs. 1 and Abs. 3 are not decided here.
- The grounds are taken as Boolean inputs. The cluster does not decide whether a case is of fundamental significance, whether a deviation exists, or whether a defect could have affected the decision. These are facts supplied per case.
- The verdict is a formal reading of the admission grounds. It does not state whether a Beschwerde under § 160a is admissible or well-founded.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
