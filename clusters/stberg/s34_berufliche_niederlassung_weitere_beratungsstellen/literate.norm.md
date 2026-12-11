# StBerG § 34 — Berufliche Niederlassung, weitere Beratungsstellen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 34, 135029, 136602, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Steuerberater und Steuerbevollmächtigte müssen unmittelbar nach der Bestellung eine berufliche Niederlassung begründen und eine solche unterhalten. Berufliche Niederlassung eines selbständigen Steuerberaters oder Steuerbevollmächtigten ist die eigene Praxis, von der aus er seinen Beruf überwiegend ausübt. Als berufliche Niederlassung eines ausschließlich nach § 58 angestellten Steuerberaters oder Steuerbevollmächtigten gilt seine regelmäßige, bei mehreren Anstellungsverhältnissen seine zuerst begründete Arbeitsstätte.</P><P>(2) Weitere Beratungsstellen können unterhalten werden, soweit dadurch die Erfüllung der Berufspflichten nicht beeinträchtigt wird. Leiter der weiteren Beratungsstelle muss jeweils ein anderer Steuerberater oder Steuerbevollmächtigter sein, der seine berufliche Niederlassung am Ort der Beratungsstelle oder in deren Nahbereich hat. Satz 2 gilt nicht, wenn die weitere Beratungsstelle in einem anderen Mitgliedstaat der Europäischen Union oder in einem anderen Vertragsstaat des Abkommens über den Europäischen Wirtschaftsraum oder in der Schweiz liegt. Die für die berufliche Niederlassung zuständige Steuerberaterkammer kann auf Antrag eine Ausnahme von Satz 2 zulassen. Liegt die weitere Beratungsstelle in einem anderen Kammerbezirk, ist vor der Erteilung der Ausnahmegenehmigung die für die weitere Beratungsstelle zuständige Steuerberaterkammer zu hören. Eine Ausnahmegenehmigung ist nur für eine weitere Beratungsstelle des Steuerberaters oder Steuerbevollmächtigten zulässig.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 34 Abs. 2** (weitere Beratungsstellen). Abs. 2 Satz 1 carries the permission (`Weitere Beratungsstellen können unterhalten werden, soweit dadurch die Erfüllung der Berufspflichten nicht beeinträchtigt wird.`). Satz 2 carries the leader requirement, Satz 3 the location exception, and Satz 4 the chamber exception. Abs. 2 Satz 5 and Satz 6 (hearing of another chamber, and the limit to one further office) are procedural conditions for the chamber exception and are not modelled.

Out of scope: Abs. 1 (duty to establish a professional seat and the definition of its location), and the cross-reference to § 58 in Abs. 1.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `weitere_beratungsstelle` (trigger) | BOOL | `Weitere Beratungsstellen können unterhalten werden` | engages the rule |
| `berufspflichten_nicht_beeintraechtigt` | BOOL | `soweit dadurch die Erfüllung der Berufspflichten nicht beeinträchtigt wird` (Satz 1) | required |
| `leiter_erfuellt_anforderung` | BOOL | `Leiter der weiteren Beratungsstelle muss jeweils ein anderer Steuerberater oder Steuerbevollmächtigter sein, der seine berufliche Niederlassung am Ort der Beratungsstelle oder in deren Nahbereich hat` (Satz 2) | alternative |
| `lage_eu_ewr_oder_schweiz` | BOOL | `Satz 2 gilt nicht, wenn die weitere Beratungsstelle in einem anderen Mitgliedstaat der Europäischen Union oder in einem anderen Vertragsstaat des Abkommens über den Europäischen Wirtschaftsraum oder in der Schweiz liegt` (Satz 3) | alternative (exception to Satz 2) |
| `kammer_ausnahme_zugelassen` | BOOL | `Die für die berufliche Niederlassung zuständige Steuerberaterkammer kann auf Antrag eine Ausnahme von Satz 2 zulassen` (Satz 4) | alternative (exception to Satz 2) |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`können unterhalten werden`) is not an input element; `Holds` means the permission applies.

## Verdict rule

- **`Holds`:** `weitere_beratungsstelle` holds, `berufspflichten_nicht_beeintraechtigt` holds, and at least one of `leiter_erfuellt_anforderung`, `lage_eu_ewr_oder_schweiz`, `kammer_ausnahme_zugelassen` holds (`holds` = `all` of the trigger and Satz 1, with an `any` over the three Satz 2 alternatives).
- **`Negated`:** the trigger holds, but Satz 1 fails or none of the three Satz 2 alternatives holds.
- **`Silent`:** the trigger fails. No further advisory office is maintained, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS34`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsNoLeader` (Negated) versus `factsEuLocation` (Holds), differing only in `lage_eu_ewr_oder_schweiz`; and `factsChamberException` (Holds), differing only in `kammer_ausnahme_zugelassen`.
- `holds_requires_all_elements`: `Holds` forces the trigger, Satz 1, and at least one Satz 2 alternative.
- `silent_requires_no_office`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/steuerberater.json` (Steuerberater) and `seats/steuerberaterkammer.json` (Steuerberaterkammer). Each seat question covers its element; the three Satz 2 alternatives each have their own seat field.

`tests/mirror_cases.json` holds nine cases: `Holds` (all conditions), `Negated` (multiple failures), `Silent` (no office), one isolated flip per element. The trigger flip from the Holds vector gives `Silent`; the Satz 1 flip and the leader flip from the Holds vector give `Negated`. The Satz 3 and Satz 4 flips are taken from the Negated vector with the leader absent, because with the leader present they would not change the verdict. A Satz 3 case that does not cure a failed Satz 1 is also included.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, whether an office is a "Nahbereich", whether the chamber's decision on an exception is lawful, or the procedural steps of Satz 5 and Satz 6.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
