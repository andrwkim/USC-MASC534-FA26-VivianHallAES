# Current case update 4.0.0

The same physical forms and all 21 sources are retained. Floor 2 now uses a matched-
film traveler, dose-series/prediction folder and contamination evidence workbook.
Floor 1 uses a follow-up board, diagnosis draft and final defect handoff folder.
Their current titles, locations and provenance are in `data/case.json`. See
[CONTAMINATION_CASE.md](CONTAMINATION_CASE.md) for the current goal and progress upgrade.
The description below documents the physical-prop design introduced in 2.1.0.

# Physical evidence and PhD research setting — v2.1.0

All seven floors now use three physical evidence sources. Four main computers remain
where acquisition or analysis belongs (floors 5, 4, 3 and 2). Main assessment surfaces
on floors 7, 6 and 1 are a transition whiteboard, worksheet desk and report folder.
The physical records are retained; scope-edition addenda supply the new scientific checkpoints described in SCOPE_MAP.md.

| Floor | Physical evidence 1 | Physical evidence 2 | Physical evidence 3 |
|---|---|---|---|
| 7 — graduate office / reading area | Highlighted AES handbook reading copy | Bound notebook with KLL sketch | Labeled closed sample holder and traveler |
| 6 — transport / calculation room | Collection-geometry whiteboard | Information-depth derivation notebook | Annotated transport paper and memo |
| 5 — spectral acquisition / review | Tabbed analyzer-calibration binder | Energy-resolution printout | Beam-series run-log clipboard |
| 4 — imaging / counting workspace | Probe-check clipboard and reference-target card | Indexed map printout | Counting and dose notebook |
| 3 — modeling / group discussion | Cross-referenced film-model notebook | Two-scan acquisition request sheet | Marked-up group-meeting figure |
| 2 — paired analysis / verification | Paired-region traveler and closed holder | Held-out prediction folder | Printed uncertainty and numerical-check workbook |
| 1 — office handoff / lobby | Facility-method comparison board | Red-pen manuscript draft | End-of-day research handoff folder |

## What changes in the room

The source desks contain editable native Godot models: bound covers and ruled pages,
page tabs, stacked reading copies, highlighter strokes and red markup, clipboard
clips, binder tabs, folders, whiteboard frames and markers, or closed holders with
specimen labels. The 21 evidence-station monitor/keyboard assemblies are removed,
not simply relabeled. World signs, sidebar names, interaction prompts and panels
refer to the same source. Office reading desks have books; laboratory dry-record
desks have no-food cards. All props fit the existing bench footprint; floor routes,
colliders and the seven different layouts remain unchanged.

Move near a station and press E, or use its sidebar route. Read/inspect the record;
an attributed transcription goes into the notebook while the physical original
remains in place. Closing the panel restores captured mouse look. The sample-holder
interaction reads its traveler; it does not open or manipulate a specimen.

## Research-record conventions

Each source gives its record ID/page, date, fictional author initials, location,
record type, source reference and a pointer into the actual bundled `data/case.json`.
Literature, supplied inputs, raw-count extracts, calculations, proposed acquisitions
and interpretations are labeled distinctly. The new context cross-references
prior measurements and marks assumptions and unresolved alternatives. A request
form is not treated as an acquired result; a reading copy is not specimen evidence.

These are original synthetic teaching reconstructions, not scans of real student
notebooks, authentic USC facility forms, or reproduced journal articles. MC, JL and
NP are fictional record authors. Published sources are cited; paper props carry
student paraphrases, not invented quotations attributed to the original authors.
The symbolic holder is opaque and closed. The game neither coats nor handles the
analyzed face. All formal instrument use still requires local facility training.

NCI guidance [R8] informs dated/cross-referenced notebook records and preserved
originals. Stanford's AES facility guidance [R9] informs solid, vacuum-compatible
samples and why adding a coating would interfere with surface analysis. These are
design references, not a claim about one mandatory record format in every lab.

The building is still fictional. Egress gates and moving between seven thematic
floors are narrative devices, not real research-building practice. Real egress is
never contingent on an analysis result. Props are stylized primitives, not
photorealistic models or a replica of USC Vivian Hall's architecture or instruments.

## Editing the retained physical objects

Source definitions: `data/case.json` → `artifacts`, `main_surfaces` and `lab_context`.
Geometry: `scenes/floors/Floor1.tscn` … `Floor7.tscn` →
`StationDesk1/2/3/EvidenceObject`. Those are native nodes visible in the Godot editor.
Main noncomputer surfaces are `StationDesk0/EvidenceObject`.
If moving a desk or station, update navigation metadata as described in USER_GUIDE.

See [REFERENCES.md](REFERENCES.md), [VERIFICATION.md](VERIFICATION.md) and the
unchanged scientific equations in [SCIENTIFIC_REPORT.md](SCIENTIFIC_REPORT.md).
