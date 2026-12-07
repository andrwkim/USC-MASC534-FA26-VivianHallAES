# Vivian Hall AES teaching guide — 4.3.0

Read this alongside the in-game records. All case data are synthetic. The physical building is fictional. The separate answer key contains spoilers.

The game displays bundled equation images, so no math plugin or internet connection is needed. A calculator-friendly expression appears below each formula. exp(x) means e to the power x; ln is natural logarithm; sqrt is square root; ^2 means square. Use degrees for trigonometric functions. Keep full precision in intermediate calculations; final entries may be rounded to hundredths.

## Floor 7 — Physical principles

### Annotated AES handbook

**What AES actually measures**
Auger electron spectroscopy (AES) identifies surface elements by measuring the kinetic energies of electrons leaving a specimen. The electron gun supplies the excitation; the analyzer sorts the emitted electrons by energy. A spectrum plots signal against kinetic energy.

**Follow one Auger event**
1. An incoming energetic electron removes a tightly bound core electron. The empty state is a core vacancy, or hole.
2. An electron from a higher shell fills that hole.
3. In Auger decay, the available energy ejects another electron rather than leaving as a photon. This emitted electron is the Auger electron. The final ion has two holes.

**Why the energy identifies an element**
The allowed atomic states depend on the element. Once excitation is possible, raising the primary-beam energy does not simply add that extra energy to the characteristic Auger line. Signal strength can change even when the characteristic line energy stays approximately fixed.

**Use this clue**
Choose the process that transfers relaxation energy to an emitted electron. Do not confuse it with a reflected primary electron or the competing photon-emission pathway. Floor 6 will explain why many electrons generated deeper inside the sample do not retain a sharp characteristic energy on escape. [R1]

### Bound lab notebook

**How to read a transition name**
K and L name electron shells, not elements. K is the innermost shell; L is the next shell. In the three-letter Auger notation, the FIRST letter gives the original hole, the SECOND gives the shell of the filling electron, and the THIRD gives the shell of the emitted electron.

**Trace the holes**
For a K hole filled by an L electron, with another L electron emitted, the K vacancy disappears and two L vacancies remain. Use that sequence to choose the transition. The diagram is a simplified atomic event; it is not a claim that the game’s copper survey is a Cu KLL measurement.

**Energy bookkeeping**
This exercise supplies the energy of the whole initial state and the whole final state. Subtract them to find the free electron’s kinetic energy.

$$
E_{\mathrm{K}}=E_{\mathrm{i}}-E_{\mathrm{f}}
$$

Calculator: EK = Ei - Ef
EK is the emitted kinetic energy, Ei the initial core-hole state energy, and Ef the final two-hole state energy. All are in electronvolts (eV).

**Small worked example**
If a different toy atom had Ei = 900 eV and Ef = 150 eV, its emitted electron would have 750 eV. Do not add the beam energy to this difference. Real transition-energy calculations require a consistent energy reference and final-state treatment; use the supplied toy-state convention here. [R1]

### Sample traveler & holder

**The specimen you are investigating**
Sample VH–Cu–17 is a copper thin-film contact. Its resistance is 250 Ω; a separate clean reference is near 40 Ω. Those electrical measurements motivate the investigation, but they do not yet identify the contaminant or prove its cause. Keep sample and region IDs with every record. The holder stays closed; touching or coating the analysis face can change the surface being investigated.

**Attached toy calculation**
Use Ei = 1000 eV, Ef = 80 eV, and an ionization threshold of 1000 eV. Ei and Ef share a vacuum energy reference, and Ef includes the emitted electron at rest. Therefore use their difference directly: do not subtract another work function.

**Two competing relaxation routes**
The toy model allows only photon emission and Auger emission. Their probabilities must add to one. The supplied radiative probability is 0.40.

$$
P_{\mathrm{Auger}}=1-P_{\mathrm{radiative}}
$$

Calculator: P_Auger = 1 - P_radiative
This probability is a decay branching fraction, not the detector’s efficiency or a prediction of the number of measured counts. Being at threshold does not guarantee a useful signal.

