# Reproduced quantitative checks

23 of 23 comparisons meet their declared tolerances.

Inputs are synthetic. Numerical agreement checks the implemented model.
Experimental validation and material-specific calibration remain separate work.

| Check | Expected | Independent calculation | Absolute error | Tolerance | Unit |
|---|---:|---:|---:|---:|---|
| Survival z=3.2 lambda=1.6 normal | 0.135335283 | 0.135335283 | 2.5e-16 | 1e-07 | fraction |
| Survival z=3.2 lambda=1.6 angle60 | 0.0183156389 | 0.0183156389 | 2.43e-17 | 1e-07 | fraction |
| Integrated depth contribution at D95 | 0.95 | 0.95 | 1.11e-16 | 1e-07 | fraction |
| 50nm stripe center 35nm FWHM | 0.907433936 | 0.907433936 | 3.33e-16 | 1e-07 | fraction |
| Independent Gaussian total FWHM | 3.60555128 | 3.60555128 | 8.88e-16 | 1e-07 | eV |
| Known-background SNR S20 B80 | 2 | 2 | 5.46e-14 | 1e-07 | dimensionless |
| Uniform film t=lambda | 0.367879441 | 0.367879441 | 2.66e-15 | 1e-07 | ratio |
| Patchy film explicit 100-cell area average | 0.456191112 | 0.456191112 | 3.89e-16 | 1e-07 | ratio |
| Uniform thickness standard uncertainty | 0.094342621 | 0.094342621 | 6.87e-12 | 1e-07 | nm |
| Two-angle inverse recovered coverage | 0.2 | 0.200000079 | 7.93e-08 | 2e-06 | fraction |
| Two-angle inverse recovered thickness | 1.2 | 1.19999947 | 5.3e-07 | 1e-05 | nm |
| Equal-dwell estimated-background SNR at 1s | 1.49071198 | 1.49071198 | 3.77e-15 | 1e-07 | dimensionless |
| Dwell in each acquisition for SNR5 | 11.25 | 11.25 | 5.33e-14 | 1e-07 | s |
| Uniform same-EAL 60-degree prediction | 0.25 | 0.25 | 5.55e-16 | 1e-07 | ratio |
| Independent calibration holdout display residual | 0.4 | 0.4 | 2.28e-14 | 1e-07 | eV |
| Uniform-model residual in declared standard-u units | 10 | 10 | 5.86e-14 | 1e-07 | dimensionless |
| Unexpected carbon line-response excess | 0.5653 | 0.5653 | 1.11e-16 | 1e-07 | normalized response |
| Independent standard u of C excess | 0.0141421356 | 0.0141421356 | 1.04e-17 | 1e-07 | normalized response |
| C excess in combined standard-u units | 39.9727463 | 39.9727463 | 4.26e-14 | 1e-07 | dimensionless |
| Short-repeat change in standard-u units | 0.473761543 | 0.473761543 | 2.44e-15 | 1e-07 | dimensionless |
| O difference in standard-u units | 0.353553391 | 0.353553391 | 5.55e-17 | 1e-07 | dimensionless |
| Pre-treatment C model versus rounded review value | 0.6053 | 0.605265302 | 3.47e-05 | 5e-05 | normalized response |
| Post-treatment C model versus rounded review value | 0.1264 | 0.126424112 | 2.41e-05 | 5e-05 | normalized response |
