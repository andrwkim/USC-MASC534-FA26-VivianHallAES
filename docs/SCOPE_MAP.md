# Five topic areas / contamination case 4.0.0

All five scope areas remain linked on every floor. The first five required AES
lessons are unchanged. The final two now apply validation, uncertainty and competing
methods directly to contamination diagnosis. See [CONTAMINATION_CASE.md](CONTAMINATION_CASE.md).

## Floor 7 / Physical principles

**Research question:** How is the emitted electron created, and why does its energy identify an electronic transition?

**Main scope:** Physical principles

- **Physical principles:** Core ionization is followed by nonradiative relaxation. Use total-state energy conservation, EK=Ei−Ef, with one specified energy reference.
- **Quantitative interpretation:** Infer a transition family and toy kinetic energy; do not treat these toy energies as measured copper binding energies.
- **Performance limits:** Excitation must be energetically possible; beam energy alone does not determine useful intensity, branching or damage.
- **Validation and limitations:** The toy states omit real multiplet structure and relaxation details. Compare the physical event, not just a peak number.
- **Competing techniques:** Conventional XPS measures directly photoemitted electrons after photon absorption; Auger relaxation can also create lines in an XPS spectrum. [R10,R11]

**Next:** Carry the signal-generation explanation into a seven-floor investigation of an unknown copper-film surface condition.

## Floor 6 / Signal and depth

**Research question:** What depth region contributes to the measured AES signal?

**Main scope:** Physical principles; quantitative interpretation

- **Physical principles:** Straight-line survival follows P=exp[−z/(λ cosθ)]; the angle is from the normal.
- **Quantitative interpretation:** Integrate the normalized depth distribution to obtain D95. In this model 5% of the contribution remains deeper than D95.
- **Performance limits:** Increasing the angle from normal reduces the normal depth sampled; this is depth sensitivity, not better lateral resolution.
- **Validation and limitations:** A rough surface has a distribution of local normals. One nominal cosθ cannot generally describe it; revisit morphology, angular acceptance and transport.
- **Competing techniques:** AES and XPS are electron-escape-weighted surface probes. A bulk-weighted SEM-EDS measurement answers a different sampling-depth question. [R2,R3,R5]

**Next:** Case link: use depth weighting to distinguish evidence for a surface layer from an unsupported claim about the entire film bulk. Use the surface-weighted interpretation when assigning the pad spectrum.

## Floor 5 / Energy resolution

**Research question:** Can the instrument distinguish and correctly locate the candidate spectral features?

**Main scope:** Performance limits; quantitative interpretation

- **Physical principles:** Use Edisplay=g Etrue+b for scale correction; independent Gaussian variances add for the separate broadening exercise.
- **Quantitative interpretation:** Use companion groups and matched response factors. Check g and b against a third standard excluded from the fit.
- **Performance limits:** Calibration error and peak broadening are separate. Counts, peak shape and background affect separation; the 1.5-FWHM rule is only the stated heuristic.
- **Validation and limitations:** The holdout standard tests affine consistency over the example range. Passing it does not establish every analyzer condition, element or line shape.
- **Competing techniques:** XPS adds photoelectron binding-energy and chemical-state evidence. AES can also have chemical-state sensitivity; elemental co-presence alone identifies no unique oxide. [R1,R5,R10]

**Next:** Case link: establish the observed elements and instrumental checks; an element list alone is not the final contamination diagnosis. Transfer defensible elemental assignments and an energy-resolution limit to the map.

## Floor 4 / Spatial limits and sensitivity

**Research question:** What spatial and counting limits prevent an informative AES map?

**Main scope:** Performance limits

- **Physical principles:** Convolve an ideal stripe with the Gaussian probe response. Independent Poisson counts determine counting variance.
- **Quantitative interpretation:** Normalize tile counts by exposure and weight by area. Compute the dwell needed for the declared SNR target.
- **Performance limits:** A separately measured equal-dwell background adds variance: Var(net)=S+2B, not S+B. Spatial blur and counting precision are different limits.
- **Validation and limitations:** The counting model omits drift, dead time and damage. An SNR target is not a universal concentration detection limit or a false-positive probability.
- **Competing techniques:** Given this case’s instrument capabilities, AES resolves a small surface feature that its lab XPS cannot spatially isolate; SEM-EDS samples a different volume. [R1,R5]

