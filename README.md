# Vivian Hall After Hours !!will be updated later!!!
## Quantitative Auger Electron Spectroscopy for Thin-Film Surface Contamination

**USC MASC 534 – Materials Characterization – Fall 2026**  
**Project version 4.10.0**

| Project information | Entry |
|---|---|
| Identified team member | Andrew Kim (@andrwkim), Alysa Phattanaphibul (@alysaphtt23) |
| Individual contributions | Author to complete before submission |
| Walkthrough video | Author to record and add a link before submission |
| Repository | https://github.com/andrwkim/USC-MASC534-FA26-VivianHallAES |

**Research question**  
How can calibrated AES signals and angle-dependent attenuation identify
carbon-rich surface patches and estimate their coverage and thickness, and what
limits confidence in that interpretation?

The floor questions follow the supplied Worked Answers.pdf. The complete question list and worked solutions are linked below.
[Floor questions](docs/QUESTION_SET.md) · [Worked answers](docs/ANSWER_KEY.md)

The game connects seven floors of a fictional Vivian Hall research building to
one synthetic copper-contact case, VH–Cu–17. The scientific workspace is available
immediately through **Scope & science**, including parameter labs for floors 7–2
and **Quantitative checks & worked example**. Users can explore the models before
completing any floor.

| Required deliverable | Included work | Remaining author action |
|---|---|---|
| Functional product | Godot source, interactive plots, calculator, synthetic case and sample inputs | Test on the presentation computer |
| Scientific README / documentation | Sections I–VI below, detailed report and reproducible verification | Team scientific review |
| Ten-minute walkthrough | Timed demonstration and narration script | Record, upload and add the video link |
| Team and submission information | Known name, username and repository URL | Complete contributions, access and final submission |

## I. Abstract / overview

Auger electron spectroscopy (AES) is a powerful surface analysis technique used to elementally characterize the surface of thin films. It relies on high-energy primary electrons that irradiate the core electron of a sample, releasing a transition energy that ejects a second bound electron, known as an Auger electron. Each Auger electron has a characteristic kinetic energy that can be used for identification of elements present near the film surface.

AES is sensitive to the top few nanometers of sample because electrons located deeper in a material are more likely to lose energy before being measured. This attenuation limits how deeply AES can probe, but it also provides a way to estimate the thickness of a thin surface layer. To better understand the capabilities and limitations of AES, [GAME NAME] explores the following scientific problem: how does electron escape depth, emission angle, and spectral resolution affect the reliability of elemental identification and thin-film thickness estimates? In the escape room, users will choose measurement conditions, interpret simulated Auger spectra, and use changes in peak intensity to diagnose surface contamination and estimate its thickness.

Auger electron spectroscopy associates characteristic electron energies with
elements in a near-surface region. This educational application uses one
surface-contamination investigation to connect signal generation, electron
escape, calibration, spatial response, counting precision, inverse modeling and
experimental controls. Players recover laboratory records and solve quantitative
questions while descending seven floors. The final task is to diagnose the
supported contamination class and location.

The specimen data and transport parameters are supplied teaching inputs.
Agreement with synthetic observations supports reasoning within the tested model.
Material-specific calibration and experimental validation remain necessary for
applying the inference to a real specimen.

## II. Introduction / physical background

### A. Scientific context and related literature

Surface residue can attenuate a substrate AES signal and contribute an additional
elemental response. An experiment must distinguish coverage, thickness, instrument
response and measurement uncertainty before interpreting that attenuation.

Seah and Dench compiled electron IMFP measurements and showed the dependence on
electron energy and material [R6]. Jablonski and Powell established why elastic
scattering distinguishes IMFPs, EALs and mean escape depths [R2]. Their later
calculations emphasize that an EAL must match its quantitative application [R3].
These studies motivate the transport assumptions and their limits.