**AES versus XPS**
In direct X-ray photoelectron spectroscopy (XPS), a photon ejects a photoelectron. The vacancy can then relax by Auger decay, so an XPS spectrum can contain both photoelectron and Auger lines. Distinguish the events, rather than assuming each instrument records only one kind of electron. [R10,R11]

## Floor 6 — Signal and depth

### Geometry whiteboard

**Why emission angle changes surface sensitivity**
The surface normal is the imaginary line perpendicular to a flat sample. Here θ (theta) is measured FROM that normal: 0° means straight out; 60° means a more grazing exit. Depth z is measured perpendicular to the surface.


$$
\ell=\frac{z}{\cos\theta}
$$

Calculator: path = z / cos(theta)
The symbol ℓ is the travel distance through the solid. At 60°, cos(60°) = 0.50, so the straight escape path is twice the depth.

**Probability of keeping the characteristic energy**
An inelastic collision transfers energy away from the electron. It may still escape, but it no longer contributes at its original sharp energy. The straight-path model gives the probability of no inelastic energy loss:

$$
P(z,\theta)=\exp\!\left(-\frac{z}{\lambda\cos\theta}\right)
$$

Calculator: P = exp(-z / (lambda * cos(theta)))
P is a fraction from 0 to 1. λ (lambda) is the inelastic mean free path (IMFP) for the electron and material. Both z and λ must use the same length unit, here nm.

**Worked example and your task**
For a different example with z = 1 nm and λ = 2 nm, P is about 0.61 at 0° and 0.37 at 60°. The larger angle suppresses deeper contributions. For your task, use z = 3.20 nm and λ = 1.60 nm. Put your calculator in DEGREE mode before using cos. This model neglects elastic deflection. [R2]

### Derivation notebook

**A depth probability is not an information depth**
P(z) describes one electron generated at a specified depth. To ask where the measured signal comes from overall, sum contributions from many depths. Under the exercise’s uniform-generation model, the normalized detected-depth distribution is:

$$
p(z)=\frac{1}{\lambda\cos\theta}\exp\!\left(-\frac{z}{\lambda\cos\theta}\right)
$$

Calculator: p(z) = exp(-z / (lambda * cos(theta))) / (lambda * cos(theta))
p(z) has units of inverse nm. Its integral from the surface to infinite depth is one. It is a probability density, not a separate escape probability.

**Add the signal from the surface to depth D**


$$
F(D)=1-\exp\!\left(-\frac{D}{\lambda\cos\theta}\right)
$$

Calculator: F(D) = 1 - exp(-D / (lambda * cos(theta)))
F(D) is the fraction of modeled detected contribution originating above D. Set F(D) = 0.95 and rearrange to obtain:

$$
D_{95}=-\lambda\cos\theta\,\ln(0.05)
$$

Calculator: D95 = -lambda * cos(theta) * ln(0.05)
ln means the natural logarithm, not log base 10. The factor 0.05 represents the remaining 5% from deeper material.

**Worked example and your task**
If λ = 2 nm at normal emission, D95 is about 5.99 nm. Your λ is 1.60 nm; calculate D95 at 0° and 60°. D95 is a cumulative contribution depth, not a wall beyond which escape is impossible. The mean depth λ cosθ is a different quantity. A larger angle makes D95 smaller under these assumptions.

### Transport paper & memo

**Choose the right transport length**
IMFP means inelastic mean free path: a material- and energy-dependent average path between inelastic collisions. EAL means effective attenuation length: a parameter chosen for a specified attenuation analysis, with elastic-scattering effects incorporated. They are conceptually different and should not automatically be interchanged. [R2,R3]

**What is supplied in this lesson**
Use the illustrative IMFP λ = 1.60 nm and test depth z = 3.20 nm. These are teaching inputs, not measured properties of VH–Cu–17. From floor 3 onward, Λ (capital lambda) denotes the supplied EAL used in the film model.

