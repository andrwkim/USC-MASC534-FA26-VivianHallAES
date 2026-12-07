# Ten-minute scientific walkthrough

The author will record the video and add its link to the README. This script
supplies a demonstration route and narration prompts. Rehearse the timing and
adapt the wording to the team's own explanation.

Use the ungated Scope & science workspaces to present the physics. A ten-minute
video can demonstrate representative parts of the longer investigation through
these workspaces. Explain how each result supports the contamination case.

## Recording sequence

| Time | Screen / action | Scientific point |
|---|---|---|
| 0:00–0:45 | README title, research question, then main game | Method, problem, case and synthetic inputs |
| 0:45–1:40 | Scope & science → Floor 7 | Vacancy sequence, KLL and total-state energy difference |
| 1:40–2:40 | Floor 6 parameter lab, angle 0 then 60 degrees | Path length, loss-free survival and integrated information depth |
| 2:40–3:35 | F2 calibration tool, then spectrum discussion | Energy correction and an excluded calibration check |
| 3:35–4:35 | Floor 4 parameter lab and background-mode selector | Counting precision and the cost of measuring background |
| 4:35–6:15 | Quantitative checks & worked example | Patchy/uniform models, independent coverage and angular discrimination |
| 6:15–7:30 | F2 two-angle fit and matched-control table | Post-treatment reconstruction, uncertainty and bounded conclusions |
| 7:30–8:20 | Run tools/run_validation.py, then show result table | Independent mathematics and its validation domain |
| 8:20–9:20 | README discussion and floor 1 method comparison | Important failure modes and competing techniques |
| 9:20–10:00 | Final interpretation, repository and credits | Supported diagnosis, reproducibility, contributions and AI roles |

## 0:00–0:45 — Introduce the method and problem

Show the title and research question. Introduce the actual team members.

Suggested narration

“This project uses Auger electron spectroscopy to investigate surface contamination
on a copper contact. We ask what the calibrated signals and their angle dependence
tell us about residue coverage and thickness. The escape game connects seven
floors to one case. Here I will use its scientific workspaces to demonstrate the
models. All specimen measurements are synthetic teaching data, so the results
demonstrate quantitative interpretation within specified assumptions.”

## 0:45–1:40 — Explain signal generation

Open the floor 7 workspace. Use initial energy 1000 eV, final energy 80 eV and
radiative probability 0.40. Change the primary beam from 3000 to 3500 eV.

Suggested narration

“The primary beam creates a core vacancy. An electron fills it, and relaxation
can eject another electron. KLL labels the initial K vacancy and two participating
L electrons. For the toy atom, both whole-state energies use one reference.
Conservation of energy gives 1000 minus 80, or 920 eV. Raising an already sufficient
beam energy leaves that energy difference unchanged. The simplified branching
model gives an Auger probability of 0.60. Real elements require appropriate
final-state and energy-reference treatment.”

## 1:40–2:40 — Derive surface sensitivity

Open floor 6. Enter IMFP 1.60 nm and depth 3.20 nm. Change the angle from 0 to
60 degrees from the surface normal.

Suggested narration

“A straight path from depth z has length z divided by cosine theta. Integrating
the loss equation dP/ds equals minus P over lambda gives exponential survival.
At normal emission the probability is about 0.135. At 60 degrees the path doubles
and the probability falls to about 0.018. Integrating contributions over depth
gives a separate information-depth result. The depth containing 95% of the signal
falls from 4.79 to 2.40 nanometers. This explains the increased surface weighting.
Elastic scattering and rough local geometry can change the approximation.”

## 2:40–3:35 — Check the energy scale

In F2 use the calibration tool with true/displayed pairs 500/512 and 1500/1524 eV.
Keep full precision. Show the independent check at true 1000 eV, displayed
1018.4 eV.

Suggested narration

“The analyzer export has a gain and an offset. The two standards give gain 1.012
and offset 6 eV. To correct a feature, subtract the offset and divide by the gain.
The unused standard is 0.40 eV above prediction, inside this exercise's
half-electronvolt tolerance. Feature groups and companions are compared on that
corrected scale. The case's reference markers are synthetic. A real assignment
needs measured references and suitable line-shape analysis. A moving beam-loss
feature is distinguished by comparing both primary energies.”

## 3:35–4:35 — Quantify a performance tradeoff

Open floor 4. Use net signal 20 counts/s, background 80 counts/s and dwell 1 s.
Switch between the background protocols.

Suggested narration

