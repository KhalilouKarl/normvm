# AktG § 47 — Verantwortlichkeit anderer Personen neben den Gründern

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 47, 88982, 90315, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>Neben den Gründern und den Personen, für deren Rechnung die Gründer Aktien übernommen haben, ist als Gesamtschuldner der Gesellschaft zum Schadenersatz verpflichtet, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wer bei Empfang einer Vergütung, die entgegen den Vorschriften nicht in den Gründungsaufwand aufgenommen ist, wußte oder nach den Umständen annehmen mußte, daß die Verheimlichung beabsichtigt oder erfolgt war, oder wer zur Verheimlichung wissentlich mitgewirkt hat;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">wer im Fall einer vorsätzlichen oder grobfahrlässigen Schädigung der Gesellschaft durch Einlagen oder Sachübernahmen an der Schädigung wissentlich mitgewirkt hat;</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">wer vor Eintragung der Gesellschaft in das Handelsregister oder in den ersten zwei Jahren nach der Eintragung die Aktien öffentlich ankündigt, um sie in den Verkehr einzuführen, wenn er die Unrichtigkeit oder Unvollständigkeit der Angaben, die zum Zwecke der Gründung der Gesellschaft gemacht worden sind (§ 46 Abs. 1), oder die Schädigung der Gesellschaft durch Einlagen oder Sachübernahmen kannte oder bei Anwendung der Sorgfalt eines ordentlichen Geschäftsmanns kennen mußte.</LA></DD> </DL></P></Content>
```

## Tatbestand → elements

Modelled alternative: **§ 47 Satz 1 Nr. 2** (the person who knowingly participated in an intentional or grossly negligent damage to the company caused by contributions or asset transfers). The introductory clause (`Neben den Gründern und den Personen, für deren Rechnung die Gründer Aktien übernommen haben`) defines the persons to whom the norm is addressed and is modelled as the trigger. The consequence (`ist ... zum Schadenersatz verpflichtet`, `als Gesamtschuldner`) is not an input element; `Holds` means that the consequence applies.

Out of scope: Nr. 1 (receipt of remuneration not entered in the Gründungsaufwand, with knowledge of concealment or knowing participation in concealment) and Nr. 3 (public announcement of shares before registration or within the first two years after registration, with knowledge of inaccuracy or damage). The slice states no amount, count or number of days for Nr. 2, so no integer element is used. The two years in Nr. 3 are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `beyond_founders_scope` (trigger) | BOOL | `Neben den Gründern und den Personen, für deren Rechnung die Gründer Aktien übernommen haben` | `beyondFoundersScope` |
| `damage_intentional_or_gross_negligence` | BOOL | `im Fall einer vorsätzlichen oder grobfahrlässigen Schädigung der Gesellschaft` | `damageIntentionalOrGrossNegligence` |
| `damage_via_contributions_or_asset_transfers` | BOOL | `durch Einlagen oder Sachübernahmen` | `damageViaContributionsOrAssetTransfers` |
| `knowingly_participated_in_damage` | BOOL | `an der Schädigung wissentlich mitgewirkt hat` | `knowinglyParticipatedInDamage` |

## Verdict rule

- **`Holds`:** the trigger holds and all three Nr. 2 conditions hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one Nr. 2 condition fails.
- **`Silent`:** the trigger fails. The person is a founder or a person for whose account the founders took shares, so the norm is not engaged in this model.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS47`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with all conditions met, `Holds`, versus the same facts with `knowingly_participated_in_damage` false, `Negated`. Only that element differs.
- `holds_requires_all_elements`: `Holds` forces every element to hold.
- `silent_requires_outside_scope`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/party_a.json` (Gesellschaft) and `seats/party_b.json` (in Anspruch genommene Person). `tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (several conditions failing), `Silent` (outside the trigger, all false), `Negated` with all conditions false inside the trigger, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other three flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Nr. 2 are met in the input facts. It does not model how the facts (intent, gross negligence, knowledge, contributions or asset transfers) are established, the amount of damage, the joint and several liability between the persons, or Nr. 1 and Nr. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
