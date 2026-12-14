# Escape from Vivian Hall

Team Members: Alysa Phattanaphibul, Andrew Kim, Chloe Isabella Tsang, Bing-Hung (Eric) Chung

## Installation and gameplay instructions

See [How to install and run the game](RUNNING_THE_GAME.md)
for setup, controls, and troubleshooting.

## I. OVERVIEW (ALYSA)

Auger electron spectroscopy (AES) is a powerful surface analysis technique used to elementally characterize thin films. It relies on high-energy primary electrons that irradiate the core electron of a sample, releasing a transition energy that ejects a second bound electron, known as an Auger electron. Each Auger electron has a characteristic kinetic energy that can be used for identification of elements present near the film surface.

AES is sensitive to the top few nanometers of a sample because electrons located deeper in a material are more likely to lose energy before being measured. This attenuation limits how deeply AES can probe, but it also provides a way to estimate the thickness of a thin surface layer. To better understand the capabilities and limitations of AES, Escape from Vivian Hall explores the following scientific problem: **how does electron escape depth, emission angle, and spectral resolution affect the reliability of elemental identification and thin-film thickness estimates?** In Escape from Vivian Hall, users will learn how to choose measurement conditions, interpret simulated Auger spectra, and use changes in peak intensity to diagnose surface contamination and estimate its thickness.

## II. INTRODUCTION (ALYSA)

In typical AES setups, an electron gun directs a focused beam of high-energy primary electrons towards a sample [1]. Then, a cylindrical mirror analyzer (CMA) uses an electric field to direct electrons within a narrow range of kinetic energies towards the detector. The analyzer voltage is also varied by sweeping different energies to scan electrons ranging in kinetic energies from 10-2000eV. Finally, the detector measures the electron intensity at each energy, and the characteristic Auger peak energy can be used to identify surface elements. An image of the apparatus is pictured in Figure 1.

![Auger electron spectroscopy apparatus](fig1.webp)

*Figure 1: Auger electron spectroscopy apparatus [2].*

Primary electrons can strike a core electron, ejecting it from the atom to create a vacancy. In turn, a higher-shell electron drops down to fill this vacancy, and the energy released from this transition is transferred to a second bound electron. If a sufficient amount of energy is transferred to this second electron, it is then ejected from the atom as an Auger electron. For example, in a $KL_1L_{2,3}$ transition, as depicted in Figure 2, the initial vacancy is in the K shell, an $L_1$ electron fills the vacancy, and an $L_{2,3}$ electron is emitted as an Auger electron.

![Diagram of the Auger transition](fig2.webp)

*Figure 2: Diagram of KL₁L₂,₃ Auger transition [3].*

The kinetic energy of an Auger electron follows conservation of energy principles. Filling the K-shell vacancy releases approximately $E_K-E_{L_1}$ of energy, and removing the $L_{2,3}$-shell electron requires energy $E_{L_{2,3}}$. Using a simplified orbital-energy model, Equation (1) demonstrates that the remaining energy is available as kinetic energy expressed through the Auger electron:

**(1)**

```math
E_{\mathrm{Auger}} \approx E_K-E_{L_1}-E_{L_{2,3}}-\phi
```

where $E_K$, $E_{L_1}$, and $E_{L_{2,3}}$ are the binding energies of the levels involved and $\phi$ is the spectrometer work function [3]. The spectrometer work function denotes the energy required to bring an electron from the Fermi to vacuum level. In this way, the primary electron beam supplies the energy required to create the initial vacancy, while the relaxation process determines the Auger electron’s kinetic energy. Since binding energies depend on the element, each Auger transition produces a characteristic kinetic energy.

AES is a surface-sensitive technique because electrons positioned deeper in the sample must travel farther to reach the sample surface, and are thus more likely to lose energy through inelastic scattering. Typical Auger electrons have kinetic energies ranging from 30-2500eV, with material-dependent inelastic mean free paths $\lambda$ of about 0.2-2nm. Therefore, the measured Auger signal comes predominantly from near-surface atoms, typically 0.5-5nm from the surface [3]. In a straight-line transport model, the probability of escaping without inelastic energy loss given by Equation (2):

**(2)**

```math
P(z,\theta)=\exp\left[-\frac{z}{\lambda\cos\theta}\right]
```