Recent author-reported AES examples combine elemental mapping with EDS and FIB
cross-section preparation on heterogeneous materials [R7,R15]. The project uses
that complementary-method perspective when asking which additional measurement
could test a surface interpretation. A manufacturer's reported capability
describes a particular instrument and acquisition context.

### B. Auger signal generation

A primary electron creates a core vacancy. An electron from another shell fills
it, and the relaxation can eject another electron. A KLL label identifies a
K-shell initial vacancy, an L-shell filling electron and an emitted L-shell
electron [R1]. For the toy-state exercise, energy conservation gives

$$
E_{\mathrm K}=E_i-E_f. \tag{1}
$$

Both state energies use the same reference, including the final free electron.
The illustrative values 1000 and 80 eV give 920 eV. They describe a toy atom.
Real transition assignments require appropriate final-state and energy-reference
treatment. The separate spectral case uses supplied synthetic reference markers.

### C. Escape probability and information depth

Let the survival probability obey \(dP/ds=-P/\lambda\), with \(P(0)=1\).
Integration gives \(P=\exp(-s/\lambda)\). For an origin depth \(z\) and emission
angle \(\theta\) from the surface normal, the straight-line path is
\(s=z/\cos\theta\). Therefore,

$$
P(z,\theta)=\exp\left[-\frac{z}{\lambda\cos\theta}\right]. \tag{2}
$$

Here \(\lambda\) is the IMFP. For uniform generation per unit normal depth,
normalizing and integrating this exponential gives the contribution from depths
shallower than \(D\),

$$
F(D)=1-\exp\left[-\frac{D}{\lambda\cos\theta}\right],
\qquad D_{95}=-\lambda\cos\theta\ln(0.05). \tag{3}
$$

At \(z=3.20\) nm and \(\lambda=1.60\) nm, the probabilities at 0 and 60 degrees are
0.13534 and 0.01832. The corresponding \(D_{95}\) values are 4.79317 and 2.39659 nm.
A larger emission angle weights the signal toward shallower depths.

The straight-line probability omits elastic scattering. An application-specific
EAL accounts for transport effects through an effective attenuation model and
can differ numerically from the IMFP [R2,R3].

### D. Substrate attenuation and patchy coverage

For a planar uniform overlayer of thickness \(d\), the matched-reference substrate
ratio under the exponential EAL approximation is

$$
R_{\mathrm{uniform}}
=\exp\left[-\frac{d}{\Lambda\cos\theta}\right]. \tag{4}
$$

The model for a surface with covered fraction \(f\) assigns full normalized
substrate response to the bare fraction \(1-f\). The covered fraction has
overlayer thickness \(t\). Area-averaging gives

$$
R_{\mathrm{patchy}}=(1-f)+f\exp\left[-\frac{t}{\Lambda\cos\theta}\right]. \tag{5}
$$

Coverage and thickness describe different properties. One ratio can match several
pairs of values or an alternative uniform film. The map supplies an additional
coverage constraint. Follow-up angles and EAL channels test the predictions.

For the same EAL at 0 and 60 degrees, define \(x=\exp(-t/\Lambda)\).
The path at 60 degrees doubles, so

$$
x=\frac{1-R_{60}}{1-R_0}-1,\qquad
f=\frac{1-R_0}{1-x},\qquad t=-\Lambda\ln x. \tag{6}
$$

This inversion requires physically admissible ratios and \(0<x<1\).
Degenerate bare, zero-thickness and saturated cases can prevent a unique fit.

### E. Calibration, broadening, spatial response and counting precision

An affine energy correction uses

$$
E_{\mathrm{display}}=gE_{\mathrm{true}}+b,\qquad
E_{\mathrm{true}}=(E_{\mathrm{display}}-b)/g. \tag{7}
$$

Two training standards determine \(g,b\), and an excluded third standard checks
the correction. The independent Gaussian broadening exercise gives

$$
W_{\mathrm{total}}=\sqrt{W_{\mathrm{intrinsic}}^2+W_{\mathrm{instrument}}^2}.
\tag{8}
$$

