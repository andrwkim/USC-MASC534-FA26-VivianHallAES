# Reproduce the product and numerical results

## Environment

| Task | Dependency | Checked environment |
|---|---|---|
| Play the game and use scientific workspaces | Godot 4 standard | Godot 4.7.2, Compatibility renderer |
| Run independent mathematical calculations | Python standard library | Python 3.12.16 |
| Regenerate original SVG figures | matplotlib | matplotlib 3.10.8 |

The project contains its scene files, scripts, equation images and example
inputs. Godot and Python executables are installed separately.

## Launch

Import the repository-root project.godot in Godot and press F5. Importing scans
the assets and creates the local .godot cache. The scripts, scenes, data and
assets folders must remain beside project.godot.

Open Scope & science from the header. All six model workspaces and the
Quantitative checks & worked example view are available immediately.

## Reproduce mathematical verification

Run from the repository root.

~~~sh
python tools/run_validation.py
~~~

On Windows the equivalent command is

~~~powershell
py tools/run_validation.py
~~~

The runner invokes independent_checks.py, scope_checks.py and
diagnostic_checks.py. These programs use quadrature, numerical ODE integration,
probability sums, finite differences and area averaging. The Godot equations
are not imported into these numerical programs.

The expected outcome is 23 comparisons within their declared absolute
tolerances. The runner writes validation/SUMMARY.md and
data/validation_summary.json. The latter supplies the in-game results table.
Original CSV outputs and JSON benchmark files remain available in validation/.

| Output | Purpose |
|---|---|
| validation/results.csv | 11 baseline model comparisons |
| validation/scope_results.csv | 5 scope/background/calibration comparisons |
| validation/diagnostic_results.csv | 7 contamination/control comparisons |
| validation/SUMMARY.md | Readable aggregation of all 23 |
| data/validation_summary.json | In-game result table |

Rounding differences inside a reported tolerance are numerical differences.
Measurement uncertainty and missing physical effects require separate analysis.

## Check the native application

With the Godot executable available as godot, run

~~~sh
godot --headless --path . --editor --import --quit
godot --headless --path . --script res://tests/test_science.gd --fixed-fps 60
godot --headless --path . --script res://tests/test_scope.gd --fixed-fps 60
godot --headless --path . --script res://tests/run_tests.gd --fixed-fps 60
~~~

The science suite compares the native core with independently calculated
references, checks misconceptions, opens the model workspaces and inspects the
new quantitative view. Full-game tests cover navigation and accepted answers.
Tests write isolated game progress when XDG_DATA_HOME is supplied by the test
environment. Use a separate test user-data directory for checks that write saves.

## Regenerate figures

The four original model figures are already supplied. To regenerate them, run

~~~sh
python -m pip install -r requirements-figures.txt
python validation/make_figures.py
~~~

This dependency is needed for plotting only. Each figure has a caption describing
the parameters and model. The files are original calculations.

## Representative demonstrations

| Workspace | Enter | Inspect |
|---|---|---|
| Floor 6 | IMFP 1.60 nm, depth 3.20 nm, angle 0 then 60 degrees | P decreases from 0.13534 to 0.01832, while D95 decreases from 4.79317 to 2.39659 nm |
| Floor 4 | Signal 20 counts/s, background 80 counts/s, dwell 1 s | Known-background SNR 2 and independently measured-background SNR about 1.49071 |
| Floor 3 | f 0.70, t 2.40 nm, EAL 1.60 nm, angle 0 then 60 degrees | Ratio changes from 0.45619 to 0.33485 |
| F2 two-angle patchy fit | R0 0.8944733, R60 0.8446260, EAL 1.60 nm | Post-treatment f about 0.20 and t about 1.20 nm |
| Quantitative checks & worked example | Open from Scope & science | Two-model comparison, units and all 23 mathematical checks |

Example CSVs include calibration readings, unequal-area tiles, matched controls
and model sweeps. Their provenance and exposure normalization are specified in
examples/README.md. The angular sweep is generated from the same forward
equation and supplies a worked example rather than external validation.

## Practical validation domain

The checks establish the simplified implementation and its numerical behavior.
No measured spectrum, independently measured overlayer thickness, material-specific
EAL fit or experimental error model has been added by this update.

A physical validation study would require independently characterized samples,
appropriate energy- and material-specific transport data, instrument calibration,
repeat measurements and a model that addresses the relevant geometry and
correlations. The supplied documentation identifies these as future improvements.
