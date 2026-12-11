# ZVG § 30d — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zvg, § 30d, 31568, 33781, 110d2037c571f5ce3fe1fde1b1328e3ed4c809d89cb3967b09a18acc0fe2f167) -->
```xml-slice
<Content><P>(1) Ist über das Vermögen des Schuldners ein Insolvenzverfahren eröffnet, so ist auf Antrag des Insolvenzverwalters die Zwangsversteigerung einstweilen einzustellen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">im Insolvenzverfahren der Berichtstermin nach § 29 Abs. 1 Nr. 1 der Insolvenzordnung noch bevorsteht,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">das Grundstück nach dem Ergebnis des Berichtstermins nach § 29 Abs. 1 Nr. 1 der Insolvenzordnung im Insolvenzverfahren für eine Fortführung des Unternehmens oder für die Vorbereitung der Veräußerung eines Betriebs oder einer anderen Gesamtheit von Gegenständen benötigt wird,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">durch die Versteigerung die Durchführung eines vorgelegten Insolvenzplans gefährdet würde oder</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">in sonstiger Weise durch die Versteigerung die angemessene Verwertung der Insolvenzmasse wesentlich erschwert würde.</LA></DD></DL>Der Antrag ist abzulehnen, wenn die einstweilige Einstellung dem Gläubiger unter Berücksichtigung seiner wirtschaftlichen Verhältnisse nicht zuzumuten ist.</P><P>(2) Hat der Schuldner einen Insolvenzplan vorgelegt und ist dieser nicht nach § 231 der Insolvenzordnung zurückgewiesen worden, so ist die Zwangsversteigerung auf Antrag des Schuldners unter den Voraussetzungen des Absatzes 1 Satz 1 Nr. 3, Satz 2 einstweilen einzustellen.</P><P>(3) § 30b Abs. 2 bis 4 gilt entsprechend mit der Maßgabe, daß an die Stelle des Schuldners der Insolvenzverwalter tritt, wenn dieser den Antrag gestellt hat, und daß die Zwangsversteigerung eingestellt wird, wenn die Voraussetzungen für die Einstellung glaubhaft gemacht sind.</P><P>(4) Ist vor der Eröffnung des Insolvenzverfahrens ein vorläufiger Verwalter bestellt, so ist auf dessen Antrag die Zwangsversteigerung einstweilen einzustellen, wenn glaubhaft gemacht wird, daß die einstweilige Einstellung zur Verhütung nachteiliger Veränderungen in der Vermögenslage des Schuldners erforderlich ist. Ist ein vorläufiger Sachwalter bestellt, so steht dieses Antragsrecht dem Schuldner zu.*%</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 30d Abs. 1 Satz 1 and Satz 2** (einstweilige Einstellung der Zwangsversteigerung auf Antrag des Insolvenzverwalters). Satz 1 carries the trigger and the grounds (`Ist über das Vermögen des Schuldners ein Insolvenzverfahren eröffnet, so ist auf Antrag des Insolvenzverwalters die Zwangsversteigerung einstweilen einzustellen, wenn …`). Satz 2 (`Der Antrag ist abzulehnen, wenn …`) is modelled as one further condition. Its consequence (`abzulehnen`) is not an input.

Out of scope: Abs. 2 (debtor's insolvency plan), Abs. 3 (reference to § 30b Abs. 2 bis 4) and Abs. 4 (provisional administrator or provisional Sachwalter). The grounds of Satz 1 Nr. 1 to 4 are not split into separate inputs. They enter as one Boolean element with the four alternatives listed in the seat questions.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `insolvency_opened` (trigger) | BOOL | `Ist über das Vermögen des Schuldners ein Insolvenzverfahren eröffnet` | `insolvencyOpened` |
| `application_by_administrator` | BOOL | `auf Antrag des Insolvenzverwalters` | `applicationByAdministrator` |
| `stay_ground` | BOOL | `wenn` followed by Nr. 1 `der Berichtstermin … noch bevorsteht`, Nr. 2 `das Grundstück … benötigt wird`, Nr. 3 `die Durchführung eines vorgelegten Insolvenzplans gefährdet würde`, Nr. 4 `die angemessene Verwertung der Insolvenzmasse wesentlich erschwert würde` | `stayGround` |
| `stay_unreasonable_for_creditor` | BOOL | `Der Antrag ist abzulehnen, wenn die einstweilige Einstellung dem Gläubiger unter Berücksichtigung seiner wirtschaftlichen Verhältnisse nicht zuzumuten ist.` (Satz 2) | `stayUnreasonableForCreditor` |

No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** the trigger holds, the stay is requested by the insolvency administrator, one of the grounds applies, and the stay is not unreasonable for the creditor (`holds` = `all` of the three positive elements and `not` of `stay_unreasonable_for_creditor`).
- **`Negated`:** the trigger holds but the application, the ground or the reasonableness condition fails. Example: `Negated` when `stay_unreasonable_for_creditor` is true.
- **`Silent`:** the trigger fails. No insolvency proceedings have been opened over the debtor's assets, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZvgS30d`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with the stay reasonable for the creditor, `Holds`, versus the same facts with `stay_unreasonable_for_creditor` present, `Negated`. Only `stay_unreasonable_for_creditor` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the administrator's application, the ground, and the absence of the unreasonableness.
- `silent_requires_insolvency`: `Silent` is reached only when no insolvency proceedings have been opened.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/insolvenzverwalter.json` (Insolvenzverwalter, applicant) and `seats/glaeubiger.json` (Gläubiger, opposing party). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (all false), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the other three give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 and Satz 2 are met in the input facts. It does not model how the facts are established, how the Berichtstermin or the Insolvenzplan proceed, the procedure of Abs. 2 to 4, or the procedural consequences of a stay.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