where $z$ is the electron depth and $\theta$ is the emitted angle from the surface normal [4]. The detected Auger line consists of contributions from electrons generated over a range of depths. For instance, if electrons are generated uniformly with depth in the model, the depth above which 95% of the detected signal originates is:

**(3)**

```math
D=-\lambda\cos\theta\ln(0.05)\approx 3\lambda\cos\theta
```

According to Equation (3), at normal emission this depth is approximately $3\lambda$. For larger angles from the surface normal, the same starting depth would correspond to a farther travel path, therefore the detected signal gives more weight to atoms closer to the sample surface. For quantitative attenuation measurements, an effective attenuation length (EAL) is typically utilized to account for elastic scattering effects on the measured signal. The local emission angle also depends on surface roughness due to variation in the surface normals [3].

An electron energy analyzer measures the detected signal $N(E)$ as a function of kinetic energy to form an AES spectrum. The resulting plot is typically displayed as the first derivative $dN(E)/dE$ so that Auger peaks are easier to distinguish from secondary or scattered electrons. The peak energy values are used for elemental identification by comparing it to reference spectra. In the derivative spectrum, the vertical distance between peak minimum and maximum denotes the peak-to-peak intensity, providing quantitative estimates of surface composition. Figure 3 shows an example of an Auger spectrum of a Molybdenum sample contaminated with Oxygen and Carbon.

![Auger spectrum of a Mo sample contaminated with oxygen and carbon](fig3.webp)

*Figure 3: Auger spectrum of a Mo Sample contaminated with O and C [2].*

An AES map is a two-dimensional image that maps the signal intensity of elements at various positions. As an example, Figure 4 shows an AES map of a contaminated film with its corresponding AES spectra and scanning electron microscope (SEM) image.

![AES map with corresponding spectra and SEM image of an Al defect](fig4.webp)

*Figure 4: AES map with corresponding AES spectra and SEM image of Al defect*

To generate these maps, the electron beam is moved across the sample surface to scan the intensity of a selected Auger line at each location, with the resulting elemental map showing where the signal is stronger or weaker and how much of a surface is covered. For such measurements, collecting a greater number of counts is beneficial for capturing weaker signals, especially when the surface feature is similar to the beam spot size.

Weaker substrate signals in a particular area could indicate the presence of a surface layer or defect. Since electrons emitted by the substrate must also pass through that layer, energy loss would affect the characteristic Auger feature. For a flat surface with patches of uniform thickness $t$ covering a fraction $f$ of the analyzed area, the normalized substrate signal can be modeled as depicted in Equation (4):

**(4)**

```math
\frac{I}{I_0}=(1-f)+f\exp\left(\frac{-t}{\Lambda\cos\theta}\right)
```

where $I_0$ is the bare-substrate signal measured under the same conditions and $\Lambda$ is the EAL for the substrate electrons traveling through the overlayer [6]. The uncovered area reflects the full substrate signal, and the covered area denotes the attenuated signal. A continuous overlayer corresponds to $f=1$. A single attenuation measurement can be consistent with multiple combinations of coverage and thickness. Furthermore, elemental maps can be used to provide spatial evidence of coverage, while measurements at different emission angles or electron attenuation lengths can be utilized to test whether a proposed surface model predicts how the substrate signal changes.

## III. METHODS (ANDREW)

Escape from Vivian Hall is an escape room-style interactive 3D game that teaches AES through investigation and analysis of a contaminated sample. The player acts as a PhD student studying a copper contact and must complete seven floors of laboratory challenges. The game contains 35 questions related to AES and supported by evidence found in notebooks, papers, spectra, instrument records, and laboratory objects. The objective of the game is to clear all questions throughout each of the 7 floors within the 2 hour time limit, before the principal investigator (PI) arrives.

Floor 7 introduces Auger transitions and electron energy calculations. Floor 6 explores electron escape probability and information depth. Floor 5 addresses energy calibration, elemental identification, and peak broadening. Floor 4 examines probe size, surface coverage, and counting statistics. Floor 3 uses models to estimate contamination thickness and distinguish film coverage and uniformity. Floor 2 evaluates treatment results, controls, beam exposure, and measurement uncertainty. Floor 1 produces a final diagnosis and a plan for future measurements.