The 50 nm stripe exercise integrates a normalized Gaussian probe response over
the stripe. With probe FWHM \(W\), set \(\sigma=W/[2\sqrt{2\ln 2}]\). The response is

$$
C(x)=\frac12\left[
\operatorname{erf}\left(\frac{x+25\ \mathrm{nm}}{\sqrt{2}\sigma}\right)
-\operatorname{erf}\left(\frac{x-25\ \mathrm{nm}}{\sqrt{2}\sigma}\right)
\right]. \tag{9}
$$

The case requires at least 90% stripe-center response before acquiring a map.
Classification uses counts divided by each tile's dwell time in seconds at
constant beam current, giving counts/s. Coverage is the sum of classified tile
areas divided by the total sampled area.

For independent Poisson counting, the on-feature count variance is \(S+B\).
Subtracting an independently measured equal-dwell background adds another \(B\).
Writing \(S=r_s\tau\) and \(B=r_b\tau\) gives

$$
\mathrm{SNR}_{\mathrm{known}}=
\frac{r_s\sqrt{\tau}}{\sqrt{r_s+r_b}},
\qquad
\mathrm{SNR}_{\mathrm{measured}}=
\frac{r_s\sqrt{\tau}}{\sqrt{r_s+2r_b}}. \tag{10}
$$

A target SNR sets a counting-time requirement under the supplied background
model. Converting it into an elemental concentration detection limit requires
additional sensitivity, background and decision-rule information.

For independent standard uncertainties, a difference has

$$
u(A-B)=\sqrt{u(A)^2+u(B)^2}. \tag{11}
$$

The case compares differences with a declared \(3u\) threshold. Shared calibration
or normalization can introduce covariance that this exercise neglects [R4].

**Table I. Symbols and units used in the principal models.**

| Symbol | Meaning | Unit or allowed convention |
|---|---|---|
| \(E_i,E_f,E_{\mathrm K},b\) | State/electron energies and energy offset | eV |
| \(g\) | Energy-scale gain | Dimensionless |
| \(z,D,d,t,\lambda,\Lambda\) | Depth, thickness and transport lengths | nm |
| \(\theta\) | Emission angle from the surface normal | Degrees in the interface |
| \(f\) | Covered surface-area fraction | 0–1 |
| \(R\) | Substrate signal / matched clean-reference signal | Dimensionless |
| \(W,\sigma,x\) in Eq. (9) | Probe FWHM, Gaussian width and lateral position | nm |
| \(r_s,r_b,\tau\) | Net signal rate, background rate and dwell | counts/s, counts/s, s |
| \(u\) | Standard uncertainty | Unit of the quantity being described |

## III. Methods / product and instructions

### A. Installation and entry points

Use Godot 4 standard. The checked environment used Godot 4.7.2 with the
Compatibility renderer. Gameplay requires the project files and Godot.
The optional verification programs use Python's standard library. Figure
regeneration uses matplotlib 3.10.8.

1. Clone or download this repository and extract it completely.
2. In Godot Project Manager, select **Import** and choose the root **project.godot**.
3. Wait for importing to finish, then press **F5**.
4. Use **Scope & science** for the model workspaces or explore floor 7 to start
   the investigation.

Keep **project.godot** beside **scripts**, **scenes**, **data** and **assets**.
The project includes **scripts/diagnosis_rules.gd** and its dependencies.
Detailed controls and installation guidance are available in the player guide.
[USER_GUIDE.md](docs/USER_GUIDE.md)

| Goal | In-game action |
|---|---|
| Explore angle, transport length, coverage and thickness | Scope & science → Floor 3 |
| Compare counting-background protocols | Scope & science → Floor 4 |
| Inspect numerical checks and a worked reconstruction | Scope & science → Quantitative checks & worked example |
| Perform calculations alongside evidence | F2 |
| Review records and unlocked clues | N |

### B. Seven-floor scientific workflow

**Table II. Each floor's role in the same contamination investigation.**

