# Worked answers for the current question set

Project implementation 4.10.0. Source question set is Worked Answers.pdf, VH-Cu-17 Case Guide v4.7.1. Final numeric entries accept at most two decimal places. Keep full precision in intermediate calculations.

## Floor 7 — Trace the Auger electron

### 1. How is an Auger electron ejected, and what is this transition called?

The primary beam creates a K-shell vacancy. An L-shell electron fills it and transfers energy to another L-shell electron, which is ejected. Select the nonradiative relaxation process and KLL.

### 2. What is the Auger electron’s kinetic energy? What is the ionization threshold?

Enter 920 eV for kinetic energy and 1,000 eV for the supplied ionization threshold. The toy whole-state energies give 1000 − 80 = 920 eV.

### 3. If 40% of vacancies decay by emitting X-rays, what fraction decay by emitting an Auger electron?

Enter 0.60. The two probabilities sum to one, so 1 − 0.40 = 0.60.

### 4. Raise the beam energy from 3,000 to 3,500 eV. Does the Auger line move?

Choose the approximately fixed Auger energy. Both beam settings can create the vacancy, while the same atomic states retain the same energy difference.

### 5. In XPS, what does the photon eject directly?

Choose direct photoelectron emission by the photon. Auger emission may follow relaxation of the new vacancy.

## Floor 6 — Set the analyzer angle

### 1. An Auger electron starts 3.20 nm below the surface. Its inelastic mean free path (IMFP) is 1.60 nm. What fraction of electrons from this depth escape without inelastic loss at 0° and 60° from the surface normal?

Enter 0.14 at 0° and 0.02 at 60°. The paths are z/cos(theta), giving probabilities exp(−2) and exp(−4). The PDF omits the first angle in the question text. Its answer specifies 0°.

### 2. At each angle, what depth accounts for 95% of the detected signal?

Enter 4.79 nm and 2.40 nm at 0° and 60°. Use D95 = −lambda*cos(theta)*ln(0.05).

### 3. Which angle gives more weight to the surface?

Choose 60° from the normal. The longer escape path suppresses deeper contributions more strongly.

### 4. What does the 95% depth tell you about the detected signal?

Choose the cumulative interpretation. 95% of the modeled detected signal originates above that depth, with 5% below it.

### 5. Can you always use the IMFP in place of the effective attenuation length (EAL)? What should you check if the film is rough?

Choose no for universal IMFP/EAL substitution. On rough films, revisit local emission angles and the flat-surface model. Elastic scattering and geometry affect the applicable EAL.

## Floor 5 — Identify the spectral lines

### 1. What gain and offset fit the calibration standards? Does the unused standard pass?

Gain is 1.012 and offset is 6 eV. A final gain entry of 1.01 is accepted, but retain 1.012 in calculations. The unused standard residual is +0.40 eV, which passes the ±0.5 eV rule.

### 2. Which elements are supported by the calibrated scan? Which two lines confirm Cu?

Select carbon (C), oxygen (O) and copper (Cu). Enter companion energies 776 and 840 eV, in either order. Correct displayed energies with (displayed − 6)/1.012. The corrected markers are 272, 510, 776, 840 and 920 eV. Ni and Fe lack their reference groups. Si remains undetermined because its marker is outside the survey.

### 3. A feature moves by 500 eV when the beam energy rises by 500 eV. What is it?

Select a primary-beam energy-loss feature. Enter a shift ratio of 1 and a beam-energy loss of 1,200 eV.

### 4. After sensitivity correction, what is the C-to-Cu response ratio?

Enter 2.40. The corrected ratio is (180/0.25)/(300/1.00).

### 5. Can the instrument resolve two lines 6 eV apart?

Enter total Gaussian FWHM 3.61 eV and select yes. The unrounded sqrt(3² + 2²) gives the exercise threshold 1.5W ≈ 5.41 eV, below the 6 eV separation.

## Floor 4 — Map the residue

### 1. Which probes can recover at least 90% of the signal at the center of the 50 nm stripe?

Select both 20 nm and 35 nm as qualifying probes. Leave 50 nm and 85 nm unchecked. Acquire the map using either passing probe. Their center responses are about 99.68% and 90.74%.

### 2. Which tiles have both low Cu and elevated C?

Select tiles 1, 2, 4, 7, 8 and 9. At the stated constant beam current, divide counts by dwell time in seconds. Both normalized Cu/reference < 0.40 and C rate > 25 counts/s must hold.

### 3. What fraction of the mapped area is covered, and how is the coverage distributed?

Enter 0.70 and select nonuniform overlayer coverage. The covered tiles occupy 14 of 20 square micrometers. The area sums are working values and do not need separate form entries.

