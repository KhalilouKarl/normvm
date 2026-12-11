# StPO § 170 — Entscheidung über eine Anklageerhebung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stpo, § 170, 577200, 577745, c2ee21be59fb0cabc9570e8f5577fa1a105acce6b59e7689a4bb5e324ea393f9) -->
```xml-slice
<Content><P>(1) Bieten die Ermittlungen genügenden Anlaß zur Erhebung der öffentlichen Klage, so erhebt die Staatsanwaltschaft sie durch Einreichung einer Anklageschrift bei dem zuständigen Gericht.</P><P>(2) Andernfalls stellt die Staatsanwaltschaft das Verfahren ein. Hiervon setzt sie den Beschuldigten in Kenntnis, wenn er als solcher vernommen worden ist oder ein Haftbefehl gegen ihn erlassen war; dasselbe gilt, wenn er um einen Bescheid gebeten hat oder wenn ein besonderes Interesse an der Bekanntgabe ersichtlich ist.</P></Content>
```

## Tatbestand → elements

This cluster models the operative rule of **Abs. 2 Satz 2** (Benachrichtigung des Beschuldigten bei Einstellung), in the scope of the Einstellung case that Abs. 2 Satz 1 introduces with the word *Andernfalls*. Abs. 1 (Anklageerhebung) and the consequence in Abs. 2 Satz 1 (Einstellung des Verfahrens) are out of scope. The verdict decides only whether the notification condition is met; it does not decide the Einstellung itself.

The three elements are conditions only. The legal consequence (*setzt ... in Kenntnis*) is not an element.

| Element id | Kind | Statutory words (verbatim from the slice) | Role |
|---|---|---|---|
| `ermittlungen_ohne_genuegenden_anlass` | BOOL | `(2) Andernfalls` (the investigations do not offer sufficient cause, the negation of Abs. 1 `Bieten die Ermittlungen genügenden Anlaß zur Erhebung der öffentlichen Klage`) | trigger |
| `beschuldigter_vernommen_oder_haftbefehl` | BOOL | `wenn er als solcher vernommen worden ist oder ein Haftbefehl gegen ihn erlassen war` | alternative 1 and 2 of the first clause |
| `bescheid_erbeten_oder_interesse` | BOOL | `dasselbe gilt, wenn er um einen Bescheid gebeten hat oder wenn ein besonderes Interesse an der Bekanntgabe ersichtlich ist` | alternative 3 and 4 of the second clause |

The two groups of alternatives are kept as one element each, because the statute joins them with *oder* inside one condition. Each element carries its alternatives in its seat questions.

### Verdict rule

- `Silent`: `ermittlungen_ohne_genuegenden_anlass` is false. The Einstellung case does not arise, so Abs. 2 Satz 2 is not engaged.
- `Holds`: the trigger is true and at least one of `beschuldigter_vernommen_oder_haftbefehl` or `bescheid_erbeten_oder_interesse` is true. The notification to the Beschuldigten applies.
- `Negated`: the trigger is true and neither alternative group is true.

The holds expression is `all[trigger, any[beschuldigter_vernommen_oder_haftbefehl, bescheid_erbeten_oder_interesse]]`.

### Witnesses

`core.lean` proves `silent_witness`, `negated_witness` and `holds_witness`, a `boundary_witness` (the two inputs differ only in the `beschuldigter_vernommen_oder_haftbefehl` element, and the verdict changes from `Negated` to `Holds`), and the structural lemmas `holds_requires_trigger_and_alternative` and `silent_requires_no_trigger`.

`export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

### Scope limits

- Only Abs. 2 Satz 2 is modelled. Abs. 1 and Abs. 2 Satz 1 (Einstellung) are out of scope.
- The notion of *besonderes Interesse an der Bekanntgabe* is taken as a Boolean input. The cluster does not decide when such an interest is apparent.
- No time limit, form or content of the notification is modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
