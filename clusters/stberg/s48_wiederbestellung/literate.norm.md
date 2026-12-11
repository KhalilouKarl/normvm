# StBerG § 48 — Wiederbestellung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 48, 178910, 180304, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Ehemalige Steuerberater und Steuerbevollmächtigte können wiederbestellt werden, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn die Bestellung nach § 45 Absatz 1 Satz 1 Nummer 2 erloschen ist; wurde auf die Bestellung nach Einleitung eines berufsgerichtlichen Verfahrens (§ 114) verzichtet, kann die Wiederbestellung nicht vor Ablauf von acht Jahren erfolgen, es sei denn, dass eine Ausschließung aus dem Beruf nicht zu erwarten war;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wenn im Falle des Erlöschens der Bestellung nach § 45 Absatz 1 Satz 1 Nummer 3 die rechtskräftige Ausschließung aus dem Beruf im Gnadenwege aufgehoben worden ist oder seit der rechtskräftigen Ausschließung mindestens acht Jahre verstrichen sind;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">wenn die Bestellung nach § 46 widerrufen ist und die Gründe, die für den Widerruf maßgeblich gewesen sind, nicht mehr bestehen.</LA></DD></DL></P><P>(2) Die Vorschriften des § 40 gelten vorbehaltlich des Absatzes 3 entsprechend für die Wiederbestellung.</P><P>(3) Für die Bearbeitung des Antrags auf Wiederbestellung hat der Bewerber eine Gebühr von einhundertfünfundzwanzig Euro an die zuständige Steuerberaterkammer zu zahlen, soweit nicht durch eine Gebührenordnung nach § 79 Abs. 2 etwas anderes bestimmt ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 48 Abs. 1 Nr. 3** (Wiederbestellung, wenn die Bestellung nach § 46 widerrufen ist und die Gründe für den Widerruf nicht mehr bestehen). The trigger is the Abs. 1 Satz 1 subject `Ehemalige Steuerberater und Steuerbevollmächtigte`.

Out of scope in this cluster: **Abs. 1 Nr. 1** (erloschen nach § 45 Abs. 1 Satz 1 Nr. 2, with the eight-year proviso after a waiver), **Abs. 1 Nr. 2** (erloschen nach § 45 Abs. 1 Satz 1 Nr. 3, with Gnadenweg or the eight-year period), **Abs. 2** (cross-reference to § 40), and **Abs. 3** (fee of one hundred twenty-five euros for the application). A `Holds` verdict therefore means only that the conditions of Nr. 3 are met; it does not state that reappointment is available under Nr. 1 or Nr. 2.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `former_stb` (trigger) | BOOL | `Ehemalige Steuerberater und Steuerbevollmächtigte` | `formerStb` |
| `widerruf_nach_46` | BOOL | `wenn die Bestellung nach § 46 widerrufen ist` | `widerrufNach46` |
| `gruende_entfallen` | BOOL | `die Gründe, die für den Widerruf maßgeblich gewesen sind, nicht mehr bestehen` | `gruendeEntfallen` |

No element is an integer: the Nr. 3 condition states neither a period nor an amount. The consequence (`können wiederbestellt werden`) is not an input element. `Holds` means that the conditions of Nr. 3 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `widerruf_nach_46` holds and `gruende_entfallen` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the revocation under § 46 is absent or the grounds for it still exist.
- **`Silent`:** the trigger fails. The applicant is not a former Steuerberater or Steuerbevollmächtigter, so § 48 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS48`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same applicant with the revocation and the lapsed grounds, `Holds`, versus the same applicant whose grounds still exist, `Negated`. Only `gruende_entfallen` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the revocation and the lapse of its grounds.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/bewerber.json` (antragstellende Person) and `seats/steuerberaterkammer.json` (zuständige Steuerberaterkammer). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (no revocation), `Negated` (grounds remain), `Negated` (no revocation, grounds lapsed), `Silent` (not a former Steuerberater, with the other two conditions met), and `Silent` (all false). The isolated flips from the `Holds` vector are the grounds flip (`Negated`), the revocation flip (`Negated`, case C4) and the trigger flip (`Silent`, case C5).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Nr. 3 are met in the input facts. It does not model Nr. 1 or Nr. 2, the fee under Abs. 3, the procedure under § 40, or the reasons given for any decision. The notion of `Gründe, die für den Widerruf maßgeblich gewesen sind` is kept as a single Boolean fact supplied by the user; it is not evaluated against the content of § 46.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
