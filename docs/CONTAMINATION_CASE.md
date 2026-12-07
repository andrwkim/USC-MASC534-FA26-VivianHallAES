# Contamination investigation — version 4.0.0

## Goal and level sequence

The player must identify the unexpected contamination class on copper thin-film
contact VH–Cu–17, locate the supported defect, and defend the conclusion before
clocking out. The game is still an AES teaching investigation, not a random
chemical-name guessing game. The last two floors now focus on solving the case.

| Floor | AES learning role | Contribution to the final diagnosis |
|---|---|---|
| 7 | Core holes, Auger relaxation, energy conservation, branching | Explain how a usable elemental signal exists; read the unknown-case traveler |
| 6 | Escape, angle and information depth | Explain why the result emphasizes the surface rather than the full film bulk |
| 5 | Calibration, companion lines and spectral resolution | Establish which elements are supported and separate reference/beam-loss features |
| 4 | Spatial resolution, normalization and counting statistics | Preserve the locations where carbon response and Cu attenuation coincide; quantify coverage |
| 3 | Attenuation and inverse modeling | Estimate overlayer coverage/thickness and distinguish the tested morphologies |
| 2 | Matched controls, dose controls, uncertainty and withheld predictions | Determine whether a species is unexpectedly abundant; audit artifacts and alternative interpretations |
| 1 | Hypothesis comparison, diagnosis and targeted complementary methods | Select contamination class/location, supported confidence and a next confirmation plan |

All 21 physical sources remain. Floor 2 uses a matched-film control traveler beside
a closed holder, a dose-series/prediction folder and a printed evidence workbook.
Floor 1 uses a follow-up analysis board, marked-up diagnosis draft and final defect
handoff folder. Native source labels, sidebar labels, readable cards and notebook
provenance match the revised records. Four main acquisition/analysis computers remain.
Jump/sprint, captured mouse look, seven distinct bright layouts and paper models
are retained. The objective appears in the notebook as well as the opening case.

## What the player has to establish

1. Calibrated signal groups support observed elements; a single peak is insufficient.
2. Carbon-positive map regions coincide with substrate attenuation, and multiple
   settings support an overlayer model with explicitly limited assumptions.
3. The suspect first-scan carbon signal differs from a matched low-carbon reference,
   using combined standard uncertainty rather than an arbitrary color/guess rule.
4. The supplied short repeat series checks whether additional beam-induced growth
   is resolved over that series. It cannot exclude deposition during the first
   scan, other doses or every chamber contribution.
5. Oxygen is detected, but its difference from the reference is not resolved by the
   declared test. No unique oxide or oxygen absence follows. O depth/chemistry is
   not modeled; only the supplied Cu/C attenuation and response models are fitted.
6. The accepted diagnosis is a contamination class and modeled distribution.
   Exact molecule, source and unique electrical causation require further evidence.

The workup is required before the final report. A rejected answer never advances
progress. The final accepted report records the fit and controls in `state.diagnosis`
and the notebook/export, and the ending displays a human-readable evidence summary.
The front exit is still a separate clock-out action after scientific approval.

## Quantitative review and outcome — spoilers

| Comparison | Values / result | Defensible conclusion |
|---|---|---|
| Matched C excess | 0.6053−0.0400=0.5653; independent u=√(0.0100²+0.0100²)=0.0141421 | Excess exceeds the declared 3u threshold |
| Short dose-series change | 0.6120−0.6053=0.0067; same combined u | No extra growth resolved over this series; not proof of equivalence or absence of beam effects |
| Matched O difference | 0.240−0.230=0.010; u=√2×0.020≈0.0282843 | O is present; its excess is not resolved by this test; chemical identity unresolved |
| Initial overlayer model | f=0.70, t=2.40 nm ON covered regions | Nonuniform surface-overlayer reconstruction under the stated model |
| After treatment | f=0.20, t=1.20 nm; predicted C≈0.126424 agrees with rounded review value 0.1264 | Surface burden reduced, not eliminated |
| Electrical comparison | (80−250)−(242−245)=−167 Ω | Improvement relative to the untreated defective-pad control; no sole-cause proof |

**Supported diagnosis:** carbon-rich surface-residue contamination, distributed
as patches above the copper film within the tested geometry/transport model.
Such a surface defect can plausibly interfere with a contact, but the game does
not prove a unique electrical mechanism. It does not identify a particular polymer,
supplier, handling step, oxide phase, bulk alloy or crystallographic defect.

These are dimensionless matched line responses, not atomic fractions. C and O use
separate response normalizations. The carbon model predicts total normalized
carbon response; subtract the low-carbon reference only for the separate excess
question. The model thickness is contamination thickness on covered regions,
not the underlying copper-film thickness. EALs remain illustrative.

Do not confuse the references: the low-carbon film controls the unexpected C
signal; the untreated defective-pad control supplies 245→242 Ω; the separate
clean performance reference is near 40 Ω. The treated 80 Ω is an improvement,
not complete restoration to that reference.

Next steps use matched references and suitable high-resolution XPS to investigate
bonding states. Reference-supported molecular analysis such as ToF-SIMS may help
test a specific organic-residue hypothesis. Process/handling blanks and replicated
surface/electrical comparisons test source/causal hypotheses. These methods do not
automatically establish a unique molecule or provenance. TEM/diffraction remains
an option for a separate buried-geometry/crystallinity question. [R5,R10,R12,R13]

## Teaching scope retained

All five topic areas remain explicit on every floor. The original separate
uniform-film uncertainty and failed-uniform-model exercises remain in the
ungated scientific guide/report; they no longer occupy required final-floor
assessment fields. Floor 2 now tests uncertainty and limitations directly on
matched contamination/dose evidence. All required fields and answers on floors
7–3 are preserved. Independent mathematical checks from previous editions remain.

## Save behavior and upgrade

Version 4 writes `user://vivian_aes_contamination_v4_progress.json`. If that file
is absent and a recognized version-3 scope save exists, the game makes an in-memory
copy: completion, evidence, acquisitions, fit and other lesson progress on floors
7–3 are retained. Floors 2–1 reopen, their old approvals/records/hints are removed
from the copied current case, and the new control/diagnosis evidence must be read.
A player who finished the first five lessons resumes on floor 2. A partial
playthrough stays at its current unlocked lesson. The original version-3 save
is read only and remains untouched. A fresh user begins on floor 7.

No old completion can silently count as a new contamination diagnosis. Once a
version-4 save exists, it is loaded normally. Restart resets version 4 and does
not re-import the prior save on the next launch. Keep custom source edits in your
previous project folder separately.

## Scientific limitations and verification

Every specimen signal and control is synthetic. Comparison uncertainties are
supplied independent standard uncertainties; shared calibration/matching error
is neglected for the exercise. The 3u rule is a declared teaching decision rule,
not a calibrated general detection-limit or equivalence test. Control matching,
roughness, beam damage, drift and real backgrounds require further work.

`validation/diagnostic_checks.py` independently checks uncertainty by four
orthogonal ±u perturbations, the C/O/dose comparisons and consistency with rounded
Cu/C-model review values. `tests/test_diagnosis.gd` checks answer rejection,
workup prerequisites, final reporting and progress conversion. No experimental
validation or real contamination identification has been performed. R13 motivates
the beam-control question using primary electron-beam metrology research; the
case is not that paper's experimental dataset.
