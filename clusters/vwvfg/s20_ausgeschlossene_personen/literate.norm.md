# VwVfG § 20 — Ausgeschlossene Personen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 20, 68961, 72969, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) In einem Verwaltungsverfahren darf für eine Behörde nicht tätig werden, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wer selbst Beteiligter ist;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wer Angehöriger eines Beteiligten ist;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">wer einen Beteiligten kraft Gesetzes oder Vollmacht allgemein oder in diesem Verwaltungsverfahren vertritt;</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">wer Angehöriger einer Person ist, die einen Beteiligten in diesem Verfahren vertritt;</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">wer bei einem Beteiligten gegen Entgelt beschäftigt ist oder bei ihm als Mitglied des Vorstands, des Aufsichtsrates oder eines gleichartigen Organs tätig ist; dies gilt nicht für den, dessen Anstellungskörperschaft Beteiligte ist;</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">wer außerhalb seiner amtlichen Eigenschaft in der Angelegenheit ein Gutachten abgegeben hat oder sonst tätig geworden ist.</LA></DD></DL>Dem Beteiligten steht gleich, wer durch die Tätigkeit oder durch die Entscheidung einen unmittelbaren Vorteil oder Nachteil erlangen kann. Dies gilt nicht, wenn der Vor- oder Nachteil nur darauf beruht, dass jemand einer Berufs- oder Bevölkerungsgruppe angehört, deren gemeinsame Interessen durch die Angelegenheit berührt werden.</P><P>(2) Absatz 1 gilt nicht für Wahlen zu einer ehrenamtlichen Tätigkeit und für die Abberufung von ehrenamtlich Tätigen.</P><P>(3) Wer nach Absatz 1 ausgeschlossen ist, darf bei Gefahr im Verzug unaufschiebbare Maßnahmen treffen.</P><P>(4) Hält sich ein Mitglied eines Ausschusses (§ 88) für ausgeschlossen oder bestehen Zweifel, ob die Voraussetzungen des Absatzes 1 gegeben sind, ist dies dem Vorsitzenden des Ausschusses mitzuteilen. Der Ausschuss entscheidet über den Ausschluss. Der Betroffene darf an dieser Entscheidung nicht mitwirken. Das ausgeschlossene Mitglied darf bei der weiteren Beratung und Beschlussfassung nicht zugegen sein.</P><P>(5) Angehörige im Sinne des Absatzes 1 Nr. 2 und 4 sind: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Verlobte,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Ehegatte,</LA></DD><DT>2a.</DT><DD Font="normal"><LA Size="normal">der Lebenspartner,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Verwandte und Verschwägerte gerader Linie,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Geschwister,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Kinder der Geschwister,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">Ehegatten der Geschwister und Geschwister der Ehegatten,</LA></DD><DT>6a.</DT><DD Font="normal"><LA Size="normal">Lebenspartner der Geschwister und Geschwister der Lebenspartner,</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">Geschwister der Eltern,</LA></DD><DT>8.</DT><DD Font="normal"><LA Size="normal">Personen, die durch ein auf längere Dauer angelegtes Pflegeverhältnis mit häuslicher Gemeinschaft wie Eltern und Kind miteinander verbunden sind (Pflegeeltern und Pflegekinder).</LA></DD></DL>Angehörige sind die in Satz 1 aufgeführten Personen auch dann, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">in den Fällen der Nummern 2, 3 und 6 die die Beziehung begründende Ehe nicht mehr besteht;</LA></DD><DT>1a.</DT><DD Font="normal"><LA Size="normal">in den Fällen der Nummern 2a, 3 und 6a die die Beziehung begründende Lebenspartnerschaft nicht mehr besteht;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">in den Fällen der Nummern 3 bis 7 die Verwandtschaft oder Schwägerschaft durch Annahme als Kind erloschen ist;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">im Falle der Nummer 8 die häusliche Gemeinschaft nicht mehr besteht, sofern die Personen weiterhin wie Eltern und Kind miteinander verbunden sind.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 20 Abs. 1 Satz 1**, Nr. 1, 2, 3, 4 and 6. Abs. 1 Satz 1 is the only operative rule modelled; the consequence (`darf ... nicht tätig werden`) is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `acts_for_authority` (trigger) | BOOL | `In einem Verwaltungsverfahren darf für eine Behörde nicht tätig werden` (scope of the rule) | `actsForAuthority` |
| `is_participant` | BOOL | `wer selbst Beteiligter ist;` (Nr. 1) | `isParticipant` |
| `is_relative_of_participant` | BOOL | `wer Angehöriger eines Beteiligten ist;` (Nr. 2) | `isRelativeOfParticipant` |
| `represents_participant` | BOOL | `wer einen Beteiligten kraft Gesetzes oder Vollmacht allgemein oder in diesem Verwaltungsverfahren vertritt;` (Nr. 3) | `representsParticipant` |
| `is_relative_of_representative` | BOOL | `wer Angehöriger einer Person ist, die einen Beteiligten in diesem Verfahren vertritt;` (Nr. 4) | `isRelativeOfRepresentative` |
| `prior_expert_or_other_activity` | BOOL | `wer außerhalb seiner amtlichen Eigenschaft in der Angelegenheit ein Gutachten abgegeben hat oder sonst tätig geworden ist.` (Nr. 6) | `priorExpertOrOtherActivity` |

No element is an integer: the slice states no amount, period or count for this rule.

Out of scope:
- Nr. 5 (Beschäftigung bei einem Beteiligten gegen Entgelt, Organtätigkeit). It is omitted to keep the cluster at six elements.
- Abs. 1 Satz 2 (`Dem Beteiligten steht gleich, ...`) and its exception for Berufs- oder Bevölkerungsgruppen. The statutory equivalence is not modelled.
- Abs. 2 (Ehrenamt exception), Abs. 3 (urgent measures in `Gefahr im Verzug`), Abs. 4 (Ausschuss procedure) and Abs. 5 (definition of Angehörige). The Angehörige status of Nr. 2 and Nr. 4 enters only as a Boolean input fact.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of the five modelled grounds (Nr. 1, 2, 3, 4 or 6) holds. The exclusion of Abs. 1 applies.
- **`Negated`:** the trigger holds and none of the modelled grounds holds.
- **`Silent`:** the trigger fails. The person does not act for an authority in an administrative procedure, so Abs. 1 is not engaged.

`holds` = `all` of the trigger and `any` of the five grounds.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS20`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same acting person with Nr. 1 present, `Holds`, versus with Nr. 1 absent and no other ground, `Negated`. Only `is_participant` differs.
- `holds_requires_trigger_and_ground`: `Holds` forces the trigger and at least one listed ground.
- `silent_requires_no_acting`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same six core fields: `seats/behoerde.json` (Behörde) and `seats/beteiligte_person.json` (betroffene Person). Each seat question covers every statutory alternative of the element it maps to.

`tests/mirror_cases.json` holds eleven cases: `Holds` (base vector and several grounds), `Negated`, `Silent` (no acting, and trigger absent with all grounds present), and one isolated flip per element from the `Holds` vector. Flipping the trigger gives `Silent`. Flipping Nr. 1 gives `Negated`. Flipping any other ground on gives `Holds`, because the grounds are alternatives and Nr. 1 remains present.

## Scope and limits

The verdict only states whether the trigger and the modelled grounds of Abs. 1 Satz 1 are met in the input facts. It does not model how the facts are established, the consequences of an exclusion under Abs. 3 or Abs. 4, or the procedure for deciding an exclusion.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
