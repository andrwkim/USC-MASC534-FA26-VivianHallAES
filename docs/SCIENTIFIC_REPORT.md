# Vivian Hall After Hours: quantitative AES reasoning through a seven-floor investigation

**USC MASC 534 — Fall 2026**  
**Course-aligned edition v4.10.0**  
**Identified member:** Andrew Kim (@andrwkim). The author will complete the team roster and individual contributions.  
**Repository:** https://github.com/andrwkim/USC-MASC534-FA26-VivianHallAES  
**Walkthrough video:** Author will add the recording and link. The final commit identifier is captured after the last push.

**Current objective:** identify the contamination class and surface defect on copper
film VH–Cu–17. The first five AES lessons are retained. Floors 2–1 now solve a matched-
control/dose/uncertainty workup and defend a contamination diagnosis. See
[CONTAMINATION_CASE.md](CONTAMINATION_CASE.md) for complete data, outcome and upgrade.

## Abstract

This interactive Godot application teaches quantitative interpretation of Auger
electron spectroscopy (AES) through one synthetic copper-contact investigation.
Seven floors connect core-hole relaxation, electron escape, energy calibration
and broadening, spatial response and counting statistics, film reconstruction,
uncertainty, and competing-technique selection. Users manipulate model parameters,
compare predictions and measurements, and defend conclusions before descending.
An ungated Science desk exposes the parameter labs without requiring gameplay.
The central models are exponential signal survival, Gaussian response convolution,
Poisson counting uncertainty and area-averaged overlayer attenuation. Mathematical
verification uses independent numerical integration, probability sums and finite
differences. No experimental spectrum or material-specific EAL dataset is claimed
as fitted. The application is a constrained educational model, not a certified
analysis package or a verified map of Vivian Hall.

## I. Introduction and physical background

### A. Scientific problem and contemporary context

The tracked fictional specimen VH–Cu–17 is a copper contact whose resistance
increased after storage. The investigation asks whether surface analysis supports
a change in a carbon-containing overlayer, and how confidently surface and
electrical observations can be connected. The 250 Ω symptom is motivation, not a
chemical identification. The synthetic follow-up uses the same tracked region
and matched references.

Modern AES is valuable when elemental surface information must be associated with
small features. A recent primary conference contribution and author application account demonstrate multimodal
AES/EDS/FIB investigations and reports a 20 kV, 5 nA solder-map example [R7,R15]. This
motivates the comparison floor; those figures and data are not reproduced or
fitted here. Manufacturer documentation provides examples of <8 nm AES and <10 µm
lab-XPS capabilities [R5]. The game's 8 nm and 10 µm values are transparent scenario
constraints, not universal limits or specifications for every acquisition.

### B. Auger generation and energy references — floor 7

A primary electron can create a core vacancy. Relaxation can transfer energy to a
second electron, which escapes, rather than emitting a photon [R1]. KLL denotes
an initial K vacancy, filling from L, and emission from L; two L vacancies remain.
The exercise uses a separate **toy atom T**, not copper KLL. Its supplied total
initial/final state energies share one reference, including a free electron at
rest in vacuum in the final-state definition. Neglecting recoil,

$$E_K=E_i-E_f. \tag{1}$$

At Ei=1000 eV and Ef=80 eV, EK=920 eV. This is not a prescription to subtract three
neutral-atom orbital energies. Real assignments require appropriate final-state,
relaxation and energy-reference treatment; do not subtract a work function again
from already vacuum-referenced toy state energies. The separate synthetic
ionization threshold is 1000 eV. Being at threshold does not imply useful yield.
For the same states, changing primary energy above threshold leaves the
characteristic energy approximately fixed, though intensity and damage can change.
The two-channel example has radiative probability 0.40 and Auger probability 0.60;
these are illustrative, not an atomic-number-dependent yield model.

### C. Surface sensitivity and information depth — floor 6

In the straight-line model, the path from depth z at angle θ **from the surface
normal** is z/cosθ. If loss-free survival obeys dP/ds=−P/λ, then

$$P(z,\theta)=\exp[-z/(\lambda\cos\theta)]. \tag{2}$$

Here λ is an electron inelastic mean free path (IMFP), with depth and λ in nm.
For uniform generation per unit depth and a narrow angular acceptance, normalize
this exponential by its integral λ cosθ. Its cumulative detected contribution is
F(D)=1−exp[−D/(λ cosθ)]. Therefore,

