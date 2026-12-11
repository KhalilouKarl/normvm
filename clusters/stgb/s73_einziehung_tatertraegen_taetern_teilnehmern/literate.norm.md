# StGB § 73 — Einziehung von Taterträgen bei Tätern und Teilnehmern

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 73, 251372, 252072, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>(1) Hat der Täter oder Teilnehmer durch eine rechtswidrige Tat oder für sie etwas erlangt, so ordnet das Gericht dessen Einziehung an.</P><P>(2) Hat der Täter oder Teilnehmer Nutzungen aus dem Erlangten gezogen, so ordnet das Gericht auch deren Einziehung an.</P><P>(3) Das Gericht kann auch die Einziehung der Gegenstände anordnen, die der Täter oder Teilnehmer erworben hat <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">durch Veräußerung des Erlangten oder als Ersatz für dessen Zerstörung, Beschädigung oder Entziehung oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">auf Grund eines erlangten Rechts.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 73 Abs. 1** (the operative rule: a court orders the forfeiture of what the perpetrator or participant acquired through or for an unlawful act). Abs. 2 (Nutzungen aus dem Erlangten) and Abs. 3 (discretionary forfeiture of acquired objects, `kann`) are out of scope of this cluster.

| Element id | Kind | Statutory words (Abs. 1 slice) | Role |
|---|---|---|---|
| `acquired_something` | BOOL | "Hat ... etwas erlangt" | trigger (E1) |
| `by_unlawful_act` | BOOL | "durch eine rechtswidrige Tat oder für sie" | both alternatives, "durch" and "für sie", in one condition (E2) |
| `actor_perpetrator_or_participant` | BOOL | "der Täter oder Teilnehmer" | the acquiring person is perpetrator or participant (E3) |

The consequence in the slice ("so ordnet das Gericht dessen Einziehung an") is not an element. `holds` already means that the consequence applies.

## Verdict rule

- `trigger` = `acquired_something`. If false the verdict is **Silent** (§ 73 Abs. 1 is not engaged).
- `holds` = `all [acquired_something, by_unlawful_act, actor_perpetrator_or_participant]`. If true the verdict is **Holds**.
- Otherwise the verdict is **Negated**.

`export.lean` and `core.lean` implement this rule. `scripts/verify_tatbestand.py` checks the Rust kernel and the Lean export against each other on every Boolean vector.

## Witnesses

`core.lean`:
- `silent_witness`: nothing acquired, Silent.
- `negated_witness`: acquisition by the perpetrator without an unlawful-act link, Negated.
- `holds_witness`: acquisition through an unlawful act by the perpetrator, Holds.
- `boundary_witness`: flipping only `by_unlawful_act` from Holds to Negated (2 of 3 versus 3 of 3 conditions).
- `holds_requires_all_elements` and `silent_requires_no_acquisition` as general structural lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures: Holds, Negated and Silent base cases, plus one isolated flip per element from the Holds vector.

## Opposing seats

- `seats/staatsanwaltschaft.json` (applicant) and `seats/betroffene_person.json` (affected acquiring person) both map exactly the three element ids. The unlawful-act question covers both statutory alternatives ("durch" and "für sie").

## Scope and limits

- Only Abs. 1 is modelled. Abs. 2 (Nutzungen) and Abs. 3 (`kann`, discretionary forfeiture of acquired objects) are out of scope.
- The notions "Tat", "rechtswidrig", "Teilnehmer" and "erlangt" are taken as Boolean conditions. Their doctrinal content is not formalized here.
- No threshold or amount appears in Abs. 1, so no integer element is used.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
