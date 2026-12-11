# EStG § 42g — Lohnsteuer-Nachschau

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 42g, 944218, 946238, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Die Lohnsteuer-Nachschau dient der Sicherstellung einer ordnungsgemäßen Einbehaltung und Abführung der Lohnsteuer. <SUP class="Rec">2</SUP>Sie ist ein besonderes Verfahren zur zeitnahen Aufklärung steuererheblicher Sachverhalte.</P><P>(2) <SUP class="Rec">1</SUP>Eine Lohnsteuer-Nachschau findet während der üblichen Geschäfts- und Arbeitszeiten statt. <SUP class="Rec">2</SUP>Dazu können die mit der Nachschau Beauftragten ohne vorherige Ankündigung und außerhalb einer Lohnsteuer-Außenprüfung Grundstücke und Räume von Personen, die eine gewerbliche oder berufliche Tätigkeit ausüben, betreten. <SUP class="Rec">3</SUP>Wohnräume dürfen gegen den Willen des Inhabers nur zur Verhütung dringender Gefahren für die öffentliche Sicherheit und Ordnung betreten werden.</P><P>(3) <SUP class="Rec">1</SUP>Die von der Lohnsteuer-Nachschau betroffenen Personen haben dem mit der Nachschau Beauftragten auf Verlangen Lohn- und Gehaltsunterlagen, Aufzeichnungen, Bücher, Geschäftspapiere und andere Urkunden über die der Lohnsteuer-Nachschau unterliegenden Sachverhalte vorzulegen und Auskünfte zu erteilen, soweit dies zur Feststellung einer steuerlichen Erheblichkeit zweckdienlich ist. <SUP class="Rec">2</SUP>§ 42f Absatz 2 Satz 2 und 3 gilt sinngemäß.</P><P>(4) <SUP class="Rec">1</SUP>Wenn die bei der Lohnsteuer-Nachschau getroffenen Feststellungen hierzu Anlass geben, kann ohne vorherige Prüfungsanordnung (§ 196 der Abgabenordnung) zu einer Lohnsteuer-Außenprüfung nach § 42f übergegangen werden. <SUP class="Rec">2</SUP>Auf den Übergang zur Außenprüfung wird schriftlich hingewiesen.</P><P>(5) Werden anlässlich einer Lohnsteuer-Nachschau Verhältnisse festgestellt, die für die Festsetzung und Erhebung anderer Steuern erheblich sein können, so ist die Auswertung der Feststellungen insoweit zulässig, als ihre Kenntnis für die Besteuerung der in Absatz 2 genannten Personen oder anderer Personen von Bedeutung sein kann.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 42g Abs. 3 Satz 1** (Vorlage von Unterlagen und Erteilung von Auskünften auf Verlangen). The duty arises on demand and extends only to the extent that the production is expedient for determining tax relevance. The sentence states the duty as the consequence (`haben ... vorzulegen`); the duty itself is not an element.

Out of scope: Abs. 1 (purpose of the Nachschau, definitional), Abs. 2 (business hours, entry of premises and the Wohnraum restriction), Abs. 3 Satz 2 (cross-reference to § 42f Abs. 2 Satz 2 and 3), Abs. 4 (transition to a Außenprüfung), Abs. 5 (use of findings for other taxes). The `betroffene Personen` in Abs. 3 is presupposed and not an element.

| Element id | Kind | Words of the slice | Lean parameter |
|---|---|---|---|
| `on_demand_by_auditor` (trigger) | BOOL | `dem mit der Nachschau Beauftragten auf Verlangen` | `on_demand_by_auditor` |
| `requested_items_concern_nachschau_facts` | BOOL | `Lohn- und Gehaltsunterlagen, Aufzeichnungen, Bücher, Geschäftspapiere und andere Urkunden über die der Lohnsteuer-Nachschau unterliegenden Sachverhalte` and `Auskünfte zu erteilen` | `requested_items_concern_nachschau_facts` |
| `zweckdienlich_for_steuerliche_erheblichkeit` | BOOL | `soweit dies zur Feststellung einer steuerlichen Erheblichkeit zweckdienlich ist` | `zweckdienlich_for_steuerliche_erheblichkeit` |

No element is an integer: the slice states no amount, period or count for this subsection. The duty (`vorzulegen`, `zu erteilen`) is the consequence and is not an input element.

## Verdict rule

- **`Holds`:** the trigger holds (production was requested on demand), the requested items concern the facts subject to the Nachschau, and the production is expedient for determining tax relevance (`holds` = `all` of the three elements).
- **`Negated`:** a demand was made but at least one of the two scope conditions fails.
- **`Silent`:** no demand was made. Abs. 3 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS42g`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same demand with all conditions met, `Holds`, versus the same demand where the production is not expedient for determining tax relevance, `Negated`. Only `zweckdienlich_for_steuerliche_erheblichkeit` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_demand`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/finanzbehoerde.json` (the commissioned tax office) and `seats/betroffene_person.json` (the person affected by the Nachschau). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (two failures), `Silent` (no demand, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 Satz 1 are met in the input facts. It does not model how the facts are established, whether a demand is lawful in its form, or the consequences of non-compliance.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