**When the simple picture breaks down**
The depth formulas assume a flat surface, straight escape paths, a narrow collection direction and uniform electron generation with depth. Strong roughness creates different local surface normals. The same nominal analyzer angle can then correspond to different local paths. More counts cannot repair an incorrect geometry model.

**Use this clue**
Choose the answers that distinguish IMFP from EAL and call for reconsidering the flat-surface geometry when roughness is important. AES is surface-sensitive because electrons lose energy on their way out; the primary beam itself need not stop within that same shallow depth.

## Floor 5 — Energy resolution

### Calibration binder

**Calibrate before naming a peak**
The analyzer reports a displayed energy, which may have both a scale error and a constant offset. A known reference lets you recover the relation between displayed and true energy.

$$
E_{\mathrm{display}}=gE_{\mathrm{true}}+b
$$

Calculator: E_display = g * E_true + b
g is the dimensionless gain (scale factor); b is the offset in eV. Two standards determine both unknowns.

**Use these two standards**
Standard A: true 500 eV → displayed 512 eV.
Standard B: true 1500 eV → displayed 1524 eV.

$$
g=\frac{E_{\mathrm{display,2}}-E_{\mathrm{display,1}}}{E_{\mathrm{true,2}}-E_{\mathrm{true,1}}}
$$

Calculator: g = (display2 - display1) / (true2 - true1)


$$
b=E_{\mathrm{display,1}}-gE_{\mathrm{true,1}}
$$

Calculator: b = display1 - g * true1
Subtracting the two standard equations cancels b. Then use either standard to find b. To correct an unknown feature, invert the calibration:

$$
E_{\mathrm{true}}=\frac{E_{\mathrm{display}}-b}{g}
$$

Calculator: E_true = (E_display - b) / g
Keep the calculator’s full precision in later calculations. Only the entered answer may be rounded to two decimals.

**Reference groups: true energies in eV**
C: 272. O: 510. Cu: 776, 840, 920.
Ni: 716, 783, 848. Fe: 598, 651, 703.
Si: 92, outside this survey.

The supplied plot is a derivative-style AES spectrum. Match negative-minimum markers consistently and check companion features, not just one nearby dip. These approximate teaching groups identify candidate elements, not a unique chemical state. Do not claim an element absent if its useful marker lies outside the measured range. [R1]

### Resolution printout

**Calibration and resolution solve different problems**
Calibration corrects energy positions. Resolution describes how well nearby spectral features can be separated. A well-calibrated spectrum may still contain broad, overlapping peaks.

**Adding independent Gaussian broadening**
FWHM means full width at half maximum. When both broadening contributions are Gaussian and independent, their widths add in quadrature:

$$
W_{\mathrm{total}}=\sqrt{W_{\mathrm{intrinsic}}^2+W_{\mathrm{instrument}}^2}
$$

Calculator: W_total = sqrt(W_intrinsic^2 + W_instrument^2)
All W values use eV. Use intrinsic width 3 eV and instrumental width 2 eV. Do not simply add the two widths. For a different example, widths 4 and 3 eV would combine to 5 eV.

**Apply the declared separation rule**
The separate test pair contains equal peaks 6 eV apart. For this exercise only, call them resolved when:

$$
\Delta E_{\mathrm{peaks}}\geq 1.5\,W_{\mathrm{total}}
$$

Calculator: peak_separation >= 1.5 * W_total
ΔE_peaks is the separation of the two peak centers. Calculate Wtotal, multiply by 1.5, and compare that threshold with 6 eV.

**Limits and use**
This is a declared teaching heuristic, not a universal pass/fail rule for AES. Unequal heights, non-Gaussian shapes and noise can change practical distinguishability. The smooth I(E) test pair is separate from the derivative reference survey. In the parameter lab, increase instrumental width and observe when the same 6 eV pair stops passing.

### Run log & spectra

**Read the paired spectra**
Each pair below is displayed energy at primary beams 3000 / 3500 eV:
281.264 / 281.264; 522.120 / 522.120
791.312 / 791.312; 856.080 / 856.080
937.040 / 937.040; 1827.600 / 2333.600.