$$D_{95}=-\lambda\cos\theta\ln(0.05). \tag{3}$$

For λ=1.60 nm, the normal-emission D95 is 4.79317 nm; at 60° it is 2.39659 nm.
At z=3.20 nm the corresponding survival probabilities are 0.135335 and 0.0183156.
The mean depth λ cosθ and 95% information depth are different quantities. Elastic
scattering and instrumental configuration distinguish an IMFP from an effective
attenuation length (EAL) or mean escape depth [R2,R3]. This floor deliberately
ignores elastic scattering; the floor-3 EAL cannot automatically be replaced by λ.

### D. Energy position and energy resolution — floor 5

A two-point affine correction models a synthetic analyzer export:

$$E_{display}=gE_{true}+b. \tag{4}$$

Training values 500→512 eV and 1500→1524 eV give g=1.012 and b=6 eV.
Approximate derivative minima and companion groups support C, O and Cu assignments.
The moving 1800→2300 eV feature retains a 1200 eV primary-beam loss between the
3000/3500 eV scans. Features and shapes are synthetic teaching references [R1].
Derivative peak-to-peak amplitudes are compared using matching supplied factors
Q=Ipp/S. Their ratio is not automatically a homogeneous bulk atomic ratio.

Calibration corrects the energy scale; it does not remove broadening. For
independent **Gaussian** intrinsic and instrumental responses, variances add.
Since W=2 sqrt(2 ln2) σ,

$$W_{total}=\sqrt{W_{int}^2+W_{inst}^2}. \tag{5}$$

With widths 3 and 2 eV the total FWHM is 3.60555 eV. A separate equal-peak I(E)
test at 600 and 606 eV passes the declared separation ≥1.5 W heuristic. This
criterion is specific to the exercise. Real Auger multiplets, asymmetry, intrinsic
Lorentzian widths and Voigt responses can require other models and fit criteria.
The resolution plot is distinct from the simplified derivative survey.

### E. Spatial resolution and counting sensitivity — floor 4

A 50 nm ideal stripe is convolved with a normalized Gaussian lateral response.
For σ=W/[2 sqrt(2 ln2)], its normalized response is

$$C(x)=\tfrac12\left[\operatorname{erf}\frac{x+25}{\sqrt2\sigma}
-\operatorname{erf}\frac{x-25}{\sqrt2\sigma}\right]. \tag{6}$$

The assessment accepts any available probe whose center response is ≥0.90. Both
20 and 35 nm pass; 50 and 85 nm fail. No unsupported acquisition-time/FWHM relation
is assumed. Real spatial resolution can also depend on scattering, geometry,
drift and the selected analytical signal. Once the stripe check passes, the
exercise assumes the map tiles are resolved and boundary mixing is negligible.
For the map, beam current is held constant and raw Cu/C counts are divided by their dwell time in seconds. Six covered
tiles total 14 of 20 µm²: f=0.70, not 6/10. Classification rules are supplied toy
rules, not an absolute chemical threshold or molecular identification.

For a net signal expectation S=rs t and known background expectation B=rb t,
Poisson total-count variance is S+B. The net signal has

$$\mathrm{SNR}=\frac{S}{\sqrt{S+B}}
=\frac{r_s\sqrt t}{\sqrt{r_s+r_b}}. \tag{7}$$

At rs=20/s and rb=80/s, SNR=2 at 1 s and reaches 5 at 6.25 s. An independently
estimated background adds its own variance. Dead time, drift, dose damage and
matrix effects are omitted. This is an SNR threshold under a specified model;
it is **not** a universal concentration detection limit or false-positive test.

### F. Quantitative overlayer reconstruction — floor 3

For a planar film under a matched-reference exponential EAL approximation,

$$R_{uniform}=\exp[-d/(\Lambda\cos\theta)]. \tag{8}$$

Area-averaging a bare fraction 1−f and a covered fraction f with thickness t gives

$$R_{patchy}=(1-f)+f\exp[-t/(\Lambda\cos\theta)]. \tag{9}$$

Λ is an **overlayer-thickness EAL for this application**, not a universal constant.
Application-dependent transport lengths must be chosen appropriately [R2,R3].
The supplied 1.60 and 0.75 nm channels are illustrative abstract substrate channels,
not certified values for particular Cu transitions through an identified material.

