# AktG § 135a — Mehrstimmrechtsaktien

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 135a, 332536, 334168, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Satzung kann Namensaktien mit Mehrstimmrechten vorsehen. Die Mehrstimmrechte dürfen höchstens das Zehnfache des Stimmrechts nach § 134 Absatz 1 Satz 1 betragen. Ein Beschluss der Hauptversammlung zur Ausstattung oder Ausgabe von Aktien mit Mehrstimmrechten bedarf der Zustimmung aller betroffenen Aktionäre.</P><P>(2) Bei börsennotierten Gesellschaften sowie Gesellschaften, deren Aktien in den Handel im Freiverkehr nach § 48 des Börsengesetzes einbezogen sind, erlöschen die Mehrstimmrechte im Fall der Übertragung der Aktie. Sie erlöschen spätestens zehn Jahre nach Börsennotierung der Gesellschaft oder Einbeziehung der Aktien in den Handel im Freiverkehr, wenn die Satzung keine kürzere Frist vorsieht. Die Frist nach Satz 2 kann in der Satzung um eine bestimmte Frist von bis zu zehn Jahren verlängert werden. Der Beschluss über die Verlängerung darf frühestens ein Jahr vor Ablauf der Frist nach Satz 2 gefasst werden und bedarf einer Mehrheit, die mindestens drei Viertel des bei der Beschlussfassung vertretenen Grundkapitals umfasst. Die Satzung kann eine größere Kapitalmehrheit bestimmen. Sind mehrere Gattungen von stimmberechtigten Aktien vorhanden, so bedarf der Beschluss zu seiner Wirksamkeit der Zustimmung der Aktionäre jeder Gattung. Über die Zustimmung haben die Aktionäre jeder Gattung einen Sonderbeschluss zu fassen. Für diesen gelten die Sätze 4 und 5.</P><P>(3) Die Satzung kann weitere Erfordernisse aufstellen.</P><P>(4) Bei Beschlüssen nach § 119 Absatz 1 Nummer 5 sowie § 142 Absatz 1 berechtigen Mehrstimmrechtsaktien zu nur einer Stimme.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 135a Abs. 1** (Mehrstimmrechtsaktien). Satz 1 carries the trigger (`Die Satzung kann Namensaktien mit Mehrstimmrechten vorsehen.`), Satz 2 the tenfold limit and Satz 3 the consent requirement for the Hauptversammlungsbeschluss. The other subsections are out of scope: Abs. 2 (Erlöschen der Mehrstimmrechte, Fristen), Abs. 3 (weitere Erfordernisse der Satzung) and Abs. 4 (Stimmrecht bei Beschlüssen nach § 119 Abs. 1 Nr. 5 und § 142 Abs. 1).

The statute states no integer threshold that fits a protocol unit kind: the tenfold factor is a multiplier, not an amount, a period or a rate. It is therefore modelled as a BOOL condition ("höchstens das Zehnfache"). The referenced § 134 Abs. 1 Satz 1 voting right is not modelled and enters only as part of that Boolean condition.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `multivote_shares_in_articles` (trigger) | BOOL | `Die Satzung kann Namensaktien mit Mehrstimmrechten vorsehen.` (Abs. 1 Satz 1) | `multivoteSharesInArticles` |
| `votes_not_above_tenfold` | BOOL | `Die Mehrstimmrechte dürfen höchstens das Zehnfache des Stimmrechts nach § 134 Absatz 1 Satz 1 betragen.` (Abs. 1 Satz 2) | `votesNotAboveTenfold` |
| `consent_all_affected_shareholders` | BOOL | `Ein Beschluss der Hauptversammlung zur Ausstattung oder Ausgabe von Aktien mit Mehrstimmrechten bedarf der Zustimmung aller betroffenen Aktionäre.` (Abs. 1 Satz 3) | `consentAllAffectedShareholders` |

The consequence of the provision is not an input element. The element `consent_all_affected_shareholders` maps the consent requirement onto the shareholders' meeting resolution on the issuing or granting of multiple-vote shares. The model treats that resolution as the act that the Satzung provision in `multivote_shares_in_articles` reflects. This is a modelling choice, recorded under scope limits below.

## Verdict rule

- **`Holds`:** the trigger holds, `votes_not_above_tenfold` holds and `consent_all_affected_shareholders` holds.
- **`Negated`:** the trigger holds but the tenfold limit is exceeded or the consent of all affected shareholders is missing (or both).
- **`Silent`:** the trigger fails. The articles do not provide multiple-vote shares, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS135a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same setting with the tenfold limit kept, `Holds`, versus the same setting with the limit exceeded, `Negated`. Only `votes_not_above_tenfold` differs.
- `holds_requires_all_elements`: `Holds` forces all three conditions.
- `silent_requires_trigger_absent`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/gesellschaft.json` (Gesellschaft) and `seats/minderheitsaktionaer.json` (Minderheitsaktionär). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no multiple-vote provision, two variants), and isolated flips of the Holds vector for each element (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

- Only Abs. 1 is modelled. Abs. 2 to 4 are out of scope, as stated above.
- The verdict states only whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, the content of the Satzung, the voting-right baseline of § 134 Abs. 1 Satz 1, or the consequences of a Negated setting.
- Uncertain point: Abs. 1 Satz 3 speaks of a Hauptversammlungsbeschluss, while Satz 1 speaks of the Satzung. The model combines them into one verdict. A split reading (separate resolution act and Satzung provision) is not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