“Counting statistics set the precision available at a given exposure. With known
expected background, the total-count variance is signal plus background. The
one-second SNR is 2, so SNR 5 requires 6.25 seconds. Measuring background
independently adds another background variance. Equal-dwell subtraction needs
11.25 seconds in each scan. Longer acquisitions can introduce damage and drift.
The separate stripe check also tests whether the probe resolves the feature.
Neither an SNR target nor one stripe response provides a universal instrument
performance limit.”

## 4:35–6:15 — Reconstruct and discriminate surface models

Open Quantitative checks & worked example. Show the comparison plot and table.
The patchy model has coverage 0.70 and thickness 2.40 nm, with EAL 1.60 nm.

Suggested narration

“The core inference adds the responses of two surface regions. Uncovered copper
contributes one minus f, and covered copper contributes f times its attenuated
signal. The map constrains f using covered area over total area. Its unequal tiles
give 14 over 20, or 0.70. This constrains coverage independently of the attenuation
fit.

“The patchy model gives a normal signal ratio of about 0.45619. A uniform film
1.25575 nanometers thick fits that same reading. We therefore need another
measurement to test the models. At 60 degrees the patchy prediction is about
0.33485. The baseline-fitted uniform prediction is about 0.20811. That difference
of 12.67 percentage points separates the two tested hypotheses.

“The uncovered copper contribution explains why the patchy surface retains more
signal at the high angle. Agreement with the map and several readings supports
this reconstruction under the EAL and geometry assumptions. Other untested
morphologies and residue molecules can remain possible.”

## 6:15–7:30 — Audit post-treatment evidence

Use the F2 two-angle fit with R0 0.8944733, R60 0.8446260 and EAL 1.60 nm.
Show examples/matched_controls.csv or the floor 2 evidence table.

Suggested narration

“The two post-treatment angles recover coverage about 0.20 and patch thickness
about 1.20 nanometers. Withheld signals then check whether that same fitted
surface predicts another measurement.

“The matched carbon excess is 0.6053 minus 0.0400. Combining the two independent
standard uncertainties in quadrature gives about 0.01414. The excess is above the
declared three-uncertainty threshold. The short-repeat carbon change and oxygen
difference remain below their thresholds. This limits claims about growth during
that repeat series and unexpected oxygen. It does not establish molecular identity.

“The control-adjusted resistance change is minus 167 ohms. Surface and electrical
improvement occur together, while their causal relationship still needs
replicated treatment and sham controls.”

## 7:30–8:20 — Demonstrate mathematical verification

Run py tools/run_validation.py from the repository root on Windows, or
python tools/run_validation.py elsewhere. Show the summary and units.

Suggested narration

“These programs check the mathematics independently of the Godot implementation.
They use numerical integration, probability sums, finite differences and explicit
area averaging. All 23 comparisons meet their stated tolerances. The native
science tests compare the application with these reference values. This checks
implementation consistency for the supplied models. Experimental validation
would additionally require real standards, suitable transport data and
independently characterized specimens.”

## 8:20–9:20 — Discuss limitations and competing techniques

Show README Section V and the floor 1 method comparison.

Suggested narration

“The most important assumptions are the effective transport lengths, planar
geometry, comparable response normalization and limited mixing between patches.
Roughness, charging, matrix changes or damage can undermine the fit. Poisson
counting excludes some instrumental and systematic effects.

“AES supplies local surface elemental evidence. XPS can add bonding-state
information over a suitable region. SEM-EDS relates larger features to elemental
content over a larger sampling volume. Cross-sectional TEM and diffraction can
test buried geometry and crystallinity, with preparation and sampling costs.
Reference-supported ToF-SIMS can help investigate molecular fragments. The
measurement plan depends on the question and specimen.”

## 9:20–10:00 — State the supported result and finish

Show the final interpretation and repository. Add actual contributions and the
video link in the README before submission.

Suggested narration

“The combined synthetic evidence supports carbon-rich residue in patches above
the copper film. It estimates coverage and thickness within the tested model.
Exact molecule, process source and the electrical causal mechanism remain open.
The repository includes the source, sample inputs, equations, assumptions,
references and reproducible checks. AI assisted with development and drafting.
The submitting team is responsible for verifying and explaining the science.”

## Author recording checklist

- [ ] Replace narration as needed with the team's own explanation.
- [ ] Add the actual team roster and contribution statements.
- [ ] Rehearse to ten minutes with plots, values and units readable.
- [ ] Verify every scientific statement the team presents.
- [ ] Record and upload the walkthrough.
- [ ] Add the accessible video link to the README.