Correct both columns using the standards before matching the binder’s true-energy groups. Stationary groups can support characteristic Auger assignments. A feature that tracks the beam is a different kind of signal.

**A constant energy-loss feature**


$$
E_{\mathrm{loss}}=E_{\mathrm{beam}}-E_{\mathrm{feature}}
$$

Calculator: loss = beam_energy - corrected_feature_energy
Use the CORRECTED feature energy. Calculate the loss at both beam settings. Also divide the feature’s corrected shift by the beam shift. A constant-loss feature shifts with the beam; a characteristic Auger line stays approximately fixed once excitation is possible.

**Compare responses fairly**


$$
Q_j=\frac{I_{\mathrm{pp},j}}{S_j}
$$

Calculator: Q = peak_to_peak_amplitude / sensitivity_factor
Ipp is the derivative peak-to-peak amplitude and S the supplied sensitivity factor. Use the same measurement convention for all lines. Inputs: 272 eV → 180/0.25; 510 eV → 120/0.50; 920 eV → 300/1.00. Find Q272/Q920. Sensitivity correction alone does not make this an atomic fraction.

**Check a standard you did not fit**
A separate true 1000 eV standard displays 1018.4 eV. Use your unrounded calibration to predict its displayed energy, then calculate measured minus predicted. It passes the stated check if the absolute residual is at most 0.5 eV. Do not use that point to fit and then claim it as independent validation.

## Floor 4 — Spatial limits and sensitivity

### Probe-check clipboard

**A tiny beam does not draw a perfectly sharp map**
The measured signal is averaged over a finite probe. Near a narrow surface patch, the probe can collect signal from both the patch and its surroundings. A feature can exist but appear weaker or blur into the background.

**What the preview represents**
The game models a 50 nm-wide stripe blurred by a Gaussian probe. FWHM is the probe’s full width at half maximum. A larger FWHM spreads the probe over a wider region. The plotted center response is relative to an ideal broad stripe; it is not an elemental concentration.

**Your procedure**
1. Select a candidate FWHM: 20, 35, 50 or 85 nm.
2. Click Preview stripe and read the response at the stripe center.
3. A setting passes if the center response is at least 90%.
4. Click Acquire map using a passing setting.

Try a narrow and a broad setting to see why they differ. Passing this one target does not establish a universal spatial resolution. The exercise does not impose a current-versus-probe-size tradeoff, even though real choices can involve tradeoffs.

**Why this matters for the case**
You need to resolve spatial changes before using the map to estimate coverage. If unresolved mixing were mistaken for a homogeneous composition, the later film interpretation could be misleading. [R1]

### Map printout & index

**Counts must be normalized before comparing tiles**
A longer exposure can give more counts without representing more material. For each channel, divide measured counts N by the exposure T:

$$
r=\frac{N}{T}
$$

Calculator: count_rate = counts / exposure
For this map, beam current is held constant and exposure T is the dwell time in seconds. Divide counts by T to obtain counts/s. Detector response is assumed comparable across tiles.

**The case’s classification rule**
A tile counts as covered ONLY when BOTH conditions hold:
• Cu rate divided by the clean-Cu reference rate 1000 is LESS THAN 0.40.
• Carbon rate is GREATER THAN 25.

Reduced Cu suggests attenuation; a carbon signal in the same tile strengthens the surface-residue interpretation. Neither condition alone passes this exercise’s rule.

**Worked example using different counts**
A 2 µm² tile with exposure 2, Cu counts 600 and carbon counts 100 has Cu rate 300 and C rate 50. Its Cu ratio is 0.30, so both conditions pass. These are example counts, not an extra row in your map.

**Weight by physical area**


$$
f=\frac{A_{\mathrm{covered}}}{A_{\mathrm{total}}}
$$

Calculator: f = sum_of_covered_areas / sum_of_all_areas
Add the AREAS of all passing tiles and divide by the area of ALL tiles. The game’s tiles have unequal areas. Counting six tiles out of ten is not generally the same as their area fraction. Coverage means the fraction of surface area classified as covered; it is not carbon atomic fraction.

### Counting notebook