To launch the game, download the complete project from the GitHub repository, download the ZIP file, then extract the folder. Install the standard edition of Godot 4, open its Project Manager, select Import, and choose the extracted project.godot file. Select Import & Edit, wait for the assets to finish importing, and press F5. If Godot requests a main scene, select scenes/Main.tscn. The project.godot file must remain beside the scripts, scenes, data, and assets folders. All testing and documentation is completed with Godot 4.7.2 using the Compatibility renderer.

In the game, players move using ”WASD”, look around with the mouse, sprint by holding ”Shift”, and jump using ”Space”. Pressing “E” interacts with evidence, doors, and elevator controls, while “Esc” or “M” releases or captures the cursor. For additional features, a personal notebook opens with “N”, the calculator with “F2”, the Building Access panel with “B”, and the flashlight with “F”. On each floor, players are required to collect three pieces of evidence and answer five questions, and completing all of the questions unlocks the next floor through the elevator. After the final report is accepted, the player is able to use the lobby exit to finish. The two hour countdown tracks the time until the PI arrives, including time spent reading, calculating, and moving between floors. The “Pause” button stops the countdown and covers the evidence. Each question will track the number of incorrect inputs, where a third incorrect check on a question reveals a clue. The progress will save automatically throughout the course of the game.

The questions require a mix of numerical answers, select-all-that-apply options, and choices of follow-up measurements. For example, numerical inputs include electron energies, depths and thicknesses, emission angles, counting rates, and acquisition times associated with the given information and experiments. Other inputs, such as surface coverage, are generally entered as a fraction between zero and one, while signal ratios are dimensionless. Thus, the user should follow each question’s instructions when entering certain values. The final answers may be rounded to two decimal places, with full precision expected to be retained during calculations. The calculator and “Scope & Science” workspaces provide adjustable parameters for exploring the equations alongside the fixed investigation.

The quantitative results depend on the assumptions built into the models. Depth sensitivity depends on electron transport length and emission angle, energy resolution depends on intrinsic and instrumental broadening, and spatial resolution depends on the probe response relative to the feature size. Counting precision depends on signal rate, background, and acquisition time, while thickness estimates depend on the assumed geometry, attenuation length, and reference normalization. The game uses example data and simplified measurement conditions. However, many aspects, such as surface roughness, charging, beam damage, composition gradients, and instrumental drift can affect real measurements and are taken into consideration. Ultimately, the final report requires the identifying of a specific contamination source and requires additional evidence for analysis and distribution.

## IV. RESULTS (ERIC)

The AES escape room was evaluated using analytical predictions and independent numerical calculations for a synthetic carbon-contaminated copper specimen. The results quantify surface sensitivity, measurement resolution, counting statistics, and contamination reconstruction.

### A. Electron Escape Probability and Information Depth

Using the straight-line attenuation model introduced in Section II, an electron generated at a depth of 3.20 nm with an IMFP of 1.60 nm has an escape probability of 13.53% at normal emission and 1.83% at 60° from the surface normal. The corresponding 95% information depth, $D_{95}=-\lambda\cos\theta\ln(0.05)$, decreases from 4.793 to 2.397 nm. Thus, increasing the emission angle to 60° halves the information depth under the assumed model, shown in Figure 5.

![Calculated electron escape probability versus generation depth](fig5.webp)

*Figure 5: Calculated electron escape probability versus generation depth for an IMFP of 1.60 nm at normal 60° emission.*

### B. Energy and Spatial Resolution

The synthetic analyzer calibration follows $E_{\mathrm{display}}=gE_{\mathrm{true}}+b$. Two reference energies of 500 and 1500 eV, displayed at 512 and 1524 eV, yield $g=1.012$ and $b=6$ eV. A separate reference has a residual of 0.4 eV, within the specified tolerance of ± 0.5 eV. Calibrated derivative features and companion groups support the C, O, and Cu assignments. For Gaussian intrinsic and instrumental widths of 3 and 2 eV, respectively, the combined FWHM is:

**(5)**

```math
W_{\mathrm{total}}=\sqrt{W_{\mathrm{int}}^2+W_{\mathrm{inst}}^2}=3.606
```

Two equal synthetic peaks separated by 6 eV satisfy the exercise-specific separation criterion of $1.5W_{\mathrm{total}}$. This is not a universal spectral resolution criterion. For a 50 nm stripe, Gaussian probe widths of 20 and 35 nm satisfy the specified 90% centerresponse criterion, whereas widths of 50 and 85 nm do not, as seen in Figure 6. The calculated center response 1 for the 35 nm probe is 90.74%. Exposure-normalized elemental mapping identifies 14 of 20 µm² as contaminated, corresponding to 70% area coverage.

