# AktG § 65 — Zahlungspflicht der Vormänner

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 65, 112868, 114435, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Jeder im Aktienregister verzeichnete Vormann des ausgeschlossenen Aktionärs ist der Gesellschaft zur Zahlung des rückständigen Betrags verpflichtet, soweit dieser von seinen Nachmännern nicht zu erlangen ist. Von der Zahlungsaufforderung an einen früheren Aktionär hat die Gesellschaft seinen unmittelbaren Vormann zu benachrichtigen. Daß die Zahlung nicht zu erlangen ist, wird vermutet, wenn sie nicht innerhalb eines Monats seit der Zahlungsaufforderung und der Benachrichtigung des Vormanns eingegangen ist. Gegen Zahlung des rückständigen Betrags wird die neue Urkunde ausgehändigt.</P><P>(2) Jeder Vormann ist nur zur Zahlung der Beträge verpflichtet, die binnen zwei Jahren eingefordert werden. Die Frist beginnt mit dem Tag, an dem die Übertragung der Aktie zum Aktienregister der Gesellschaft angemeldet wird.</P><P>(3) Ist die Zahlung des rückständigen Betrags von Vormännern nicht zu erlangen, so hat die Gesellschaft die Aktie unverzüglich zum Börsenpreis und beim Fehlen eines Börsenpreises durch öffentliche Versteigerung zu verkaufen. Ist von der Versteigerung am Sitz der Gesellschaft kein angemessener Erfolg zu erwarten, so ist die Aktie an einem geeigneten Ort zu verkaufen. Zeit, Ort und Gegenstand der Versteigerung sind öffentlich bekanntzumachen. Der ausgeschlossene Aktionär und seine Vormänner sind besonders zu benachrichtigen; die Benachrichtigung kann unterbleiben, wenn sie untunlich ist. Bekanntmachung und Benachrichtigung müssen mindestens zwei Wochen vor der Versteigerung ergehen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 65 Abs. 1** (Zahlungspflicht des im Aktienregister verzeichneten Vormanns). Sentence 1 carries the rule and its conditions. Sentence 2 (Benachrichtigung des unmittelbaren Vormanns) and sentence 3 (Vermutung) supply the presumption route that is modelled in the third element. The consequence (`ist ... zur Zahlung ... verpflichtet`) is not an input element; `Holds` means that the conditions of Abs. 1 are met.

Out of scope: Abs. 2 (two-year limit on the amounts demanded, a period stated in years), Abs. 3 (sale of the share), and the final sentence of Abs. 1 (handing over the new certificate against payment).

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `registered_prior_holder` (trigger) | BOOL | `Jeder im Aktienregister verzeichnete Vormann des ausgeschlossenen Aktionärs` (Satz 1) | Engages the norm. `Jeder` is the addressee and is not an element. |
| `not_recoverable_from_successors` | BOOL | `soweit dieser von seinen Nachmännern nicht zu erlangen ist` (Satz 1) | First route to the non-recoverability condition. |
| `presumption_non_receipt_applies` | BOOL | `Von der Zahlungsaufforderung an einen früheren Aktionär hat die Gesellschaft seinen unmittelbaren Vormann zu benachrichtigen.` (Satz 2) and `Daß die Zahlung nicht zu erlangen ist, wird vermutet, wenn sie nicht innerhalb eines Monats seit der Zahlungsaufforderung und der Benachrichtigung des Vormanns eingegangen ist.` (Satz 3) | Second route: the statutory presumption of non-recoverability. The three facts it rests on (demand, notice, no receipt within one month) are combined into one element because the presumption is a single legal route. |

No element is an integer. The one-month period is a stated period in months and is therefore a BOOL (`nicht innerhalb eines Monats`). The two-year period of Abs. 2 is out of scope.

## Verdict rule

- **`Holds`:** `registered_prior_holder` holds and at least one route to non-recoverability holds: `not_recoverable_from_successors` or `presumption_non_receipt_applies`. `holds` = `all` of the trigger and `any` of the two routes.
- **`Negated`:** the trigger holds, but neither `not_recoverable_from_successors` nor `presumption_non_receipt_applies` holds.
- **`Silent`:** the trigger fails. The person is not a registered prior holder, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS65`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the registered prior holder with the non-recoverability established by fact (`Holds`), versus the same holder with neither route (`Negated`). Only `not_recoverable_from_successors` differs.
- `holds_requires_trigger_and_recovery`: `Holds` forces the trigger and at least one route to non-recoverability.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/gesellschaft.json` (Gesellschaft) and `seats/vormann.json` (Vormann). Each seat asks about the trigger, about the fact route, and about the presumption route, so every statutory alternative of the element `not_recoverable_from_successors` and of the presumption has its own question.

`tests/mirror_cases.json` holds seven cases: three `Holds` vectors (fact route, presumption route, both routes), one `Negated`, and three `Silent` vectors. The isolated flips from the `Holds` vectors are: the trigger flip (`AKTG65-C5`, from the fact-route vector), the fact-route flip (`AKTG65-C4`), and the presumption flip from the presumption-route vector, which gives the same input as `AKTG65-C4`. That input is therefore listed once.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model the amount owed, the partial liability (`soweit`), the rebuttal of the presumption, the notice requirements of Abs. 3, or the period in Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