**Why signal-to-noise improves slowly**
Electron counts fluctuate. Under the Poisson assumptions of this exercise, variance equals the expected number of counts. Let rs be net signal rate, rb background rate (counts/s), and T dwell time (s). Capital S and B are expected counts:

$$
S=r_{\mathrm{s}}T,\qquad B=r_{\mathrm{b}}T
$$

Calculator: S = signal_rate * dwell; B = background_rate * dwell

**Case A: the expected background is known**
The spectrum measurement still fluctuates because it contains signal plus background. No second noisy background measurement is added in this case.

$$
\mathrm{SNR}=\frac{S}{\sqrt{S+B}}
$$

Calculator: SNR = S / sqrt(S + B)
Substituting S = rsT and B = rbT and rearranging gives:

$$
T=\frac{\mathrm{SNR}_{\mathrm{target}}^2(r_{\mathrm{s}}+r_{\mathrm{b}})}{r_{\mathrm{s}}^2}
$$

Calculator: dwell = target_SNR^2 * (signal_rate + background_rate) / signal_rate^2
Use rs = 20 counts/s, rb = 80 counts/s, and target SNR = 5. Find the SNR at T = 1 s and then the required dwell. SNR grows as the square root of dwell: doubling SNR needs four times the time.

**Case B: background is measured independently**
Subtract a separate background-only acquisition with the SAME dwell. Its independent variance adds another B, giving total variance S + 2B.

$$
\mathrm{SNR}=\frac{r_{\mathrm{s}}\sqrt{T}}{\sqrt{r_{\mathrm{s}}+2r_{\mathrm{b}}}}
$$

Calculator: SNR = signal_rate * sqrt(dwell) / sqrt(signal_rate + 2 * background_rate)


$$
T=\frac{\mathrm{SNR}_{\mathrm{target}}^2(r_{\mathrm{s}}+2r_{\mathrm{b}})}{r_{\mathrm{s}}^2}
$$

Calculator: dwell_per_scan = target_SNR^2 * (signal_rate + 2 * background_rate) / signal_rate^2
Report T in EACH acquisition. Two sequential scans take 2T, excluding overhead. The symbol T here is time; lower-case t on film-model floors is thickness.

**Do not overinterpret the result**
This is counting precision under the supplied model, not a universal concentration detection limit. Dose can change the sample, drift can blur a map, and longer counting cannot fix a biased background or incorrect model.

## Floor 3 — Quantitative interpretation

### Film-model notebook

**Why a surface film reduces copper signal**
A copper Auger electron leaving through a surface layer can lose energy before reaching the analyzer. Compare the Cu signal with an appropriate clean-Cu reference: R is the normalized substrate ratio, not an atomic concentration. Use a reference normalized for the same geometry and channel; otherwise acquisition changes can mimic material changes. In the teaching model, the clean ratio is 1.

**Two physically different surface models**
If a layer covers every point with the same thickness d, all of the normalized Cu signal is attenuated:

$$
R_{\mathrm{uniform}}=\exp\!\left(-\frac{d}{\Lambda\cos\theta}\right)
$$

Calculator: R_uniform = exp(-d / (EAL * cos(theta)))
If only fraction f of the area is covered by patches of thickness t, add the uncovered and covered contributions:

$$
R_{\mathrm{patchy}}=(1-f)+f\exp\!\left(-\frac{t}{\Lambda\cos\theta}\right)
$$

Calculator: R_patchy = (1 - f) + f * exp(-t / (EAL * cos(theta)))
The uncovered fraction (1 − f) contributes at the clean level. The covered fraction f contributes the exponential attenuation. Λ (capital lambda) is the supplied overlayer EAL in nm; θ is from the normal. f is dimensionless, and d and t are in nm.

**Use the evidence together**
The baseline is R0 = 0.4561911 at Λ = 1.60 nm and 0°. Use floor-4 coverage to constrain f. Fit one pair f,t to the baseline AND both new scans. The uniform competitor must use the SAME baseline, but its d is fit to that baseline only.