![Gaussian-convolved response of a 50 nm stripe for four probe widths](fig6.webp)

*Figure 6: Gaussian-convolved response of a 50 nm stripe for four probe widths. The horizontal line denotes the exercise-specific center-response threshold. Figure from the project validation materials.*

### C. Counting Statistics

For net signal and background rates of 20 and 80 counts/s, respectively, the known-background Poisson model gives $\mathrm{SNR}=r_s\sqrt{\tau}/\sqrt{r_s+r_b}$. A target SNR of 5 requires 6.25 s, shown in Figure 7. When the background is measured independently with equal dwell, the denominator becomes $r_s+2r_b$, increasing the required dwell to 11.25 s per acquisition, or 22.50 s total excluding overhead. These values quantify the additional counting time required by background uncertainty rather than a universal concentration detection limit.

![Known-background Poisson SNR versus acquisition time](fig7.webp)

*Figure 7: Known-background Poisson SNR versus acquisition time at the specified count rates.*

### D. Quantitative Surface Contamination Analysis

Using the patchy-overlayer model introduced in Section II, with coverage of $f=0.70$, thickness $t=2.40$ nm and illustrative $\mathrm{EAL}\Lambda=1.60$ nm, the normalized Cu intensity is:

**(6)**

```math
R=(1-f)+f\exp[-t/\Lambda\cos\theta]
```

At normal emission, $R_0=0.456191$. A uniform film of thickness $-\Lambda\ln R_0=1.25575$ nm produces the same ratio [7, 9, 10]. At 60°, however, the patchy model predicts 0.334851 while the uniform model predicts 0.208110, a difference of 12.67 percentage points in Figure 8. Together with the area coverage from mapping, the angle-dependent signal supports the patchy model among the two tested hypotheses. For two observations at the same EAL and at 0° and 60°, setting $q=\exp(-t/\Lambda)$ gives $q=(1-R_{60})/(1-R_0)-1$. The thickness and coverage follow from $t=-\Lambda\ln q$ and $f=(1-R_0)/(1-q)$. Post-treatment inversion recovers approximately 20% coverage and 1.20 nm thickness (Table 1).

*Table 1: Synthetic contamination parameters before and after treatment.*

| Parameter | Before | After | Reduction |
|---|---:|---:|---:|
| Coverage | 70% | 20% | 71.4% |
| Thickness (nm) | 2.40 | 1.20 | 50.0% |

![Predicted substrate intensity for patchy and matched uniform overlayers](fig8.webp)

*Figure 8: Predicted substrate intensity for patchy and matched uniform overlayers as a function of emission angle.*

The matched-control carbon excess is $0.6053-0.0400=0.5653$, with combined standard uncertainty 0.01414, corresponding to approximately 39.97 standard uncertainties. The short-repeat carbon change and oxygen difference correspond to 0.474 and 0.354 standard uncertainties, respectively, below the specified three-standard-uncertainty criterion. These observations support carbon-rich patchy surface residue, but do not establish its molecular identity or source. Residual contamination remains after treatment.

### E. Numerical verification

The supplied validation records contain 11 baseline comparisons, five scope checks and seven diagnostic checks. Independent methods include numerical integration, Gaussian convolution, explicit Poisson moments, area averaging and inversion. All 23 recorded absolute errors are within their respective specified tolerances. Representative comparisons are summarized in Table 2.

The agreement establishes numerical consistency under the simplified model assumptions. Because the observations and attenuation parameters are synthetic, it does not establish independent experimental accuracy for a real carbon–copper system.

*Table 2: Selected reference and independent numerical results from the supplied validation CSV files. Errors and tolerances are numerical, not measurement uncertainties.*

| Quantity | Reference | Independent | Absolute error |
|---|---:|---:|---:|
| Escape probability, 0° | 0.135335 | 0.135335 | 2.50 × 10⁻¹⁶ |
| Escape probability, 60° | 0.018316 | 0.018316 | 2.43 × 10⁻¹⁷ |
| FWHM (eV) | 3.605551 | 3.605551 | 8.88 × 10⁻¹⁶ |
| Stripe center response | 0.907434 | 0.907434 | 3.33 × 10⁻¹⁶ |
| Patchy intensity | 0.456191 | 0.456191 | 3.89 × 10⁻¹⁶ |
| Recovered coverage | 0.200000 | 0.200000 | 7.93 × 10⁻⁸ |
| Recovered thickness (nm) | 1.200000 | 1.199999 | 5.30 × 10⁻⁷ |

