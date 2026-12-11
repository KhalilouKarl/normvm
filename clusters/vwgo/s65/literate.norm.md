# VwGO § 65 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 65, 89522, 91178, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Das Gericht kann, solange das Verfahren noch nicht rechtskräftig abgeschlossen oder in höherer Instanz anhängig ist, von Amts wegen oder auf Antrag andere, deren rechtliche Interessen durch die Entscheidung berührt werden, beiladen.</P><P>(2) Sind an dem streitigen Rechtsverhältnis Dritte derart beteiligt, daß die Entscheidung auch ihnen gegenüber nur einheitlich ergehen kann, so sind sie beizuladen (notwendige Beiladung).</P><P>(3) Kommt nach Absatz 2 die Beiladung von mehr als fünfzig Personen in Betracht, kann das Gericht durch Beschluß anordnen, daß nur solche Personen beigeladen werden, die dies innerhalb einer bestimmten Frist beantragen. Der Beschluß ist unanfechtbar. Er ist im Bundesanzeiger bekanntzumachen. Er muß außerdem in Tageszeitungen veröffentlicht werden, die in dem Bereich verbreitet sind, in dem sich die Entscheidung voraussichtlich auswirken wird. Die Bekanntmachung kann zusätzlich in einem von dem Gericht für Bekanntmachungen bestimmten Informations- und Kommunikationssystem erfolgen. Die Frist muß mindestens drei Monate seit Veröffentlichung im Bundesanzeiger betragen. In der Veröffentlichung in Tageszeitungen ist mitzuteilen, an welchem Tage die Frist abläuft. Für die Wiedereinsetzung in den vorigen Stand bei Versäumung der Frist gilt § 60 entsprechend. Das Gericht soll Personen, die von der Entscheidung erkennbar in besonderem Maße betroffen werden, auch ohne Antrag beiladen.</P><P>(4) Der Beiladungsbeschluß ist allen Beteiligten zuzustellen. Dabei sollen der Stand der Sache und der Grund der Beiladung angegeben werden. Die Beiladung ist unanfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 65 Abs. 3 Satz 1** (Beschränkung der Beiladung auf Antragsteller, wenn nach Absatz 2 die Beiladung von mehr als fünfzig Personen in Betracht kommt). Only the first sentence of Abs. 3 is modelled. Abs. 3 Satz 2 to 7 (Unanfechtbarkeit, Bekanntmachung, Frist, Wiedereinsetzung), and Abs. 1, 2 and 4, are out of scope.

Abs. 1 was considered first. Its conditions are only two Boolean facts (proceedings still open, interests affected), which cannot give six distinct test vectors, so it was not used.

| Element id | Kind | Words of the slice | Lean parameter |
|---|---|---|---|
| `joinder_para2_in_question` (trigger) | BOOL | `Kommt nach Absatz 2 die Beiladung ... in Betracht` | `joinderPara2InQuestion` |
| `persons_to_join` | ENUM (integer count, `min` 0, `max` 1000000) | `die Beiladung von mehr als fünfzig Personen` | `personsToJoin` |

The threshold `mehr als fünfzig` is the integer literal `50` with `gt` in `holds`, so the boundary sits between 50 and 51. The kind `ENUM` is the only integer kind of the protocol that is not a currency, rate or date; it carries the count here. No element is a period in months or years. The Frist (`mindestens drei Monate`) is not an input and is out of scope.

The consequence (`kann das Gericht durch Beschluß anordnen`, `nur solche Personen beigeladen werden`) is not an input element. `Holds` means that the conditions of Abs. 3 Satz 1 are met. The discretion expressed by `kann` is not modelled.

## Verdict rule

- **`Holds`:** `joinder_para2_in_question` holds and `persons_to_join > 50` (`holds` = `all` of the trigger and `gt(persons_to_join, 50)`).
- **`Negated`:** the trigger holds but the count is not above fifty. Example: `persons_to_join = 50`.
- **`Silent`:** the trigger fails. No joinder under Absatz 2 comes into consideration, so Abs. 3 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS65`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: 51 persons versus 50 persons with the trigger present; `Holds` versus `Negated`. Only `persons_to_join` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and a count above fifty.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same two core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Each seat asks the trigger question and the count question, and both cover every alternative of the trigger (the joinder under Absatz 2 with its uniform-decision condition).

`tests/mirror_cases.json` holds seven cases: `Holds` at 51 and 1000, `Negated` at 50 and 0, `Silent` with the trigger absent at 51, 50 and 0. The isolated flip of the trigger from the `Holds` vector gives `Silent` (C3). The isolated flip of the count from 51 to 50 gives `Negated` (C2).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 Satz 1 are met in the input facts. It does not model how the number of persons is determined, whether the joinder under Absatz 2 is in fact required, the court's discretion (`kann`), or the procedural steps after an order under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
