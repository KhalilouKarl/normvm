# VwGO § 123 — Einstweilige Anordnung (Abs. 1 Satz 1) & Tatbestand (Formal Specification)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 123, 170018, 171244, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Auf Antrag kann das Gericht, auch schon vor Klageerhebung, eine einstweilige Anordnung in bezug auf den Streitgegenstand treffen, wenn die Gefahr besteht, daß durch eine Veränderung des bestehenden Zustands die Verwirklichung eines Rechts des Antragstellers vereitelt oder wesentlich erschwert werden könnte. Einstweilige Anordnungen sind auch zur Regelung eines vorläufigen Zustands in bezug auf ein streitiges Rechtsverhältnis zulässig, wenn diese Regelung, vor allem bei dauernden Rechtsverhältnissen, um wesentliche Nachteile abzuwenden oder drohende Gewalt zu verhindern oder aus anderen Gründen nötig erscheint.</P><P>(2) Für den Erlaß einstweiliger Anordnungen ist das Gericht der Hauptsache zuständig. Dies ist das Gericht des ersten Rechtszugs und, wenn die Hauptsache im Berufungsverfahren anhängig ist, das Berufungsgericht. § 80 Abs. 8 ist entsprechend anzuwenden.</P><P>(3) Für den Erlaß einstweiliger Anordnungen gelten §§ 920, 921, 923, 926, 928 bis 932, 938, 939, 941 und 945 der Zivilprozeßordnung entsprechend.</P><P>(4) Das Gericht entscheidet durch Beschluß.</P><P>(5) Die Vorschriften der Absätze 1 bis 3 gelten nicht für die Fälle der §§ 80 und 80a.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 123 Abs. 1 Satz 1** (Sicherungsanordnung: "Auf Antrag kann das Gericht … eine einstweilige Anordnung in bezug auf den Streitgegenstand treffen, wenn die Gefahr besteht …"). Out of scope and not modelled: Abs. 1 Satz 2 (Regelung eines vorläufigen Zustands), Abs. 2 (Zuständigkeit der Hauptsache), Abs. 3 (Verweis auf die Zivilprozeßordnung), Abs. 4 (Entscheidung durch Beschluß) and Abs. 5 (Ausnahme für §§ 80 und 80a).

| Element id | Kind | Statute words in the slice (Abs. 1 Satz 1) |
|---|---|---|
| `application_filed` (E1) | BOOL | "Auf Antrag" |
| `right_of_applicant` (E2) | BOOL | "die Verwirklichung eines Rechts des Antragstellers" |
| `threat_of_frustration` (E3) | BOOL | "wenn die Gefahr besteht, daß durch eine Veränderung des bestehenden Zustands die Verwirklichung eines Rechts des Antragstellers vereitelt oder wesentlich erschwert werden könnte" |
| `subject_matter_of_dispute` (E4) | BOOL | "eine einstweilige Anordnung in bezug auf den Streitgegenstand treffen" |

No element is numeric: the modelled sentence states no day, month, amount or count, so all four elements are BOOL. The consequence ("kann … treffen") is not an element; `Holds` means only that the modelled conditions are met.

## Verdict rule

- **Trigger:** `application_filed` (E1). When it is false the verdict is `Silent`.
- **Holds:** E1 to E4 all hold.
- **Negated:** E1 holds and at least one of E2 to E4 fails.

The verdict does not state whether the court grants an order. The discretion expressed by "kann" and the decision form in Abs. 4 are not elements of this model.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: E3 alone flips the verdict between `Negated` (no danger) and `Holds` (danger), with E1, E2 and E4 equal.
- `trigger_boundary`: E1 alone flips the verdict between `Silent` (no application) and `Negated` (application filed, E3 fails).
- `holds_requires_all_elements` and `silent_requires_no_application` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing Seats

Two seats project onto the same four core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). Both map `application_filed`, `right_of_applicant`, `threat_of_frustration` and `subject_matter_of_dispute` under distinct terminology. `tests/mirror_cases.json` holds seven fixtures covering `Holds`, `Negated` and `Silent`, and each element boundary (C2 to C5).

## Scope Limits

- Only Abs. 1 Satz 1 is modelled. Abs. 1 Satz 2, Abs. 2 to Abs. 5 and the cross-references in them are out of scope.
- The modelled elements are Boolean. The slice contains no numeric threshold, so no integer element or integer boundary is modelled.
- Doctrinal questions on the meaning of "Gefahr" or "Streitgegenstand" are not decided here; each is taken as a Boolean input.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
