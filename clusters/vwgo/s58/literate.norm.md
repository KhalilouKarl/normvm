# VwGO § 58 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 58, 84018, 84804, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Die Frist für ein Rechtsmittel oder einen anderen Rechtsbehelf beginnt nur zu laufen, wenn der Beteiligte über den Rechtsbehelf, die Verwaltungsbehörde oder das Gericht, bei denen der Rechtsbehelf anzubringen ist, den Sitz und die einzuhaltende Frist schriftlich oder elektronisch belehrt worden ist.</P><P>(2) Ist die Belehrung unterblieben oder unrichtig erteilt, so ist die Einlegung des Rechtsbehelfs nur innerhalb eines Jahres seit Zustellung, Eröffnung oder Verkündung zulässig, außer wenn die Einlegung vor Ablauf der Jahresfrist infolge höherer Gewalt unmöglich war oder eine schriftliche oder elektronische Belehrung dahin erfolgt ist, daß ein Rechtsbehelf nicht gegeben sei. § 60 Abs. 2 gilt für den Fall höherer Gewalt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 58 Abs. 1** (Beginn der Rechtsbehelfsfrist nach Belehrung). Sentence 1 of Abs. 1 states the rule: the time limit for a remedy starts to run only if the party has been instructed in writing or electronically about the remedy, the authority or court where it is to be filed, its seat and the deadline. Abs. 2 (the one-year limit where the instruction is omitted or incorrect, with its exceptions) is out of scope and is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `remedy_time_limit_at_issue` (trigger) | BOOL | `Die Frist für ein Rechtsmittel oder einen anderen Rechtsbehelf` | `remedyTimeLimitAtIssue` |
| `instructed_in_writing_or_electronically` | BOOL | `schriftlich oder elektronisch belehrt worden ist` | `instructedInWritingOrElectronically` |
| `instruction_states_remedy_seat_and_deadline` | BOOL | `über den Rechtsbehelf, die Verwaltungsbehörde oder das Gericht, bei denen der Rechtsbehelf anzubringen ist, den Sitz und die einzuhaltende Frist` | `instructionStatesRemedySeatAndDeadline` |

No element is an integer: the slice states no amount, period in days or count for this subsection. The consequence (the time limit begins to run, `beginnt nur zu laufen`) is not an input element. `Holds` means that the time limit begins to run under Abs. 1.

## Verdict rule

- **`Holds`:** the trigger holds, and both `instructed_in_writing_or_electronically` and `instruction_states_remedy_seat_and_deadline` hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the instruction is not given in writing or electronically, or does not state all four required items.
- **`Silent`:** the trigger fails. No time limit for a remedy is at issue, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS58`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same remedy with the complete written or electronic instruction, `Holds`, versus the same remedy without a written or electronic instruction, `Negated`. Only `instructed_in_writing_or_electronically` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_time_limit`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/behoerde.json` (Verwaltungsbehörde) and `seats/beteiligter.json` (Beteiligter). Each seat question covers both alternatives of the element it maps to (`schriftlich oder elektronisch`, and `Verwaltungsbehörde oder Gericht`). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (three cases), and `Silent` (three cases). The isolated flips of each element from the `Holds` vector are `VWGO58-C2` (form), `VWGO58-C3` (content) and `VWGO58-C5` (trigger, which gives `Silent`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model Abs. 2 (omitted or incorrect instruction and the one-year limit), the content of § 60 Abs. 2 referred to there, how the facts are established, or the procedural consequences of a time limit running or not running.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