**Why one reading is not enough**
A thin widespread layer and thicker sparse patches can produce similar attenuation at one setting. Mapping plus angle/EAL changes provide different constraints. The inferred thickness belongs to the surface overlayer, not the underlying copper film. [R3]

### Follow-up request form

**Design a measurement that can tell models apart**
Both models can match the starting ratio, so repeating that same condition does not test their difference. Changing angle or EAL changes the attenuation strength. Thick covered patches can approach a signal floor set by the uncovered area; a uniform layer has no uncovered contribution.

**Your two-slot plan**
Acquire two DIFFERENT follow-ups:
• Use both supplied EALs: 0.75 and 1.60 nm.
• Include at least one angle of 45° or more. Angles range from 0° to 60° from the normal.
• Do not repeat the baseline (1.60 nm, 0°) or duplicate a setting.
• At least one observed ratio must differ from the baseline-fitted uniform prediction by more than 3 percentage points.

**How to begin**
A useful starting plan is 0.75 nm at 0°, followed by 1.60 nm at 60°. Read both acquired ratios before fitting. You can reset the two slots if needed. The two-scan budget is a game rule, not a hardware limit.

**What changing EAL means here**
In the game, a selector supplies a second channel/transport condition with a declared EAL. A real EAL is tied to material, electron energy and geometry; it is not an arbitrary independent instrument knob. Comparisons require suitable response normalization and fixed chemistry. [R3]

### Group-meeting markup

**Fit the uniform competitor fairly**
Invert the uniform attenuation law:

$$
d=-\Lambda\cos\theta\,\ln R
$$

Calculator: d = -EAL * cos(theta) * ln(R)
For this baseline θ = 0°, so cosθ = 1 and Λ = 1.60 nm. Use the supplied R0 and natural logarithm. Keep that single fitted d fixed when predicting both follow-ups.

**Compare the LAST acquired scan**


$$
G=100\left(R_{\mathrm{observed}}-R_{\mathrm{uniform}}\right)
$$

Calculator: gap_pp = 100 * (observed_ratio - uniform_prediction)
G is a signed difference in percentage points. For an example observed ratio of 0.40 and uniform prediction of 0.25, G is +15 percentage points. It is not a 60% relative increase. Your required number depends on the actual LAST scan; keep its EAL and angle with the calculation.

**Check the model’s limiting cases**
• f = 0: there is no covered area; what should R be?
• t = 0: the overlayer has no thickness; what should R be?
• f = 1: the patchy expression must reduce to a uniform film. Evaluate it for t = Λ = 1.60 nm at 0°.

These checks reveal algebra errors without needing new measurements.

**What a good fit can establish**
The exercise accepts ratios within 1 percentage point, f within 0.025 of mapped coverage, uniform d within 0.015 nm, and the signed gap within 0.5 percentage point. Round final entries to two decimals. Flat resolved patches, fixed chemistry and supplied EALs remain assumptions. Passing does not uniquely establish every morphology, chemical molecule or crystal structure. [R3,R12]

## Floor 2 — Contamination workup

### Matched-film control traveler

**A detected element is not automatically unexpected contamination**
Carbon can appear on a reference as well as on a suspect specimen. Compare matched records before calling the suspect signal an excess. The ± entries below are independent STANDARD uncertainties (one standard uncertainty), not 95% intervals.

**Matched records**
C low-carbon reference: 0.0400 ± 0.0100.
C suspect, first low-dose scan: 0.6053 ± 0.0100.
C suspect, short repeat: 0.6120 ± 0.0100.
C suspect, post-treatment: 0.1264 ± 0.0100.
O reference: 0.230 ± 0.020.
O suspect: 0.240 ± 0.020.

These are normalized LINE responses, not atomic fractions. Carbon and oxygen use separate normalizations; do not add them to make a composition.

**Calculate the excess and its uncertainty**


$$
\Delta=x_{\mathrm{suspect}}-x_{\mathrm{reference}}
$$

Calculator: difference = suspect_response - reference_response


$$
u_{\Delta}=\sqrt{u_1^2+u_2^2}
$$

