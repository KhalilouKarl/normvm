# StPO § 349 — Entscheidung ohne Hauptverhandlung durch Beschluss

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stpo, § 349, 749256, 750248, c2ee21be59fb0cabc9570e8f5577fa1a105acce6b59e7689a4bb5e324ea393f9) -->
```xml-slice
<Content><P>(1) Erachtet das Revisionsgericht die Vorschriften über die Einlegung der Revision oder die über die Anbringung der Revisionsanträge nicht für beobachtet, so kann es das Rechtsmittel durch Beschluß als unzulässig verwerfen.</P><P>(2) Das Revisionsgericht kann auf einen Antrag der Staatsanwaltschaft, der zu begründen ist, auch dann durch Beschluß entscheiden, wenn es die Revision einstimmig für offensichtlich unbegründet erachtet.</P><P>(3) Die Staatsanwaltschaft teilt den Antrag nach Absatz 2 mit den Gründen dem Beschwerdeführer mit. Der Beschwerdeführer kann binnen zwei Wochen eine schriftliche Gegenerklärung beim Revisionsgericht einreichen.</P><P>(4) Erachtet das Revisionsgericht die zugunsten des Angeklagten eingelegte Revision einstimmig für begründet, so kann es das angefochtene Urteil durch Beschluß aufheben.</P><P>(5) Wendet das Revisionsgericht Absatz 1, 2 oder 4 nicht an, so entscheidet es über das Rechtsmittel durch Urteil.</P></Content>
```

## Modelled subsection

Modelled: **§ 349 Abs. 2** (Entscheidung durch Beschluss des Revisionsgerichts auf Antrag der Staatsanwaltschaft, wenn die Revision einstimmig für offensichtlich unbegründet erachtet wird). Out of scope: Abs. 1 (Verwerfung als unzulässig), Abs. 3 (Mitteilung des Antrags und Gegenerklärung), Abs. 4 (Aufhebung durch Beschluss zugunsten des Angeklagten) and Abs. 5 (Verweis auf Urteil).

## Tatbestand → elements

The rule has four conditions. The consequence (Entscheidung durch Beschluss) is not an input; `Holds` means the consequence applies.

| Element id | Kind | Statutory words (verbatim slice, Abs. 2) | Role |
|---|---|---|---|
| `antrag_staatsanwaltschaft` | BOOL | "auf einen Antrag der Staatsanwaltschaft" | trigger |
| `antrag_begruendet` | BOOL | "der zu begründen ist" | condition |
| `einstimmig_erachtet` | BOOL | "die Revision einstimmig" | condition |
| `offensichtlich_unbegruendet` | BOOL | "für offensichtlich unbegründet erachtet" | condition |

All four are BOOL. The slice states no number for Abs. 2, so no integer element is used.

## Verdict rule

- `trigger` = `antrag_staatsanwaltschaft`. When it is false the verdict is `Silent`.
- `holds` = `all` four elements. When the trigger is true and all four hold the verdict is `Holds`.
- Otherwise the verdict is `Negated`.

The same rule is written in `core.lean` (`section349Verdict`) and in `export.lean` (`evalVerdict`).

## Witnesses

`core.lean` (namespace `NormVM.Clusters.StpoS349`):
- `silent_witness`: no application, `Silent`.
- `negated_witness`: application present, court not unanimous (3 of 4 conditions), `Negated`.
- `holds_witness`: all four conditions, `Holds`.
- `boundary_witness`: 3 of 4 conditions (`Negated`) versus 4 of 4 conditions (`Holds`); restoring `einstimmig_erachtet` raises the count by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_antrag` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures: the all-true vector, the all-false vector, one isolated flip per element from the Holds vector (trigger flip gives `Silent`, each other flip gives `Negated`), and one vector with two failing conditions.

## Opposing seats

- `seats/staatsanwaltschaft.json` (applicant): the four elements under the applicant's perspective.
- `seats/beschwerdefuehrer.json` (appellant): the same four elements, phrased for the party that filed the appeal.

Both seats map exactly the four core fields.

## Scope limits

- Only § 349 Abs. 2 is modelled. The consequence (decision by order) and the procedure in Abs. 3 are not modelled.
- Whether the court reaches a unanimous view and whether the appeal is obviously unfounded are judgement calls of the court. This cluster takes both as Boolean inputs and does not decide them.
- The procedural requirement that the application be "zu begründen" is taken as one Boolean input; its content is not tested.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