| Floor | Main scientific task | Evidence carried forward |
|---|---|---|
| 7 | Explain core-hole relaxation and energy accounting | Meaning of an Auger transition |
| 6 | Calculate survival and information depth | Surface-weighted interpretation |
| 5 | Calibrate energies, compare features and estimate broadening | Supported elemental assignments |
| 4 | Check probe response, normalize tiles and estimate counting time | Area-weighted coverage and precision limits |
| 3 | Fit patchy attenuation and test a uniform competitor | Conditional coverage/thickness reconstruction |
| 2 | Test held-out predictions, controls, dose and uncertainty | Bounded pre/post-treatment comparison |
| 1 | Defend contamination class/location and choose follow-up methods | Final scientific report |

The two-hour PI challenge spans all seven floors. Each floor has five numbered
question groups. A third incorrect check reveals a targeted clue and adds it to
the notebook. Pause covers the evidence and holds the clock. Existing scientific
parameter labs remain accessible from the beginning.

### C. Representative inputs

The provided CSV examples document calibration, mapping, controls and angular
attenuation. Enter their settings in the guided calculator or parameter labs.
The application uses its bundled case and interactive controls. Example CSVs
support examination and reproduction alongside those controls.

**Table III. A compact model-discrimination example.**

| Input | Setting |
|---|---|
| Pre-treatment coverage \(f\) | 0.70 |
| Patch thickness \(t\) | 2.40 nm |
| EAL \(\Lambda\) | 1.60 nm |
| Angles | 0 and 60 degrees from normal |
| Uniform competitor | Fitted to the same normal-emission ratio |

[Example datasets and units](examples/README.md)

### D. Reproduce numerical checks

From the repository root, run

~~~sh
python tools/run_validation.py
~~~

On Windows, **py tools/run_validation.py** uses the Python launcher. The command
runs the three independent calculation programs and refreshes the tabulated report
and the data displayed in the new in-game verification view.

The native Godot tests also compare application calculations with the independent
reference values.

~~~sh
godot --headless --path . --editor --import --quit
godot --headless --path . --script res://tests/test_science.gd --fixed-fps 60
godot --headless --path . --script res://tests/run_tests.gd --fixed-fps 60
~~~

Further commands and dependency details are in the reproducibility guide.
[Reproducibility guide](docs/REPRODUCIBILITY.md)

## IV. Results / quantitative analysis and validation

### A. Surface reconstruction

Equation (5) gives a normal-emission substrate ratio of 0.456191 for the
pre-treatment model. A uniform layer with \(d=-1.60\ln(0.456191)=1.25575\) nm fits
that same reading. At 60 degrees the patchy prediction is 0.334851, while the
uniform prediction is 0.208110. Their difference is about 12.67 percentage points.

The angular comparison and independent map support the patchy interpretation
over this uniform competitor within the assumed model. The post-treatment pair
\(R_0=0.8944733\), \(R_{60}=0.8446260\) recovers approximately \(f=0.20\),
\(t=1.20\) nm through Eq. (6).

![Angular discrimination between patchy and uniform models](docs/figures/figure3_models.svg)

**Figure 1.** Original model predictions at EAL 1.60 nm. The patchy case has
\(f=0.70\) and \(t=2.40\) nm. The uniform competitor fits the same 0-degree ratio.
The increasing discrepancy motivates the angular follow-up. Curves are
calculations from Eqs. (4) and (5).

### B. Performance and control checks

**Table IV. Selected numerical outputs. The complete report contains 23 comparisons.**

| Check | Input or condition | Result |
|---|---|---|
| Loss-free survival | \(z=3.20\) nm, \(\lambda=1.60\) nm, 0 degrees | 0.135335 |
| 95% information depth | Same IMFP, 0 degrees | 4.79317 nm |
| Gaussian broadening | Intrinsic 3 eV, instrument 2 eV FWHM | 3.60555 eV |
| Probe stripe-center response | 50 nm stripe, 35 nm probe FWHM | 0.907434 |
| Known-background dwell for SNR 5 | \(r_s=20\), \(r_b=80\) counts/s | 6.25 s |
| Independently measured-background dwell | Same rates and target | 11.25 s in each scan |
| Matched carbon excess | \(0.6053-0.0400\) | 0.5653 |
| Standard uncertainty of carbon excess | Independent inputs, each \(u=0.0100\) | 0.0141421 |
| Control-adjusted resistance change | \((80-250)-(242-245)\) | −167 ohms |

