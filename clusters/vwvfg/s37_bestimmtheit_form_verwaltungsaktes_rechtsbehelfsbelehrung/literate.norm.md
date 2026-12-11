# VwVfG § 37 — Bestimmtheit und Form des Verwaltungsaktes; Rechtsbehelfsbelehrung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 37, 108565, 110853, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Ein Verwaltungsakt muss inhaltlich hinreichend bestimmt sein.</P><P>(2) Ein Verwaltungsakt kann schriftlich, elektronisch, mündlich oder in anderer Weise erlassen werden. Ein mündlicher Verwaltungsakt ist schriftlich oder elektronisch zu bestätigen, wenn hieran ein berechtigtes Interesse besteht und der Betroffene dies unverzüglich verlangt. Ein elektronischer Verwaltungsakt ist unter denselben Voraussetzungen schriftlich zu bestätigen; § 3a Absatz 2 und 3 findet insoweit keine Anwendung.</P><P>(3) Ein schriftlicher oder elektronischer Verwaltungsakt muss die erlassende Behörde erkennen lassen und die Unterschrift oder die Namenswiedergabe des Behördenleiters, seines Vertreters oder seines Beauftragten enthalten. Wird für einen Verwaltungsakt, für den durch Rechtsvorschrift die Schriftform angeordnet ist, die elektronische Form verwendet, muss auch das der Signatur zugrunde liegende qualifizierte Zertifikat oder ein zugehöriges qualifiziertes Attributzertifikat die erlassende Behörde erkennen lassen.</P><P>(4) Für einen Verwaltungsakt kann für die nach § 3a Absatz 2 erforderliche Signatur oder für das nach § 3a Absatz 3 Nummer 3 Buchstabe a erforderliche Siegel durch Rechtsvorschrift die dauerhafte Überprüfbarkeit vorgeschrieben werden.</P><P>(5) Bei einem schriftlichen Verwaltungsakt, der mit Hilfe automatischer Einrichtungen erlassen wird, können abweichend von Absatz 3 Unterschrift und Namenswiedergabe fehlen. Zur Inhaltsangabe können Schlüsselzeichen verwendet werden, wenn derjenige, für den der Verwaltungsakt bestimmt ist oder der von ihm betroffen wird, auf Grund der dazu gegebenen Erläuterungen den Inhalt des Verwaltungsaktes eindeutig erkennen kann.</P><P>(6) Einem schriftlichen oder elektronischen Verwaltungsakt, der der Anfechtung unterliegt, ist eine Erklärung beizufügen, durch die der Beteiligte über den Rechtsbehelf, der gegen den Verwaltungsakt gegeben ist, über die Behörde oder das Gericht, bei denen der Rechtsbehelf einzulegen ist, den Sitz und über die einzuhaltende Frist belehrt wird (Rechtsbehelfsbelehrung). Die Rechtsbehelfsbelehrung ist auch der schriftlichen oder elektronischen Bestätigung eines Verwaltungsaktes und der Bescheinigung nach § 42a Absatz 3 beizufügen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 37 Abs. 3 Satz 1** (schriftlicher oder elektronischer Verwaltungsakt: erlassende Behörde und Unterschrift oder Namenswiedergabe). The other subsections (Abs. 1, 2, 4, 5, 6) are out of scope for this cluster.

| Element id | Kind | Statutory words in the slice (Abs. 3 Satz 1) | Role |
|---|---|---|---|
| `written_or_electronic` | BOOL | "Ein schriftlicher oder elektronischer Verwaltungsakt" | trigger |
| `authority_identified` | BOOL | "muss die erlassende Behörde erkennen lassen" | holds |
| `signed_or_name_reproduced` | BOOL | "die Unterschrift oder die Namenswiedergabe des Behördenleiters, seines Vertreters oder seines Beauftragten enthalten" | holds |

No integer element: the slice states no number for this subsection.

## Verdict rule

- **Silent:** `written_or_electronic` is false. § 37 Abs. 3 is not engaged (for example an act under § 37 Abs. 2 Satz 1 in another form).
- **Holds:** `written_or_electronic` is true and both `authority_identified` and `signed_or_name_reproduced` are true.
- **Negated:** `written_or_electronic` is true and at least one of the two form elements is false.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves `silent_witness`, `negated_witness`, `holds_witness`, `boundary_witness` (2 of 3 versus 3 of 3 satisfied elements, differing only in `authority_identified`), and the structural lemmas `holds_requires_all_elements` and `silent_requires_no_written_act`.

`export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope limits

- § 37 Abs. 3 Satz 2 (qualified certificate or qualified attribute certificate for electronic acts subject to Schriftform) is not modelled as an element.
- § 37 Abs. 5 (automatically issued written acts, where signature and name reproduction may be absent) is a different subsection and is not modelled. It is out of scope here.
- Abs. 1, 2, 4 and 6 are out of scope.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