One initial ratio can match a continuous film and a patchy film. The map supplies
independent coverage evidence; two distinct follow-ups, both channels and at least
one angle ≥45°, test the two stated hypotheses. The synthetic case has f=0.70 and
t=2.40 nm. Its initial ratio is 0.456191; the matched uniform thickness is 1.25575 nm.
A high-EAL 60° follow-up differs from that uniform prediction by +12.6741 percentage
points. Other morphologies remain untested. The model correctly tends to R=1 for
f=0 or t=0, and to Eq. (8) for f=1.

### G. Inversion, uncertainty and validation — foundation and optional studies

For the same EAL, a 60° path is twice the normal path. Set u=exp(−t/Λ). Then
1−R0=f(1−u) and 1−R60=f(1−u²), so u=(1−R60)/(1−R0)−1. Recover t=−Λ ln u and
f=(1−R0)/(1−u). Two post-treatment ratios recover f≈0.20 and t≈1.20 nm. The fit
predicts withheld Cu and overlayer-carbon channels; withholding adds a consistency
check, but all observations still come from a synthetic model.

For a **separate uniform-film** normal-emission benchmark,

$$d=-\Lambda\ln R, \tag{10}$$

$$u(d)=\sqrt{[\ln R\,u(\Lambda)]^2+[\Lambda u(R)/R]^2}. \tag{11}$$

This is first-order propagation for independent inputs [R4]. At R=0.50±0.02 and
Λ=1.60±0.10 nm (standard uncertainties), d=1.10904 nm and u(d)=0.094343 nm.
It is k=1, not a 95% interval, and is not an uncertainty estimate for the patchy
fit. Angular, correlated-input and model uncertainties are omitted. The paired
electrical contrast (80−250)−(242−245)=−167 Ω is descriptive; it does not uniquely
establish a surface-treatment mechanism or a statistical population effect.

### H. Added scope checks — version 3

The [scope map](SCOPE_MAP.md) links all five requested areas to each floor.
The calibration holdout is distinct from the two training standards: observed
1018.4 eV minus predicted 1018.0 eV is +0.4 eV, within the declared ±0.5 eV check.
This is a limited consistency test, not a universal analyzer-validation statement.

For an independent equal-dwell background measurement, variance addition gives

$$\operatorname{Var}(N_{on}-N_{off})=(r_s+2r_b)t,\quad
\mathrm{SNR}=\frac{r_s\sqrt t}{\sqrt{r_s+2r_b}}. \tag{12}$$

At the stated rates, t=11.25 s in each acquisition gives SNR 5, for 22.5 s
sequential counting time excluding overhead. This contrasts with the known
background model in Eq. (7); it does not describe all background-fitting methods.

For a separate uniform-film check with the same EAL,

$$R(\theta)=R(0)^{1/\cos\theta}. \tag{13}$$

Thus R0=0.50 predicts R60=0.25. A synthetic independent R60=0.35, standard u=0.01,
violates the declared |residual|>3u rejection rule. This exercise treats the
baseline and geometry as exact. Its rejection establishes failure of that
candidate under the stated test, not unique identification of the replacement
morphology or electrical cause.

The final assessment now also chooses cross-sectional TEM imaging plus diffraction
for a local buried-layer geometry/crystallinity question, with thin-section
preparation and local-sampling limitations [R12]. Direct photoemission and subsequent
Auger relaxation are distinguished explicitly [R10,R11]. No diffraction simulation
or experimental structural dataset is claimed.

### I. Contamination workup and supported diagnosis — floors 2–1

The original Cu/C reconstruction is retained, while the final workup adds matched
synthetic control and short-repeat observations. Carbon excess is
0.6053−0.0400=0.5653. Assuming the supplied standard uncertainties are independent,

$$u(\Delta)=\sqrt{u(A)^2+u(B)^2}=\sqrt{2}(0.0100)=0.0141421.$$

The C excess exceeds the declared 3u criterion. The repeat-series C change is
0.0067 with the same combined u, and the O difference is 0.010 with combined
u≈0.0282843. Neither exceeds its declared threshold. These failures to exceed a
threshold are not equivalence proofs or evidence of zero oxygen/beam effects.
Carbon is already present in the first low-dose scan; changes during that first
exposure or other dose regimes remain possible. Beam-contamination metrology
motivates the control [R13], but none of that paper's experimental values are used.