The carbon excess exceeds the stated \(3u\) criterion. The repeat-series carbon
change and the oxygen difference remain below their respective thresholds.
These comparisons limit claims about dose-induced growth and oxygen excess.
The supported final diagnosis is carbon-rich surface residue distributed in
patches above copper. Molecular identity, process source and the electrical
causal mechanism remain open.

![Counting precision versus dwell](docs/figures/figure4_counting.svg)

**Figure 2.** Original Poisson-model prediction for known expected background,
\(r_s=20\) and \(r_b=80\) counts/s. The 5-SNR target occurs at 6.25 s.
An independently measured background requires the second denominator in Eq. (10).

### C. What the validation establishes

The independent programs use RK4 integration of the survival ODE, quadrature of
depth distributions and Gaussian responses, explicit Poisson probability sums,
finite differences for uncertainty, and explicit area averaging. All 23
comparisons meet their declared absolute-error tolerances in the supplied run.
The complete table reports each expected value, independently calculated value,
absolute discrepancy, unit and tolerance.
[Reproduced validation table](validation/SUMMARY.md)

Published transport research supports the model foundations and the distinction
between transport lengths [R2,R3]. The numerical comparisons establish
implementation consistency. The synthetic observations and illustrative EALs
provide no experimental determination of the real copper specimen's properties.
Testing against measured standards and independently characterized films is a
future validation step.

## V. Discussion / limitations and improvements

### A. Assumptions and model failure

The overlayer model assumes a planar reference geometry, suitable fixed EALs,
comparable acquisition/response normalization, independent mapped coverage, and
negligible boundary mixing between patches. Strong roughness, composition
gradients, charging, beam damage or changed matrix response can violate those
conditions. Saturated attenuation weakens thickness sensitivity.

The toy transition omits real multiplet and relaxation complexity. The supplied
spectral markers serve the game's synthetic reference library. A real elemental
assignment requires measured references and appropriate line-shape treatment.

The Gaussian probe and width exercises omit non-Gaussian response tails and
sample-dependent effects. Poisson counting excludes drift, detector dead time
and correlated background estimates. A passed SNR target establishes precision
within that model. It supplies no universal elemental detection concentration.

The uniform-film uncertainty example assumes independent inputs. Shared
calibration and normalization can require covariance terms. Numerical tolerances,
measurement uncertainty and physical model error describe different quantities.

### B. Competing and complementary techniques

**Table V. Method selection depends on the scientific question and specimen.**

| Technique | Information useful in this case | Important limitation or complement |
|---|---|---|
| AES | Local surface elemental distributions and attenuation-sensitive evidence | Charging, beam effects and transport assumptions affect interpretation |
| XPS | Photoelectron chemical-state information over a suitable region | Spot size and charging must suit the specimen and instrument |
| SEM-EDS | Particle morphology with elemental information from a larger interaction volume | Sampling depth and volume depend on material and beam conditions |
| Cross-sectional TEM and diffraction | Local buried geometry and crystallinity | Thin-section preparation and limited sampled area |
| ToF-SIMS with references | Residue-related molecular-fragment evidence | Fragment assignments and matrix effects need suitable references |

A combined measurement plan can test remaining aspects of the proposed residue.
Replicated treatment/sham comparisons and process blanks can address sources and
electrical correlations. Instrument performance figures in the game are
supplied scenario constraints.

### C. Future improvements

