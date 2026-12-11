# ZPO § 406 — Ablehnung eines Sachverständigen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 406, 556069, 557303, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Ein Sachverständiger kann aus denselben Gründen, die zur Ablehnung eines Richters berechtigen, abgelehnt werden. Ein Ablehnungsgrund kann jedoch nicht daraus entnommen werden, dass der Sachverständige als Zeuge vernommen worden ist.</P><P>(2) Der Ablehnungsantrag ist bei dem Gericht oder Richter, von dem der Sachverständige ernannt ist, vor seiner Vernehmung zu stellen, spätestens jedoch binnen zwei Wochen nach Verkündung oder Zustellung des Beschlusses über die Ernennung. Zu einem späteren Zeitpunkt ist die Ablehnung nur zulässig, wenn der Antragsteller glaubhaft macht, dass er ohne sein Verschulden verhindert war, den Ablehnungsgrund früher geltend zu machen. Der Antrag kann vor der Geschäftsstelle zu Protokoll erklärt werden.</P><P>(3) Der Ablehnungsgrund ist glaubhaft zu machen; zur Versicherung an Eides statt darf die Partei nicht zugelassen werden.</P><P>(4) Die Entscheidung ergeht von dem im zweiten Absatz bezeichneten Gericht oder Richter durch Beschluss.</P><P>(5) Gegen den Beschluss, durch den die Ablehnung für begründet erklärt wird, findet kein Rechtsmittel, gegen den Beschluss, durch den sie für unbegründet erklärt wird, findet sofortige Beschwerde statt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 406 Abs. 2** (Zeitpunkt und Frist des Ablehnungsantrags gegen einen Sachverständigen). Sentence 1 sets the place, the time (`vor seiner Vernehmung`) and the outer limit (`spätestens jedoch binnen zwei Wochen nach Verkündung oder Zustellung des Beschlusses über die Ernennung`). Sentence 2 (`Zu einem späteren Zeitpunkt ist die Ablehnung nur zulässig, wenn der Antragsteller glaubhaft macht, dass er ohne sein Verschulden verhindert war`) is the excuse for a later motion. The last sentence of Abs. 2 (`Der Antrag kann vor der Geschäftsstelle zu Protokoll erklärt werden.`) is a form rule and is not modelled.

Out of scope: Abs. 1 (the grounds for rejection, which refer to the grounds for rejecting a judge and are not stated in this slice; and the rule on prior testimony as a witness), Abs. 3 (Glaubhaftmachung of the ground and the exclusion of an Eidesstattliche Versicherung), Abs. 4 (the court or judge deciding by Beschluss) and Abs. 5 (appeal against the decision on the motion). The § 406 Abs. 2 verdict says only whether the motion is in time or excused; it does not decide whether the ground for rejection is well founded.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `antrag_gestellt` (trigger) | BOOL | `Der Ablehnungsantrag ist … zu stellen` (an Ablehnungsantrag is made) | `antragGestellt` |
| `vor_vernehmung` | BOOL | `vor seiner Vernehmung zu stellen` | `vorVernehmung` |
| `innerhalb_zwei_wochen` | BOOL | `spätestens jedoch binnen zwei Wochen nach Verkündung oder Zustellung des Beschlusses über die Ernennung` | `innerhalbZweiWochen` |
| `ohne_verschulden_verhindert` | BOOL | `wenn der Antragsteller glaubhaft macht, dass er ohne sein Verschulden verhindert war` | `ohneVerschuldenVerhindert` |

No element is an integer: the period is stated in weeks (`zwei Wochen`), so it is modelled as the Boolean `innerhalb_zwei_wochen` and not as a DAYS value. The consequence (that the motion is `zulässig`) is not an input element; `Holds` means that the motion is admissible under Abs. 2.

## Verdict rule

- **`Holds`:** the trigger holds, and either (`vor_vernehmung` and `innerhalb_zwei_wochen`) or `ohne_verschulden_verhindert` holds. `holds` = `any` of [`all` of the two timing elements, the excuse].
- **`Negated`:** the trigger holds but the motion is neither filed before the Vernehmung and within two weeks, nor excused. Example: `Negated` with the motion filed after the two-week period without excuse (`factsNegated`).
- **`Silent`:** the trigger fails. No Ablehnungsantrag is filed, so Abs. 2 is not engaged.

Note on the excuse: the excuse is an alternative to timely filing, as in the text (`Zu einem späteren Zeitpunkt … nur zulässig, wenn …`). Flipping `ohne_verschulden_verhindert` while the timing elements hold therefore does not change the verdict (`ZPO406-C7`, `Holds`). This is the reading of the disjunction, not a gap in the model.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS406`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same motion filed within two weeks, `Holds`, versus filed after the two weeks without excuse, `Negated`. Only `innerhalb_zwei_wochen` differs.
- `holds_requires_timely_or_excused`: `Holds` forces the timely case or the excuse.
- `silent_requires_no_motion`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller.json` (the applicant seeking rejection of the expert) and `seats/gegenseite.json` (the opposing party). `tests/mirror_cases.json` holds seven cases: `Holds` (timely), `Holds` (late but excused), `Negated` (late, unexcused), `Silent` (no motion, the trigger flip), `Negated` (filed after the Vernehmung within two weeks, the `vor_vernehmung` flip), `Negated` (filed before the Vernehmung after two weeks, the `innerhalb_zwei_wochen` flip), and `Holds` (the excuse flip from the timely vector).

## Scope and limits

The verdict only states whether the timing conditions of Abs. 2 are met, or the excuse is given, in the input facts. It does not model how the facts are established, whether the Ablehnungsgrund itself is justified, the reasons of a decision, or the appeal under Abs. 5.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
