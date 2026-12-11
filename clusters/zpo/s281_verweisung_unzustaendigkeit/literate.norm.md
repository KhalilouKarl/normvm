# ZPO § 281 — Verweisung bei Unzuständigkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 281, 416515, 417596, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Ist auf Grund der Vorschriften über die örtliche oder sachliche Zuständigkeit der Gerichte die Unzuständigkeit des Gerichts auszusprechen, so hat das angegangene Gericht, sofern das zuständige Gericht bestimmt werden kann, auf Antrag des Klägers durch Beschluss sich für unzuständig zu erklären und den Rechtsstreit an das zuständige Gericht zu verweisen. Sind mehrere Gerichte zuständig, so erfolgt die Verweisung an das vom Kläger gewählte Gericht.</P><P>(2) Anträge und Erklärungen zur Zuständigkeit des Gerichts können vor dem Urkundsbeamten der Geschäftsstelle abgegeben werden. Der Beschluss ist unanfechtbar. Der Rechtsstreit wird bei dem im Beschluss bezeichneten Gericht mit Eingang der Akten anhängig. Der Beschluss ist für dieses Gericht bindend.</P><P>(3) Die im Verfahren vor dem angegangenen Gericht erwachsenen Kosten werden als Teil der Kosten behandelt, die bei dem im Beschluss bezeichneten Gericht erwachsen. Dem Kläger sind die entstandenen Mehrkosten auch dann aufzuerlegen, wenn er in der Hauptsache obsiegt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 281 Abs. 1 Satz 1** (Verweisung des Rechtsstreits an das zuständige Gericht durch Beschluss). The sentence states the conditions and the consequence. The consequence (`sich für unzuständig zu erklären und den Rechtsstreit an das zuständige Gericht zu verweisen`) is not an input element; `Holds` means that the conditions of Satz 1 are met.

Out of scope: Abs. 1 Satz 2 (choice of court by the plaintiff where several courts are competent), Abs. 2 (applications before the Urkundsbeamten, unappealability, binding effect and the time of pendency) and Abs. 3 (allocation of costs).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `unzustaendigkeit_auszusprechen` (trigger) | BOOL | `Ist auf Grund der Vorschriften über die örtliche oder sachliche Zuständigkeit der Gerichte die Unzuständigkeit des Gerichts auszusprechen` | `unzustaendigkeitAuszusprechen` |
| `zustaendiges_gericht_bestimmbar` | BOOL | `sofern das zuständige Gericht bestimmt werden kann` | `zustaendigesGerichtBestimmbar` |
| `auf_antrag_des_klaegers` | BOOL | `auf Antrag des Klägers` | `aufAntragDesKlaegers` |

No element is an integer: the slice states no amount, period or count for this sentence. The trigger covers both alternatives of the jurisdiction rules named in the slice (`örtliche oder sachliche Zuständigkeit`) as a single Boolean fact.

## Verdict rule

- **`Holds`:** the trigger holds, `zustaendiges_gericht_bestimmbar` holds and `auf_antrag_des_klaegers` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the competent court cannot be determined or the referral is not made on the plaintiff's application.
- **`Silent`:** the trigger fails. Lack of jurisdiction is not to be declared, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS281`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same proceeding with all conditions met, `Holds`, versus the same proceeding without the plaintiff's application, `Negated`. Only `auf_antrag_des_klaegers` differs.
- `holds_requires_all_elements`: `Holds` forces each of the three conditions.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds seven cases: `Holds`, `Silent` (trigger absent), `Negated` (court not determinable), `Negated` (no application), `Negated` (multiple failures), `Silent` (all false) and `Silent` (trigger absent with the application present). Each element is flipped once from the `Holds` vector: the trigger flip gives `Silent`, the other two give `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the jurisdiction rules are applied, which court is competent, the choice among several competent courts, or the binding effect and costs of the referral decision.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