## V. DISCUSSION (CHLOE)

### A. Physical Model Limitations

The application demonstrates the quantitative interpretation of AES measurements for surface contamination analysis. However, several simplifying assumptions limit the direct applicability of its models to experimental conditions.

The exponential attenuation model assumes straight-line electron trajectories and a uniform inelastic mean free path (IMFP). In practice, elastic scattering alters electron trajectories and affects measured signal intensities, while the IMFP depends on electron kinetic energy and material composition [7, 8]. An effective attenuation length (EAL) is therefore more appropriate for quantitative overlayer thickness determination, as it accounts for elastic scattering effects within a specified experimental geometry [9, 10]. The attenuation parameters used in the application are illustrative rather than experimentally calibrated for the carbon–copper system.

The contamination model further assumes a planar surface with either a continuous overlayer or discrete patches of uniform thickness. Surface roughness, compositional variations, and nonuniform contamination thickness may introduce deviations from ideal attenuation behavior. Additionally, a single substrate intensity measurement cannot uniquely distinguish a thin continuous film from a thicker, partially covering overlayer. Angle-dependent measurements reduce this ambiguity, although uncertainties in attenuation length and surface morphology remain [9, 10].

### B. Experimental Limitations

The application approximates instrumental energy broadening and spatial beam response using Gaussian distributions. Experimental Auger spectra, however, may exhibit overlapping peaks, background contributions, and non-Gaussian line shapes. Overlapping transitions complicate quantitative analysis because the derivative peak-to-peak amplitude is not necessarily additive [11].

The counting statistics model assumes Poisson-distributed counts and stable measurement conditions, under which the signal-to-noise ratio increases approximately with the square root of acquisition time. However, prolonged electron irradiation may induce compositional changes, including electron-stimulated desorption and oxide reduction [12]. Insulating samples may also experience surface charging, shifting or distorting measured Auger features [12, 13]. Consequently, improved counting statistics do not necessarily translate into improved experimental accuracy.

### C. Comparison with Competing Characterization Techniques

AES combines high surface sensitivity with high lateral spatial resolution, making it particularly suitable for localized surface contamination analysis.

X-ray photoelectron spectroscopy (XPS) provides complementary elemental and chemical-state information through characteristic photoelectron binding energies. Although AES can also provide chemical-state information, XPS is generally advantageous for investigating oxidation states and bonding environments. Both techniques are subject to similar electron transport limitations [7, 9].

Scanning electron microscopy combined with energy-dispersive X-ray spectroscopy (SEM-EDS) provides complementary morphological and elemental information. However, its larger signal-generation volume limits its sensitivity to ultrathin surface contamination compared with AES [5, 14].

For the carbon–copper system investigated in the application, AES is therefore particularly suitable for determining the spatial distribution and thickness of surface contamination, while XPS could provide complementary chemical-state information and SEM-EDS could characterize the underlying substrate.

### D. Future Improvements

The application relies on synthetic experimental data. Agreement between computational predictions and analytical calculations establishes mathematical consistency but does not independently demonstrate experimental accuracy.

Future improvements could incorporate experimentally measured Auger spectra, material-specific EAL values, and more realistic spectral line shapes. Measurements of reference samples with independently determined overlayer thicknesses and surface coverage would enable direct experimental validation of the reconstructed contamination parameters.

Further improvements could account for surface roughness, elastic scattering, and finite analyzer acceptance angles. Propagating uncertainties in attenuation length, emission angle, surface coverage, and measured intensity would also provide more realistic confidence intervals for reconstructed film thicknesses.

Incorporating these improvements would extend the application beyond an educational demonstration toward a more experimentally representative tool for quantitative surface characterization.

## VI. REFERENCES

**[1]** S. Hofmann, *Auger- and X-Ray Photoelectron Spectroscopy in Materials Science: A User-Oriented Guide* (Springer, Berlin, Heidelberg, 2013). https://doi.org/10.1007/978-3-642-27381-0. Springer Nature Link