Calculator: u_difference = sqrt(u1^2 + u2^2)
x is a response and u is its standard uncertainty. For independent errors, add variances (squares), then take the square root. Shared normalization or calibration errors would require covariance terms; the game explicitly assumes independence.

**Worked example and your task**
Different example: 0.30 ± 0.02 minus 0.10 ± 0.01 gives excess 0.20 with combined uncertainty about 0.02 after rounding. For YOUR entries use the first-scan C response minus its matched reference. Preserve sample/region IDs and keep the holder closed. [R4]

### Dose-series prediction folder

**Could the beam itself create the carbon signal?**
Electron exposure can change a specimen. A short repeat series tests whether an additional change is resolved under those particular exposures. Compare first low-dose C = 0.6053 ± 0.0100 with repeat C = 0.6120 ± 0.0100.

**Use the declared comparison rule**


$$
u_{\Delta}=\sqrt{u_1^2+u_2^2}
$$

Calculator: u_difference = sqrt(u1^2 + u2^2)


$$
|\Delta|>3u_{\Delta}
$$

Calculator: abs(difference) > 3 * combined_standard_uncertainty
First calculate repeat minus first scan. Then combine the two independent standard uncertainties and compare the absolute difference with THREE times the combined uncertainty. Keep full precision for the comparison. A positive numerical change can still be too small to resolve under this rule.

**Interpret the result carefully**
A result below the threshold is not proof that the values are identical. The series cannot exclude a change during the first exposure, a different dose regime or another beam effect. It tests additional growth only over the supplied short series. [R13]

**Make a prediction you did not fit**
Use the two post-treatment Cu angles to fit f,t. Then predict Cu at EAL 0.75 nm and 45°, and carbon at normal emission:

$$
I_{\mathrm{C}}=f\left[1-\exp\!\left(-\frac{t}{1.20\,\mathrm{nm}}\right)\right]
$$

Calculator: I_C = f * (1 - exp(-t_nm / 1.20))
The 1.20 nm denominator is the supplied carbon-response length, not an instruction to set your fitted thickness equal to it. Carbon response here is normalized TOTAL response; do not subtract the reference again. Its independent review value is 0.1264 ± 0.0100. Predict it before using it as a check.

### Contamination evidence workbook

**Separate detection, excess and identity**
The calibrated spectrum supports C, O and Cu. The question here is whether the suspect differs from its matching control. For oxygen, compare 0.240 ± 0.020 with 0.230 ± 0.020 using the same independent-uncertainty rule. O can be present without a resolved excess. Neither result alone identifies a unique copper oxide.

**Did the electrical property also change?**
Treated defective pad: 250 → 80 Ω.
Untreated defective-pad control: 245 → 242 Ω.
Separate clean reference: about 40 Ω.

Calculate each pad’s after-minus-before change, then subtract the untreated change:

$$
\Delta R_{\mathrm{adj}}=\Delta R_{\mathrm{treated}}-\Delta R_{\mathrm{control}}
$$

Calculator: adjusted_change = (treated_after - treated_before) - (control_after - control_before)
A negative answer means a control-adjusted reduction. The clean 40 Ω reference is NOT the untreated control in this subtraction.

**Why the controls matter**
A concurrent reduction in residue burden and resistance supports an association. It does not isolate all possible treatment effects or prove that this residue was the sole cause. Resistance still above the clean reference and remaining residue do not support a claim of complete repair.

**What to conclude next**
Report the C excess and uncertainty, the limited repeat-series result and the oxygen limitation. A stronger follow-up uses replicated treatment/sham controls with both surface and electrical measurements. All game readings are synthetic; a mathematically correct implementation is not experimental validation of a real specimen. [R4]

## Floor 1 — Defect diagnosis

### Follow-up analysis board

**Choose a technique for the missing question**
Start with the information you still need, then consider feature size, sampling depth and specimen preparation. The capability numbers below are supplied case constraints, not universal specifications.

**Elemental surface map: AES**
The scenario supplies 8 nm lateral capability on this conductive surface. It is suitable for following a small elemental surface feature. This does not mean AES identifies a unique organic molecule or gives all buried structural information.

