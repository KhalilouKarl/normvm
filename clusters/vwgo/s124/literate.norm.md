# VwGO § 124 — Berufungszulassung (Formal Specification)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 124, 172210, 173436, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Gegen Endurteile einschließlich der Teilurteile nach § 110 und gegen Zwischenurteile nach den §§ 109 und 111 steht den Beteiligten die Berufung zu, wenn sie von dem Verwaltungsgericht oder dem Oberverwaltungsgericht zugelassen wird.</P><P>(2) Die Berufung ist nur zuzulassen, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn ernstliche Zweifel an der Richtigkeit des Urteils bestehen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wenn die Rechtssache besondere tatsächliche oder rechtliche Schwierigkeiten aufweist,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">wenn die Rechtssache grundsätzliche Bedeutung hat,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">wenn das Urteil von einer Entscheidung des Oberverwaltungsgerichts, des Bundesverwaltungsgerichts, des Gemeinsamen Senats der obersten Gerichtshöfe des Bundes oder des Bundesverfassungsgerichts abweicht und auf dieser Abweichung beruht oder</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">wenn ein der Beurteilung des Berufungsgerichts unterliegender Verfahrensmangel geltend gemacht wird und vorliegt, auf dem die Entscheidung beruhen kann.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 124 Abs. 2** (the conditions under which the Berufung is admitted). Abs. 2 lists five alternative grounds, joined by "oder" in Nr. 4 and by the lead-in "nur zuzulassen, wenn". The other parts of the slice are out of scope for this cluster: Abs. 1 is used only as the scope precondition (E0), and no other norm is modelled.

| Element id | Kind | Statutory words (from the slice) | Lean field |
|---|---|---|---|
| `berufungsfaehiges_urteil` (E0, trigger) | BOOL | "Gegen Endurteile einschließlich der Teilurteile … und gegen Zwischenurteile … steht den Beteiligten die Berufung zu" (Abs. 1) | `berufungsfaehigesUrteil` |
| `ernstliche_zweifel` (E1) | BOOL | "wenn ernstliche Zweifel an der Richtigkeit des Urteils bestehen" (Nr. 1) | `ernstlicheZweifel` |
| `besondere_schwierigkeiten` (E2) | BOOL | "wenn die Rechtssache besondere tatsächliche oder rechtliche Schwierigkeiten aufweist" (Nr. 2) | `besondereSchwierigkeiten` |
| `grundsaetzliche_bedeutung` (E3) | BOOL | "wenn die Rechtssache grundsätzliche Bedeutung hat" (Nr. 3) | `grundsaetzlicheBedeutung` |
| `abweichung_beruhend` (E4) | BOOL | "wenn das Urteil von einer Entscheidung des Oberverwaltungsgerichts … abweicht und auf dieser Abweichung beruht" (Nr. 4) | `abweichungBeruhend` |
| `verfahrensmangel` (E5) | BOOL | "wenn ein der Beurteilung des Berufungsgerichts unterliegender Verfahrensmangel geltend gemacht wird und vorliegt, auf dem die Entscheidung beruhen kann" (Nr. 5) | `verfahrensmangel` |

Each element is a Boolean condition. Nr. 4 and Nr. 5 each combine two clauses of the slice into one element (deviation and reliance; assertion and presence of the defect). No element in this cluster is numeric: the slice states no amount, period or count.

## Verdict rule

- **`Holds`:** E0 holds and at least one of E1 to E5 holds. The slice's conditions for admission under Abs. 2 are met on at least one ground.
- **`Negated`:** E0 holds and none of E1 to E5 holds.
- **`Silent`:** E0 fails. No appealable judgment under Abs. 1 is present, so the Abs. 2 test is not engaged.

Holds is the combination `all [E0, any [E1, E2, E3, E4, E5]]` in `manifest.json`. `evalVerdict` in `export.lean` implements the same rule.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no appealable judgment (all elements false).
- `negated_witness`: appealable judgment, no ground of Nr. 1 to 5.
- `holds_witness`: appealable judgment with serious doubts as to correctness (Nr. 1).
- `boundary_witness`: the inputs for `negated_witness` and `holds_witness` differ only in E1, and that single change flips `Negated` to `Holds`.
- `holds_requires_trigger` and `holds_requires_some_ground`: structural lemmas. Holds forces E0, and Holds forces at least one of E1 to E5.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Mirror cases and seats

`tests/mirror_cases.json` holds eight fixtures covering Holds (one per ground, Nr. 1 to 5), Negated (no ground), and Silent (no judgment, with and without the grounds present). The two seats `seats/antragsteller.json` (Zulassungsantragsteller) and `seats/gegenpartei.json` (Gegenpartei) map the same six core fields under different wording. Both use `eval_tatbestand_v1`.

## Scope limits and open points

- Out of scope: the rest of § 124 Abs. 1 (Zulassung by the court of first instance or the higher court), the procedural rules for the application, and the treatment of the grounds in other sections of VwGO.
- Nr. 4 names the higher courts by a list in the slice. The model takes the listed decision as a single Boolean input and does not decide which decisions fall within the list.
- Nr. 5 asks whether the defect "vorliegt" and "beruhen kann". Both are modelled as one Boolean input, without a separate test of the causal link.
- Doctrinal reading of "ernstliche Zweifel", "besondere Schwierigkeiten" and "grundsätzliche Bedeutung" is not modelled. The cluster takes these as Boolean inputs and does not decide them.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