**Next:** Case link: preserve which map tiles show carbon response together with substrate attenuation. This spatial evidence will be used in the final workup. Carry area-weighted coverage, rather than a tile count or atomic fraction, into the film model.

## Floor 3 / Quantitative interpretation

**Research question:** Which thickness and coverage model explains the same region across independent settings?

**Main scope:** Quantitative interpretation

- **Physical principles:** Exponential attenuation combined with planar area averaging gives R=(1−f)+f exp[−t/(Λ cosθ)].
- **Quantitative interpretation:** Combine independent coverage and multi-setting attenuation to infer f and thickness on covered patches. One baseline can fit two morphologies.
- **Performance limits:** Choose follow-ups that separate the stated hypotheses beyond the supplied discrepancy threshold; sensitivity can saturate in thick layers.
- **Validation and limitations:** The inference is conditional on fixed chemistry, appropriate EALs and negligible boundary mixing. More than one untested morphology may fit.
- **Competing techniques:** AES supplies composition-weighted attenuation evidence. Cross-sectional imaging/diffraction can test geometry and crystal structure that this attenuation fit cannot establish. [R3,R12]

**Next:** Case link: this model estimates the thickness of material ABOVE the copper film and its coverage. It does not measure the thickness of the underlying copper film or uniquely identify a molecule. Make explicit predictions from the reconstructed surface for a later validation test.

## Floor 2 / Contamination workup

**Research question:** Which unexpected surface species survives reference, dose and model checks?

**Main scope:** Validation and limitations

- **Physical principles:** Apply the same transport law to withheld channels; propagate independent standard uncertainties through d=−Λ lnR.
- **Quantitative interpretation:** Recover post-treatment coverage/thickness, predict withheld channels and quantify C excess with combined standard uncertainty.
- **Performance limits:** Finite measurement uncertainty and model discrepancy differ. More counts do not repair the wrong morphology or a bad EAL.
- **Validation and limitations:** Use matched-film and limited-dose controls; no resolved additional growth does not prove equivalence or exclude every beam effect. Oxygen presence does not identify a unique oxide.
- **Competing techniques:** Use complementary chemical-state, cross-sectional or structural data to investigate why the attenuation model fails; choose the method for the missing information. [R3,R4,R12]

**Next:** Carry a reviewed contamination evidence bundle into the final defect diagnosis.

## Floor 1 / Defect diagnosis

**Research question:** What contamination defect is supported, where is it, and what must be confirmed next?

**Main scope:** Competing techniques; defect diagnosis

- **Physical principles:** Distinguish Auger relaxation, photoemission, electron-induced X-ray emission and transmitted-electron diffraction.
- **Quantitative interpretation:** Synthesize the C excess, map/angle evidence and fitted overlayer burden; transfer pre/post predictions to a common setting.
- **Performance limits:** Instrument, sample, spatial scale, depth, charging, preparation and dose determine whether a capability is useful.
- **Validation and limitations:** Elemental assignments and attenuation fits do not uniquely determine a compound, bulk composition, crystal lattice or causal failure mechanism.
- **Competing techniques:** Use complementary XPS/reference-supported molecular analysis for unresolved chemical identity, process blanks for source hypotheses, or TEM/diffraction for a separate structural question. [R5,R10,R12]

**Next:** Approve the contamination diagnosis, preserve unresolved identity/source questions, then clock out.

The separate uniform-film uncertainty and failed-uniform-candidate examples remain
in the scientific guide/report. Floor 2 instead assesses combined uncertainty and
controls on the contamination evidence. The current save/upgrade behavior is in
CONTAMINATION_CASE.md. All case data are synthetic.