**Bonding states: XPS**
The available laboratory XPS spot is 10 µm. Use a suitable witness or sufficiently large representative region, references, and charge compensation if needed. Do not assume this instrument isolates a single 50 nm patch. ToF-SIMS means time-of-flight secondary ion mass spectrometry; its secondary-ion and fragment signals can add molecular evidence when interpreted with suitable references. Targeted XPS/ToF-SIMS can therefore test an organic-residue hypothesis. [R14]

**Larger particles: SEM-EDS**
Use scanning electron microscopy (SEM) morphology with energy-dispersive X-ray spectroscopy (EDS) when larger elemental features are the question and its deeper sampling is acceptable.

**Buried geometry and crystallinity: TEM**
Cross-sectional transmission electron microscopy plus electron diffraction can address local buried structure. Thin-section preparation can alter the specimen, and a small section may not represent the whole sample. No listed method automatically proves the residue’s process source. [R5,R10,R12]

### Contamination diagnosis draft

**Build a chain of evidence**
A strong diagnosis combines observations that address different questions:
1. Calibration and companion features support the elemental assignments.
2. The matched reference shows what is unexpectedly elevated.
3. C-positive, Cu-attenuated map patches locate the spatial changes.
4. Angle/EAL follow-ups test whether a surface-overlayer model explains the attenuation.
5. Dose checks and treatment controls limit alternative explanations.

**Compare the candidate hypotheses**
Does the full evidence favor surface residue, dominant nickel-rich particles, a uniform bulk alloy, or a uniquely assigned oxide? A single elemental peak is weaker evidence than the combined case. The absence of a marker outside the survey range is not evidence that its element is absent.

**Use the right level of certainty**
Area coverage is a geometric fraction, not carbon atomic fraction. Fitted overlayer thickness is not copper-film thickness. A supported contaminant class and location do not uniquely specify the molecule, process source or sole electrical-failure mechanism.

**Before submitting**
The treatment leaves some surface burden, and 80 Ω remains above the clean reference near 40 Ω. Do not report complete removal or a complete electrical cure. Select only claims that remain valid with the stated model and sampling assumptions.

### Final defect handoff folder

**Transfer the result to a new measurement setting**
A useful model predicts a reading not used to fit it. Use BOTH accepted patchy models: the pre-treatment fit from floor 3 and post-treatment fit from floor 2. Apply the SAME new setting to both: EAL Λ = 1.00 nm, emission angle 45° from normal.


$$
R_{\mathrm{patchy}}=(1-f)+f\exp\!\left(-\frac{t}{\Lambda\cos\theta}\right)
$$

Calculator: R_patchy = (1 - f) + f * exp(-t / (EAL * cos(theta)))


$$
I_{\mathrm{Cu}}(\%)=100\,R_{\mathrm{patchy}}
$$

Calculator: Cu_percent = 100 * patchy_ratio
Use each model’s own f and t. Enter the PRE copper result as a percentage. Then report the post-minus-pre change in percentage points:

$$
\Delta I_{\mathrm{Cu}}(\mathrm{pp})=100(R_{\mathrm{post}}-R_{\mathrm{pre}})
$$

Calculator: change_pp = 100 * (post_ratio - pre_ratio)

**Worked example with different values**
If an example model predicted ratios 0.30 before and 0.80 after, the entries would be PRE = 30% and change = +50 percentage points. That is different from the relative percentage increase. Your case needs its own fitted values.

**Your final handoff**
State the supported contamination class, its location, the confidence level and the next confirmation test. Keep sample IDs, settings, units and references with the report. Explain which unknowns remain: exact molecule, unique process source, full bulk composition and sole electrical cause.

**Finish the investigation**
After approval, leave through the lobby’s front exit to clock out. The door gate is fictional game progression; real laboratory egress never depends on an analysis result.

## References

See `REFERENCES.md` and the in-game Scope & science desk. The added R14 source describes complementary ToF-SIMS: https://www.phi.com/techniques/tof-sims.html

