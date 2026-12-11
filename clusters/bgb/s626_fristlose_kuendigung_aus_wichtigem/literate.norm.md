# BGB § 626 — Fristlose Kündigung aus wichtigem Grund

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 626, 945529, 946349, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Das Dienstverhältnis kann von jedem Vertragsteil aus wichtigem Grund ohne Einhaltung einer Kündigungsfrist gekündigt werden, wenn Tatsachen vorliegen, auf Grund derer dem Kündigenden unter Berücksichtigung aller Umstände des Einzelfalles und unter Abwägung der Interessen beider Vertragsteile die Fortsetzung des Dienstverhältnisses bis zum Ablauf der Kündigungsfrist oder bis zu der vereinbarten Beendigung des Dienstverhältnisses nicht zugemutet werden kann.</P><P>(2) Die Kündigung kann nur innerhalb von zwei Wochen erfolgen. Die Frist beginnt mit dem Zeitpunkt, in dem der Kündigungsberechtigte von den für die Kündigung maßgebenden Tatsachen Kenntnis erlangt. Der Kündigende muss dem anderen Teil auf Verlangen den Kündigungsgrund unverzüglich schriftlich mitteilen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 626 Abs. 1** (Kündigung aus wichtigem Grund). Abs. 2 (Frist von zwei Wochen, Fristbeginn mit Kenntnis, Pflicht zur schriftlichen Mitteilung auf Verlangen) is out of scope and is not modelled in this cluster.

Three conditions (elements) of Abs. 1. Each is a Boolean input. The consequence "ohne Einhaltung einer Kündigungsfrist gekündigt werden" is not an element; `Holds` already means that the consequence applies.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `tatsachen_vorliegen` | BOOL | "wenn Tatsachen vorliegen" | trigger (E1) |
| `kuendigender_vertragsteil` | BOOL | "von jedem Vertragsteil aus wichtigem Grund" | holds (E2) |
| `fortsetzung_unzumutbar` | BOOL | "unter Berücksichtigung aller Umstände des Einzelfalles und unter Abwägung der Interessen beider Vertragsteile die Fortsetzung des Dienstverhältnisses bis zum Ablauf der Kündigungsfrist oder bis zu der vereinbarten Beendigung des Dienstverhältnisses nicht zugemutet werden kann" | holds (E3) |

The slice states no number in Abs. 1, so the cluster has no integer element.

## Verdict rule

- **`Holds`:** E1, E2 and E3 all hold (`all`).
- **`Negated`:** E1 holds but E2 or E3 fails.
- **`Silent`:** E1 fails. No Tatsachen are present, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean`:
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: changing only E3 from false to true flips `Negated` to `Holds`.
- `holds_requires_all_elements` and `silent_requires_no_tatsachen` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/kuendigender.json` (terminating party) and `seats/gegenseite.json` (other party to the service relationship). `tests/mirror_cases.json` holds six fixtures covering Holds, Negated, Silent and the boundary at E3 and at E1.

## Scope limits

- Abs. 2 (two-week period, start of the period with knowledge, duty to state the reason in writing on request) is not modelled.
- The cluster does not decide whether facts exist (E1) or how the weighing in E3 comes out. The user supplies these Booleans.
- Only the Abs. 1 verdict is produced. No statement is made about the validity of a specific termination.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