The next priorities are material- and energy-specific EAL inputs, angular
acceptance and roughness corrections, covariance-aware patchy fits, measured
spectra, and comparison with independently characterized reference films.
These additions would broaden the physical domain beyond the present
educational approximation.

## VI. References

Reference identifiers match the in-game scientific desk. Citations below use
consistent author, title, journal, volume, page/year and DOI information where
available. The extended bibliography also includes instrument and facility
documentation.
[Extended source-to-model bibliography](docs/REFERENCES.md)

**[R1]** L. E. Davis, N. C. MacDonald, P. W. Palmberg, G. E. Riach, and R. E. Weber,
Handbook of Auger Electron Spectroscopy, 2nd ed. (Physical Electronics Industries,
1976).
[Handbook excerpt](https://mmrc.caltech.edu/SS_XPS/XPS_procedures/Hndbk%20Auger%20Section%20I.pdf)

**[R2]** A. Jablonski and C. J. Powell, “Relationships between electron inelastic
mean free paths, effective attenuation lengths, and mean escape depths,”
J. Electron Spectrosc. Relat. Phenom. **100**, 137–160 (1999).
[doi:10.1016/S0368-2048(99)00044-4](https://doi.org/10.1016/S0368-2048(99)00044-4)

**[R3]** A. Jablonski and C. J. Powell, “Effective attenuation lengths for
quantitative determination of surface composition by Auger-electron spectroscopy
and X-ray photoelectron spectroscopy,” J. Electron Spectrosc. Relat. Phenom.
**218**, 1–12 (2017).
[doi:10.1016/j.elspec.2017.04.008](https://doi.org/10.1016/j.elspec.2017.04.008)

**[R4]** Joint Committee for Guides in Metrology, Evaluation of Measurement
Data—Guide to the Expression of Uncertainty in Measurement, JCGM 100:2008
(BIPM, 2008), Sec. 5.
[Official guide](https://www.bipm.org/documents/20126/2071204/JCGM_100_2008_E.pdf)

**[R6]** M. P. Seah and W. A. Dench, “Quantitative electron spectroscopy of surfaces:
A standard data base for electron inelastic mean free paths in solids,”
Surf. Interface Anal. **1**, 2–11 (1979).
[doi:10.1002/sia.740010103](https://doi.org/10.1002/sia.740010103)

**[R7]** J. Mann and J. Scherer, “Advancing Nanoscale Characterization:
State-of-the-Art Applications of Auger Electron Spectroscopy,”
Microsc. Microanal. **31**(Suppl. 1), ozaf048.161 (2025), conference contribution.
[doi:10.1093/mam/ozaf048.161](https://doi.org/10.1093/mam/ozaf048.161)

**[R13]** A. E. Vladar, M. T. Postek, and R. Vane, “Active Monitoring and Control of
Electron-Beam-Induced Contamination,” Proc. SPIE **4344** (2001).
[NIST publication record](https://www.nist.gov/publications/active-monitoring-and-control-electron-beam-induced-contamination)

**[R15]** J. Mann, “Advancing Nanoscale Characterization: State-of-the-Art
Applications of Auger Electron Spectroscopy,” Physical Electronics, June 18,
2025, primary author application account.
[Author account](https://www.phi.com/news-and-articles/aes-nanoscale-spotlight.html)

## Team contributions and AI acknowledgment

| Member | GitHub username | Contribution statement |
|---|---|---|
| Andrew Kim | @andrwkim | Author to complete |

The author will complete the team roster and individual contribution statements.
The walkthrough recording and its link will also be added by the author.
[Ten-minute video script](docs/VIDEO_WALKTHROUGH.md)

OpenAI ChatGPT/Codex assisted with ideation, coding, debugging, numerical
exploration, documentation and source discovery. The submitting team is
responsible for critically checking the physical reasoning, equations, units,
references and interpretation. The automated results document numerical checks.
Human scientific review and contribution declarations remain author actions.

Before submission, follow the requirement map and final checklist.
[Course alignment and submission checklist](docs/COURSE_ALIGNMENT.md)