Combined calibrated features, C-positive/Cu-attenuated map patches, model-derived
surface distribution and matched C excess support carbon-rich surface-residue
contamination. Exact molecule, source, unique oxide identity, full film bulk
composition and sole electrical cause remain unresolved. After treatment, residual
coverage/thickness and elevated resistance remain; complete removal or repair is
not established. Suitable high-resolution XPS/reference-supported molecular analysis
and process/electrical controls address remaining questions. O depth/chemistry is
not fitted; supplied Cu/C attenuation lengths are illustrative.

The separate uniform-film uncertainty and failed-uniform-model calculations above
remain optional teaching examples rather than final-case identification evidence.
Seven independent diagnostic checks in `validation/diagnostic_checks.py` test
quadrature by independent ±u perturbations, comparison statistics and consistency
with rounded model-derived C review values. They are mathematical verification,
not experimental validation. The independent scripts now contain 23 comparisons
in total (11 baseline, 5 scope, 7 diagnostic).

## II. Methods: product and parameter provenance

Import `project.godot` with Godot 4.7.2 standard and press F5. Instructions and code
organization are in [USER_GUIDE.md](USER_GUIDE.md). No Python or plugin is required
for gameplay. Scientific source references are accessible in the in-game Scope & science
desk. Six open parameter labs can be used immediately without solving any floor.
Physical research sources and attributed transcriptions are retained from version
2.1.0. [LAB_RECORDS.md](LAB_RECORDS.md) maps the sources and explains references
R8–R9. Version 3 adds the scope checkpoints and supplementary model equations
described above; these required assessments use a separate save slot.
The numerical answer keys are isolated as spoilers in tests and ANSWER_KEY.md.

| Input | Units / role | Provenance |
|---|---|---|
| Toy Ei/Ef, threshold and branching | eV, probability | Explicit fictional total-state exercise; not Cu KLL data |
| Primary beam 3000/3500 | eV | Synthetic, plausible AES excitation settings; not R7's published 20 kV example |
| Approximate C/O/Cu markers | eV, derivative minima | Teaching markers; consult measured standards/line-shape references for chemistry |
| IMFP 1.60; EALs 1.60/0.75 | nm | Illustrative positive transport lengths, explicitly different applications; not measured material constants |
| Probe FWHM 20–85; stripe width 50 | nm | Synthetic lateral calibration target; modern instrument examples in R5/R7 provide context, not validation |
| Gaussian widths 3 and 2 | eV FWHM | Synthetic Gaussian convolution exercise; not a fit to a real Auger line |
| Signal/background 20/80 | counts/s | Supplied illustrative rates; no claimed elemental concentration conversion |
| Map areas and counts | µm², counts, exposure units | Synthetic unequal-area measurement export |
| EAL/ratio uncertainties | nm, dimensionless standard u | Synthetic independent-input benchmark [R4] |

The application does not fit experimental files, compute EALs from composition,
model charging fields, simulate beam damage, or perform elastic-scattering Monte
Carlo transport. Reference texts supply interpretation; no copyrighted figures
or spectra are bundled. All report figures below are original model plots.

## III. Results: quantitative analysis and verification

The validation folder includes a separate, standard-library Python program that
does not import the Godot code. Its original 11 comparisons use RK4 integration of dP/ds,
Simpson quadrature of distributions/convolutions, explicit Poisson moments,
100-cell area averaging, rounded-observation inversion and central finite
differences for uncertainty. Values and absolute errors are in
[results.csv](../validation/results.csv). Godot's science suite compares its own
numerical core with these cached references and tests limiting behavior.

A further five independent scope checks (`validation/scope_checks.py`) use
Poisson probability sums, dwell search, ODE integration and two-point interpolation.
Their outputs are in `validation/scope_results.csv`. Native tests compare the
new numerical rules, reject missing/wrong checkpoint answers, switch the variance
model in the real UI and exercise scope-map navigation.

This is **verification against independent mathematical calculations and published
model foundations**, not validation against an experimental Cu-film dataset.
Agreement establishes the implemented simplified equations, not universal
physical fidelity or material identification. Errors and tolerances are numerical
quantities and must not be presented as measurement uncertainty.