**[2]** B. E. Murphy, “The physico-chemical properties of fullerenes and porphyrin derivatives deposited on conducting surfaces,” Ph.D. thesis, Trinity College Dublin, 2014, Sec. 2.1, Figs. 2.2 and 2.3. https://www.maths.tcd.ie/~bmurphy/thesis/thesisse1.html. maths.tcd.ie

**[3]** D. R. Baer and S. Thevuthasan, “Characterization of thin films and coatings,” in *Handbook of Deposition Technologies for Films and Coatings: Science, Applications and Technology*, 3rd ed., edited by P. M. Martin (William Andrew, 2010), pp. 749–864, Sec. 16.5.1, Fig. 16.42 and Eq. (16.6). PNNL

**[4]** R. P. Gunawardane and C. R. Arumainayagam, “Auger electron spectroscopy,” in *Handbook of Applied Solid State Spectroscopy*, edited by D. R. Vij (Springer, New York, 2006), pp. 451–483. Chapter PDF. Springer Nature Link

**[5]** Eurofins EAG Laboratories, *Auger Electron Spectroscopy (AES) Services*, technique note M-062522 (2022), Fig. 2. Technique note. eag.com

**[6]** T. L. Alford, L. C. Feldman, and J. W. Mayer, *Fundamentals of Nanoscale Film Analysis* (Springer, New York, 2007), Chap. 6. https://doi.org/10.1007/978-0-387-29261-8. Springer Nature Link

**[7]** A. Jablonski and C. J. Powell, “Relationships between electron inelastic mean free paths, effective attenuation lengths, and mean escape depths,” *J. Electron Spectrosc. Relat. Phenom.* **100**, 137–160 (1999). https://doi.org/10.1016/S0368-2048(99)00044-4. sciencedirect.com

**[8]** M. P. Seah and W. A. Dench, “Quantitative electron spectroscopy of surfaces: A standard data base for electron inelastic mean free paths in solids,” *Surf. Interface Anal.* **1**, 2–11 (1979). https://doi.org/10.1002/sia.740010103. analyticalscience-journals.onlinelibrary.wiley.com

**[9]** A. Jablonski and C. J. Powell, “Effective attenuation lengths for quantitative determination of surface composition by Auger-electron spectroscopy and X-ray photoelectron spectroscopy,” *J. Electron Spectrosc. Relat. Phenom.* **218**, 1–12 (2017). https://doi.org/10.1016/j.elspec.2017.04.008. sciencedirect.com

**[10]** P. J. Cumpson and M. P. Seah, “Elastic scattering corrections in AES and XPS. II. Estimating attenuation lengths and conditions required for their valid use in overlayer/substrate experiments,” *Surf. Interface Anal.* **25**, 430–446 (1997). [https://doi.org/10.1002/(SICI)1096-9918(199706)25:6&lt;430::AID-SIA254&gt;3.0.CO;2-7](<https://doi.org/10.1002/(SICI)1096-9918(199706)25:6%3C430::AID-SIA254%3E3.0.CO;2-7>). Wiley Online Library

**[11]** J. K. O. Asante, W. D. Roos, and M. F. Maritz, “Quantification from overlapping Auger peak-to-peak heights,” *Surf. Interface Anal.* **31**, 856–861 (2001). https://doi.org/10.1002/sia.1115. Academia

**[12]** G. U. Pignatel and G. Queirolo, “Electron and ion beam effects in Auger electron spectroscopy on insulating materials,” *Radiat. Eff.* **79**, 291–303 (1983). https://doi.org/10.1080/00337578308207412. PMC

**[13]** M. Sato, S. Shirai, Y. Seyama, and T. Itakura, “Analysis of insulating materials and deep interfaces by Auger electron spectroscopy,” *Fujitsu Sci. Tech. J.* **46**, 257–262 (2010). aaltodoc.aalto.fi

**[14]** C. R. Thurber, “Exploring the differences in spatial resolution between Auger and EDS elemental mapping,” *Microsc. Microanal.* **24** (Suppl. 1), 1068–1069 (2018). https://doi.org/10.1017/S1431927618005822.

## Author contributions

| Member | Contribution |
|---|---|
| Andrew Kim | App development and coding, methods section of documentation |
| Alysa Phattanaphibul | App development, video editing, overview and introduction of documentation |
| Chloe Isabella Tang | Results section of documentation |
| Bing-Hung Chung | Discussion section of documentation |

## Additional Files

[LaTeX report source](docs/report/)

[Download the final report](docs/report/MASC534_FinalProject.pdf)
