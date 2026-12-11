# VwGO § 134 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 134, 186601, 188118, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Gegen das Urteil eines Verwaltungsgerichts (§ 49 Nr. 2) steht den Beteiligten die Revision unter Übergehung der Berufungsinstanz zu, wenn der Kläger und der Beklagte der Einlegung der Sprungrevision schriftlich zustimmen und wenn sie von dem Verwaltungsgericht im Urteil oder auf Antrag durch Beschluß zugelassen wird. Der Antrag ist innerhalb eines Monats nach Zustellung des vollständigen Urteils schriftlich zu stellen. Die Zustimmung zu der Einlegung der Sprungrevision ist dem Antrag oder, wenn die Revision im Urteil zugelassen ist, der Revisionsschrift beizufügen.</P><P>(2) Die Revision ist nur zuzulassen, wenn die Voraussetzungen des § 132 Abs. 2 Nr. 1 oder 2 vorliegen. Das Bundesverwaltungsgericht ist an die Zulassung gebunden. Die Ablehnung der Zulassung ist unanfechtbar.</P><P>(3) Lehnt das Verwaltungsgericht den Antrag auf Zulassung der Revision durch Beschluß ab, beginnt mit der Zustellung dieser Entscheidung der Lauf der Frist für den Antrag auf Zulassung der Berufung von neuem, sofern der Antrag in der gesetzlichen Frist und Form gestellt und die Zustimmungserklärung beigefügt war. Läßt das Verwaltungsgericht die Revision durch Beschluß zu, beginnt der Lauf der Revisionsfrist mit der Zustellung dieser Entscheidung.</P><P>(4) Die Revision kann nicht auf Mängel des Verfahrens gestützt werden.</P><P>(5) Die Einlegung der Revision und die Zustimmung gelten als Verzicht auf die Berufung, wenn das Verwaltungsgericht die Revision zugelassen hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 134 Abs. 1 Satz 1** (Sprungrevision gegen das Urteil eines Verwaltungsgerichts unter Übergehung der Berufungsinstanz). The conditions are taken from the words `Gegen das Urteil eines Verwaltungsgerichts (§ 49 Nr. 2) steht den Beteiligten die Revision unter Übergehung der Berufungsinstanz zu, wenn der Kläger und der Beklagte der Einlegung der Sprungrevision schriftlich zustimmen und wenn sie von dem Verwaltungsgericht im Urteil oder auf Antrag durch Beschluß zugelassen wird.` The consequence (`steht ... die Revision ... zu`) is not an input element.

Out of scope: Abs. 1 Satz 2 (`Der Antrag ist innerhalb eines Monats nach Zustellung des vollständigen Urteils schriftlich zu stellen.`), Abs. 1 Satz 3 (Beifügung der Zustimmung), Abs. 2 (Zulassungsvoraussetzungen des § 132 Abs. 2), Abs. 3 (Ablehnung und Fristlauf), Abs. 4 (Mängelrüge) and Abs. 5 (Verzicht auf die Berufung).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `gegen_vg_urteil` (trigger) | BOOL | `Gegen das Urteil eines Verwaltungsgerichts (§ 49 Nr. 2)` | `gegenVgUrteil` |
| `zustimmung_beider_schriftlich` | BOOL | `wenn der Kläger und der Beklagte der Einlegung der Sprungrevision schriftlich zustimmen` | `zustimmungBeiderSchriftlich` |
| `zulassung_durch_vg` | BOOL | `wenn sie von dem Verwaltungsgericht im Urteil oder auf Antrag durch Beschluß zugelassen wird` | `zulassungDurchVg` |

No element is an integer: the modelled sentence states no period or amount. The alternatives `im Urteil` and `auf Antrag durch Beschluß` are both covered by the single BOOL `zulassung_durch_vg`, and both seat questions ask about both alternatives.

## Verdict rule

- **`Holds`:** `gegen_vg_urteil`, `zustimmung_beider_schriftlich` and `zulassung_durch_vg` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the written consent or the admission is missing.
- **`Silent`:** the trigger fails. The judgment is not one of an administrative court, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS134`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same judgment with written consent of both parties, `Holds` when the admission is given, versus `Negated` when the admission is absent. Only `zulassung_durch_vg` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds six cases: `Holds` (all true), `Negated` (consent and admission missing), `Silent` (no judgment of an administrative court, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the consent flip and the admission flip give `Negated`).

## Scope and limits

The verdict only states whether the three conditions of Abs. 1 Satz 1 are met in the input facts. It does not model the one-month filing period, the attachment of the consent, the admission requirements of § 132 Abs. 2, or the effects of a refused admission under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