![Figure 1: electron escape](figures/figure1_escape.svg)

**Figure 1.** Fixed-depth survival under the straight-line model, λ=1.60 nm at 0°
and 60° from normal. A larger angle increases path length and suppresses deeper
contributions. Original calculations; model assumptions described in Sec. I.C.

![Figure 2: spatial response](figures/figure2_probe.svg)

**Figure 2.** Gaussian-convolved response of the 50 nm stripe for four supplied
FWHMs. The horizontal line marks the exercise's center-response criterion; this
is not a complete analytical-spatial-resolution specification.

![Figure 3: model discrimination](figures/figure3_models.svg)

**Figure 3.** A patchy layer and its matched single-reading uniform competitor at
Λ=1.60 nm. They agree at normal emission but separate with angle. The example
shows why an initial ratio alone does not establish unique coverage/thickness.

![Figure 4: counting sensitivity](figures/figure4_counting.svg)

**Figure 4.** Known-background Poisson SNR versus dwell at the stated fixed rates.
The 5-SNR threshold occurs at 6.25 s. Model errors, drift and damage are excluded.

## IV. Discussion: capabilities, limitations and competing methods

The seven-floor sequence connects microscopic generation to observable energy,
surface weighting, instrumental response, statistical precision and inverse-model
reasoning. The strongest quantitative component is the consistency of independent
coverage and multi-setting attenuation observations. The science desk makes these
models usable as small teaching calculators outside the escape-room narrative.

| Available method in floor-1 scenario | Suited question | Important qualifications |
|---|---|---|
| AES, supplied 8 nm lateral capability | Surface elemental map on a 50 nm conductive-pad feature | Charging/damage and signal-specific resolution matter; AES can also contain chemical-state information |
| Lab XPS, supplied 10 µm spot and charge compensation | Large-area insulating-polymer chemical-state analysis | Also subject to charging and damage; specialized XPS imaging can have very different performance |
| SEM-EDS, supplied micrometer-scale elemental sampling | Elemental/morphological mapping when bulk weighting is acceptable | Interaction volume depends on material and beam conditions; it does not supply the same near-surface selectivity or bonding information |

The supplied choices do not rank all instruments universally. Real studies may
need multiple methods, cross-sectional preparation or depth profiling [R7].
Sputter profiling can introduce mixing, preferential sputtering and damage and is
not simulated. No technique choice identifies a unique oxide from elemental
co-presence alone.

Important next steps include material-specific EAL lookup with documented energy
and geometry conventions, finite-angle/roughness corrections, non-Gaussian line
shapes, measured-background counting statistics, uncertainty/covariance of the
patchy fit, real spectra and independent experimental validation. These are
future extensions, not silently assumed capabilities of the present product.

## V. References

See [REFERENCES.md](REFERENCES.md). In-game identifiers R1–R15 match that list.
The bibliography combines primary transport research and contemporary application
examples with primary instrument documentation and formal metrology guidance.
No published numerical transport data are represented as measured game inputs.

## VI. Reproducibility, authorship and AI acknowledgment

The Godot source, synthetic inputs, worked regression answers, mathematical checks
and figure-generation script are supplied. The Godot executable is not bundled.
The optional Python verification script uses only the standard library; matplotlib
is needed only to regenerate the supplied original SVG figures.

**AI acknowledgment:** OpenAI ChatGPT/Codex assisted with game design, code,
debugging, mathematical exploration, documentation drafting and source discovery.
The submitting team must independently understand and verify the physics, units,
algorithms, references and outputs, and describe each human member's contribution.
This package does not certify that the team has performed those checks.

The author has supplied a repository URL. Contributions, any additional team
identification, access checks, a recorded 10-minute walkthrough and submission
of the final repository URL/commit remain author actions. Use
[SUBMISSION_CHECKLIST.md](SUBMISSION_CHECKLIST.md) and
[VIDEO_WALKTHROUGH.md](VIDEO_WALKTHROUGH.md).


## Course-alignment update

The repository README now presents the six required scientific sections directly.
The in-game Scope & science desk includes Quantitative checks & worked example,
with the patchy/uniform model comparison and all 23 mathematical checks.
Examples are in examples/, and tools/run_validation.py reproduces the checks.
Contributions and the final recorded-video link are reserved for the author.

[Reproducibility guide](REPRODUCIBILITY.md)