### 4. What is the SNR at one second? How long does it take to reach SNR 5?

Enter SNR 2, known-background dwell 6.25 s and measured-background dwell 11.25 s per scan. Two equal-dwell scans take 22.50 s in total. Independent background measurement adds variance.

### 5. What limits longer scans, and what does reaching SNR 5 tell you?

Select dose, damage, drift and acquisition time. Select counting precision under the stated background model. A concentration detection limit needs additional sample and instrument information.

## Floor 3 — Test the surface models

### 1. Which two follow-up scans use both EALs, include a high angle and avoid repeating the baseline?

One valid acquisition order is 0.75 nm EAL at 0°, followed by 1.60 nm EAL at 60°. Other plans may pass if they use both EALs, include an angle of at least 45°, avoid the baseline and separate the tested models.

### 2. Which surface model fits the map and baseline? What are its coverage and thickness?

Choose a patchy overlayer. Enter coverage 0.70 and thickness 2.40 nm on covered patches. The uncovered 30% contributes its full substrate signal.

### 3. Can the uniform model predict both follow-ups? What is the gap on your last scan?

Choose no for the valid example plan. Enter +12.67 percentage points if the last scan is 1.60 nm at 60°, or +14.11 if it is 0.75 nm at 0°. Other settings use their own last-scan gap. The baseline-fitted uniform thickness is about 1.25575 nm as an intermediate calculation. Keep it unrounded when predicting the last scan.

### 4. What Cu fraction survives with zero coverage, zero thickness, or full coverage one EAL thick at normal emission?

Enter 1, 1 and 0.37 for zero coverage, zero thickness and a fully covered one-EAL layer at normal emission. The final transmission is exp(−1).

### 5. What does the comparison tell you about the surface?

Choose a conditional model-dependent fit supported over the tested uniform competitor. EAL, geometry, patch shape and molecular identity still limit the interpretation.

## Floor 2 — Audit the treatment

### 1. What coverage and thickness fit the two treated-pad Cu scans? What readings does the fit predict for the unused checks?

Enter coverage 0.20, patch thickness 1.20 nm, withheld Cu prediction 82.08% and carbon prediction 0.13 as a fraction. At 60°, transmission through a patch is the square of its normal-emission value.

### 2. Which differences exceed three standard uncertainties? What are the first carbon excess and its standard uncertainty?

Select only First low-dose C scan minus matched reference exceeds 3u. Leave repeat C and O comparisons unchecked. Enter excess 0.57 and standard uncertainty 0.01. Use unrounded u ≈ 0.01414 for decisions. The differences are 0.5653, 0.0067 and 0.010. Their respective 3u thresholds are about 0.04243, 0.04243 and 0.08485.

### 3. Did repeat scans show measurable carbon growth? Can you identify a copper oxide from the oxygen signal?

Choose no additional carbon growth resolved in the short repeat series. Changes during the first exposure remain possible. Choose oxygen detected, with unresolved excess and chemical identity. The data do not establish a unique copper oxide.

### 4. How much did resistance change after accounting for the untreated pad?

Enter −167 ohms. The calculation is (80 − 250) − (242 − 245) = (−170) − (−3).

### 5. What did the treatment show, and what would test whether it caused the changes?

Select the limited interpretation that surface burden and resistance decreased while source and cause remain uncertain. Choose randomized, replicated treatment/sham controls with paired AES and resistance measurements. The mathematical checks establish implementation verification.

## Floor 1 — Submit the case report

### 1. Which claims belong in the case report?

Select A, C and E. The energy scale required calibration, the map and follow-ups support patchiness within the model, and concurrent surface/electrical changes leave the cause unresolved.

### 2. At an EAL of 1.00 nm and 45°, what Cu signal do you predict before treatment? How much higher is it afterward?

Enter pre-treatment Cu 32.35% and post-minus-pre increase +51.31 percentage points. The post-treatment prediction is 83.66% at the same setting.

### 3. Which instrument would you use for each remaining measurement?

Select AES for the conductive 50 nm surface feature using the supplied 8 nm capability, high-resolution XPS for bonding states on a suitable large region, SEM-EDS for larger-particle morphology/composition, and cross-sectional TEM with electron diffraction for buried geometry/local crystallinity.

### 4. What is on the pad, and where is it?

Choose carbon-rich surface residue in patches above the copper film. The combined evidence is unexpected C excess, carbon-rich/Cu-attenuated map regions and angle-dependent attenuation.

### 5. How specific can your diagnosis be, and what would you measure next?

Choose residue class and distribution only. Select reference comparisons with targeted XPS or ToF-SIMS, alongside process and electrical controls. Exact molecule, source and electrical causation require additional evidence.
