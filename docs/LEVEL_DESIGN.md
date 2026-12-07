# Current level goal — contamination case 4.0.0

Floors 7–3 retain the AES foundations below. The final two now focus on contamination:
floor 2 audits controls, dose, uncertainty and held-out predictions; floor 1 requires
a supported contamination-class/location diagnosis and targeted next tests. The
current map is [CONTAMINATION_CASE.md](CONTAMINATION_CASE.md). The earlier design
summary below describes the foundation retained by this update.

# Level redesign

The narrative question is: **What changed on copper contact VH-Cu-17, how well can
AES establish the change, and what further evidence would be needed?**

| Floor | Evidence and player action | Scientific learning / connection |
|---|---|---|
| 7 — Emission physics | Vacancy diagram, toy total-state energies, branching record; identify KLL and calculate electron energy | Explain how the signal exists before interpreting it. The toy atom is explicitly separate from the real-element case. |
| 6 — Escape physics | Supplied IMFP, angle convention and depth distribution; calculate survival and D95 | Explain why AES sees a near-surface region and why angle matters. Distinguish fixed-depth survival from cumulative information depth. |
| 5 — Spectral lab | Two calibration standards, two beam settings, line companions and widths; calibrate and identify C/O/Cu | Establish which features carry chemical information and which move with the beam. Quantify declared energy-resolution limits. |
| 4 — Mapping suite | Stripe standard, raw tile counts/exposures/areas and counting rates; choose usable probe, map coverage and calculate dwell | Determine the spatial scale and statistical cost of the information. Coverage constrains the next floor's inverse problem. |
| 3 — Modeling room | Baseline ratio, map coverage and two selectable follow-ups; derive attenuation, compare hypotheses and test limits | Show why a single ratio cannot determine morphology. Return a model supported by complementary angular/channel data. |
| 2 — Validation bay | Post-change angular ratios, withheld channel, electrical controls and separate uncertainty benchmark | Predict data not used in fitting; distinguish implementation verification from physical validation and causation. |
| 1 — Scientific defense | Transferred pre/post predictions, claims and three instrument tasks | Defend an appropriately limited surface interpretation and select complementary methods before clocking out. |

Every gate requires its three evidence records and a consistent numerical/conceptual
analysis. Progressive hints explain calculations. The PI challenge allows 120 minutes
of active investigation time across all seven floors. Open Science labs let users vary parameters without changing the
case or earning progression. Assessment requires applying the model to the fixed
case, not merely copying a changed explorer output.

Retained: seven distinct bright native 3D layouts, crosshair capture, readable cards,
notebook, automatic walking, autosave and export. Changed: scientific prompts,
evidence, answer rules, plots, new parameter labs and separate science save slot.


Version 3.0.0 adds explicit scope coverage and required checkpoints. The current
map and save-slot behavior are documented in [SCOPE_MAP.md](SCOPE_MAP.md). Physical
research records are retained on every floor.
