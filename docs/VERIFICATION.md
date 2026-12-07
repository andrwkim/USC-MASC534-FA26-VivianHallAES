# Uploaded question-set alignment — 4.10.0

The 35 floor questions now display the wording from Worked Answers.pdf.
Floor 6 question 1 restores the absent first angle as 0 degrees, following its
answer. Map counts use dwell time in seconds at constant beam current.

Current grading adds the full qualifying-probe selection, the three individual
uncertainty comparisons and a uniform-model verdict. Intermediate tile areas
and uniform-film thickness remain calculation steps. Separate generic report
scope and TEM-preparation answer fields were removed from the assessed form.
The scientific notes continue to explain those limitations.

Tests verify all 35 visible question prompts, answer-field grouping, independent
question grading, three-incorrect-check clues, final-number rounding and
scan-order-dependent gaps. Both gap examples in the PDF pass for their respective
last scans, while a gap copied from the other order is rejected.

| Native suite | Checks |
|---|---:|
| test_question_clues | 645 |
| test_text_visibility | 1262 |
| test_calculator_ui | 360 |
| test_calculator_math | 229 |
| test_teaching_format | 395 |
| test_mouse_and_presentation | 99 |
| test_pi_challenge | 34 |
| test_answer_rounding | 238 |
| test_scope | 155 |
| test_science | 157 |
| test_diagnosis | 64 |
| run_tests | 509 |
| Total | 4147 |

All listed checks passed with Godot 4.7.2 headless execution. All 23 independent
mathematical comparisons also passed. This verification does not replace a
rendered playtest on the author's Windows presentation computer.

# Course scientific workspace — 4.9.0

Verified with Godot 4.7.2 headless checks and Python 3.12.16.

The new quantitative view opens without floor completion. It presents the fixed
synthetic model, coverage/thickness units, a patchy/uniform comparison and all
23 mathematical comparisons with their expected values, numerical values,
errors, tolerances and units. Tests check its contents and confirm that opening
it does not grant investigation progress.

The three Python verification programs pass 23 independent mathematical
comparisons. The package includes a runner, refreshed report and synthetic CSV
examples. New documentation links and all preload paths were checked.

| Native regression suite | Checks |
|---|---:|
| test_science | 158 |
| test_scope | 158 |
| test_teaching_format | 395 |
| test_question_clues | 556 |
| test_pi_challenge | 34 |
| test_calculator_math | 229 |
| test_calculator_ui | 360 |
| test_text_visibility | 933 |
| run_tests | 509 |
| Total | 3332 |

All listed checks passed. These headless tests inspect numerical behavior,
native controls and layout. A rendered Windows presentation-machine playtest
remains an author task. No new experimental material dataset was validated.

# Complete-project packaging check — 4.8.1

The reported error was a missing res://scripts/diagnosis_rules.gd. The source
archive checked here contained that script. This release packages all project
files beneath Vivian_Hall_4_8_1 so the intended project root is explicit.

Every preload path was checked against the archive with exact case. The complete
archive was extracted into a clean folder, imported with Godot 4.7.2 and launched.
Countdown, question-clue and full-gameplay tests were run from that extraction.
The individual Windows installation that reported the error was unavailable.

# PI countdown and automatic question clues — 4.8.0

Verified with Godot 4.7.2 using isolated headless test saves.

The countdown starts at 02:00:00. Tests cover elapsed time, reading/calculator
time, pause and app-focus behavior, preserved form/calculator work, PI arrival,
continued play after expiry, persistence across reload, earlier-save migration,
on-time and late checkout, restart, and timer/calculator bounds at 1100×700 and
1360×860.

Question tests cover all 35 groups and every answer field. A deliberately wrong
field fails its owning question while unrelated questions pass. Tests cover the
first/second/third incorrect checks, one-time clue notes, blank entries, missing
evidence, failed probe/scan choices, whole-floor submission, clue persistence,
and successful floor progression.

The original presentation focus regression continues to pass for internal
file-picker windows. Actual application focus loss pauses the PI challenge.
Existing science, grading, calculator, navigation, elevator, door, notebook,
reading-layout and lighting suites also passed.

| Suite | Checks |
|---|---:|
| run_tests | 509 |
| test_science | 151 |
| test_scope | 158 |
| test_answer_rounding | 256 |
| test_calculator_math | 229 |
| test_calculator_ui | 360 |
| test_building_access | 36 |
| test_mouse_and_presentation | 99 |
| test_text_visibility | 933 |
| test_elevator | 143 |
| test_diagnosis | 64 |
| test_lab_doors | 127 |
| test_floor_suites | 86 |
| test_night_atmosphere | 128 |
| test_teaching_format | 395 |
| test_pi_challenge | 34 |
| test_question_clues | 556 |
| test_movement | 21 |
| test_laboratory_annexes | 126 |
| test_elevator_clearance | 14 |
| test_lab_records | 462 |
| Total | 4887 |

All checks passed. Headless layout checks do not replace a rendered Windows
playtest. The two-hour completion target still needs timed player testing.

# Collapsible Building Access 4.5.1 — focused verification

The side panel starts hidden behind a slim right-edge ACCESS tab. B toggles it
outside documents/calculator input. Opening releases the cursor and pauses
walking. Closing restores the prior capture mode; resuming with Esc/M or choosing
a station shortcut collapses it. The panel is hidden/shown, not rebuilt, preserving
its scroll position and controls. No case/save data or scientific content changed.

Godot 4.7.2 headless regression suites passed:

| Suite | Checks |
|---|---:|
| New Building Access layout, visibility, hotkeys, cursor state, scroll retention and seven-floor content | 36 |
| Existing presentation / mouse capture | 99 |
| Existing calculator UI / drafts | 360 |
| Existing full gameplay / navigation | 337 |
| **Total** | **832** |

The native test verifies both collapsed and expanded bounds, a collapsed tab
under 100 pixels wide, automatic collapse before walking, and guards while
reading or typing in the calculator. Earlier verification follows. No live
Windows visual review was performed.

---

# After-hours atmosphere 4.5.0 — focused verification

The visual update is applied at runtime by night_atmosphere.gd, leaving the
source floor scenes and every collider unchanged. The window shader produces
an original night skyline. Two warm ceiling pools, four desk lights and one
cabin light are created per floor. Together with the camera-mounted flashlight,
the set uses eight local lights. The moon fill is a separate directional light.
Most ceiling fixture surfaces are unlit. Security cameras and trim are
non-interactive, non-colliding props kept outside the elevator opening.

Dark HUD themes are scoped to navigation panels. Paper evidence, input forms,
math images and calculator keep the original light reading theme. F toggles the
flashlight outside reading/calculator input; the sidebar offers adjustable world
fill and a room-hum toggle. Lighting preferences last for the current session.
The original eight-second PCM ventilation bed has peak amplitude below 0.18 and
plays at -24 dB. It is not copyrighted game audio. Actual audio playback is
skipped under a headless display; the mixer is stopped when the game exits.

Godot 4.7.2 native headless suites passed without failures or script errors:

| Suite | Checks |
|---|---:|
| Night lighting, controls, source collision preservation and dressed doorway bounds | 128 |
| Presentation / mouse capture | 99 |
| Clue/notebook text visibility and scrolling | 933 |
| Calculator UI / retained drafts | 360 |
| Full gameplay / navigation | 337 |
| Elevator sequence | 143 |
| **Total** | **2,000** |

The new test checks all seven dressed floors, fixture/task-light counts, dark
window materials, readable station labels, flashlight input guards and the same
clearance prism used to protect the elevator opening. WAV format/duration/peak
were checked separately. Scientific data, graders, two-decimal allowance,
calculator code, player/elevator scripts, original scenes and v4 save path are
byte-identical to the prior release.

No GPU-rendered screenshot, live Windows visual review or sound audition was
available in this run. These checks establish structural/input/readability
properties, not the subjective appearance on a user's monitor. The visibility
slider allows adjustment for different displays. Earlier verification follows.

---

# Calculator / equation tools 4.4.0 — focused verification

F2 and Calculator buttons open a draggable sidecar over the existing clue/form.
No modal is rebuilt; answers and reading position survive opening/closing it.
Movement and routes pause while it is open. Esc dismisses the sidecar before the
underlying document. Input/history survive hiding for the current play session.
History is bounded to 20 entries and is not saved to the permanent case notebook.

The scientific parser implements a bounded arithmetic grammar with a fixed
function allowlist, degree/radian modes, named constants, percentages and ans.
It does not execute GDScript, object methods, resource loads or arbitrary code.
Domain/finite checks give readable messages. Result presentation includes a
hundredths display, copy-full/copy-rounded buttons and selected-result memory.

Twenty-three guided tools cover all assessed numerical topics, including an
algebraic patchy-film inversion for SAME-EAL measurements at exactly 0 and 60
degrees. Assumptions, units and supplied digits are explicit. Inputs can be
expressions; guided trigonometry always uses degrees. Unknown, nonphysical and
non-identifiable cases fail with an explanation rather than a fabricated fit.
Inputs are supplied by the player; no grading, evidence or progression state
is updated by solving. Questions, teaching content and numerical model validators
remain byte-identical to 4.3.0. All native scenes, player/elevator scripts and v4
save paths are retained.

Godot 4.7.2 headless tests passed with no failures or script errors:

| Suite | Checks |
|---|---:|
| Calculator grammar, domains, 23 tools and independent fit inversions | 229 |
| Calculator UI, keypad/editing, resize/drag bounds, nested documents and precision memory | 360 |
| Existing presentation / mouse capture | 99 |
| Existing clue/notebook visibility and scrolling | 933 |
| Existing hundredths and precise-answer grading | 256 |
| Existing full gameplay / navigation | 337 |
| Existing elevator sequence | 143 |
| **Total** | **2,357** |

The UI regression covers every floor's answer form, all 23 tool layouts, prior
clue content, retained drafts/history and full-precision calibration chaining.
It also verifies that selecting scientific RAD mode does not change guided
DEG calculations. Panel fitting handles wrapped-text minimum-size changes; this
prevented a first-open height overflow found during testing.

These are native headless control/layout and physics tests, not a live Windows
visual/clipboard review. Clipboard writes are skipped under the headless display
server; the Windows version uses Godot DisplayServer.clipboard_set. No extra
runtime packages or network are required. See CALCULATOR.md for use and limits.
Earlier verification follows.

---

# Teaching and equation display 4.3.0 — focused verification

All 21 physical-source clues now teach the process, define quantities/units,
and give a method or worked example. Task sheets and progressive hints provide
context and calculation steps. Expandable teaching notes preserve typed answers.
Notebook records from prior versions refresh in place using stable titles/IDs.

The project bundles 33 typeset, transparent PNG equations, generated using the
optional developer script tools/build_equations.py. They render through Godot
RichTextLabel image tags with 100% column width and preserved aspect ratio.
Selectable calculator expressions and notation explanations accompany them.
The player needs no Python, TeX, math plugin or network connection. Formula
metadata and editable sources are in data/equations.json. The offline reading
copy is docs/TEACHING_GUIDE.md. References R1–R13 are retained; R14 clarifies
complementary ToF-SIMS information.

Godot 4.7.2 headless checks passed with no failures or script errors:

| Suite | Checks |
|---|---:|
| Responsive math images, markup, expanded notes, draft preservation, notebook refresh | 395 |
| Text visibility and scrolling | 933 |
| Presentation and mouse capture | 99 |
| Physical records and provenance | 462 |
| Topic scope | 158 |
| Hundredths/full-precision answer grading | 256 |
| Full gameplay/navigation | 337 |
| Scientific models and ungated reference desk | 151 |
| **Total** | **2,791** |

Every equation asset decodes in native Godot. The new test checks inline-image
heights and column fit at 360 and 850 pixels, parses authored markup, and verifies
that expanding/collapsing help leaves entered values intact on all seven floors.
Image generation additionally checks glyph bounds; PNG alpha bounds confirm
unclipped content. A generated equation image was visually inspected. These are
not claims of a live Windows screenshot or visual review of the running 3D game.

Questions, option IDs, numerical measurements, answer validators, original
precise answer fixtures, v4 save path, player/elevator code and every native
scene are unchanged from 4.2.1. The doorway fix and two-decimal allowance remain.
Earlier verification below describes previous versions.

---

# Hundredths grading 4.2.1 — focused verification

Every final numeric field now accepts correctly rounded hundredths, while more
precise answers and existing larger pedagogical tolerances remain accepted.
New shared entry allowance: half a hundredth plus float slack. It is not an
experimental error bar. Physics, raw measurements and calculations are unrounded.
The calibration checks either the original coupled standard fit or coefficients
within the entry allowance of the exact fit; rounded gain is not multiplied
back into high energies as an additional grading gate.

Godot 4.7.2 headless checks passed:

| Suite | Checks |
|---|---:|
| Hundredths/full-precision grading; wrong, blank and nonfinite entries | 256 |
| Gameplay/navigation | 337 |
| Scientific models | 151 |
| Contamination diagnosis | 64 |
| Topic scope | 158 |
| Presentation/mouse | 99 |
| Text visibility/notebook | 933 |
| **Total** | **1,998** |

The new grading suite runs all seven floors with both precise and rounded
answers, rejects a grossly incorrect value, blank and NaN in every numeric field,
and checks neighboring incorrect hundredths for the former strict fields.
Answer-key/hint reveals use at most two decimal places; source measurements
retain precision. Existing v4 saves and the doorway correction remain.
No live Windows visual review was performed. Earlier verification follows.

---

# Wording update 4.2.0 — focused verification

All seven puzzle briefs, 21 clue bodies, question labels, choices, hints and
method notes were edited for clarity. Required numbers, units, assumptions,
field IDs, option codes and answers are preserved. Compared with 4.1.1, puzzle
briefs are 45.7% shorter and clue bodies 40.6% shorter by character count.

Godot 4.7.2 headless tests passed with no failures or script errors:

| Suite | Checks |
|---|---:|
| Full gameplay and navigation | 337 |
| Text visibility, scrolling and notebook | 933 |
| Presentation and mouse capture | 99 |
| Topic scope | 158 |
| Physical lab records and provenance | 462 |
| **Total** | **1,989** |

Validation scripts, answer fixtures, player/elevator code and every native scene
are byte-identical to 4.1.1. The earlier doorway fix and v4 save path remain.
Fewer long-option descriptions reduce visibility-check counts; the underlying
questions and answer choices are retained. No live Windows visual review was
performed. Earlier verification below describes prior versions.

---

# Doorway fix 4.1.1 — focused verification

The screenshot exposed a visual obstruction missed by the earlier collision-only
passage tests. The original center window, mullion and sill had no collider, but
remained visibly across the elevator opening. Those 21 nodes are removed from all
seven floor scenes; side windows and the elevator/collision models remain.

`tests/test_elevator_clearance.gd` checks the world-space bounds of every visible
MeshInstance3D against a doorway-clearance prism, independently of physics layers.
It reproduced seven blocked-doorway failures on the previous ZIP and passes all
14 checks on the correction, including preservation of the side windows.
The native 143-check elevator suite and 337-check full gameplay/navigation suite
were rerun successfully: 494 focused checks, no failures or script errors.
Other science/UI suites below describe the previously verified 4.1.0 baseline;
they were not rerun for this decorative-mesh-only correction. Save paths,
scientific content, input controls and progression rules are unchanged.

The regression checks actual native geometry rather than rendered Windows pixels.
There was no live Windows visual review in this environment. The new test can be
run with:

```
godot --headless --path . --script res://tests/test_elevator_clearance.gd --fixed-fps 60
```

# Verification — elevator update 4.1.0

Tested with the actual Godot 4.7.2 standard engine, headless Compatibility mode.
All nine suites passed without engine/script errors in their final runs.

| Suite | Checks | Failures | Scope |
|---|---:|---:|---|
| `tests/run_tests.gd` | 337 | 0 | Seven-floor gameplay, answer/progression checks and every native room route, including the extended navigation domain |
| `tests/test_science.gd` | 151 | 0 | Numerical references, limiting cases and ungated parameter studies |
| `tests/test_scope.gd` | 158 | 0 | Five-area curriculum, required checkpoints and scope UI |
| `tests/test_text_visibility.gd` | 1129 | 0 | Resolved text contrast, content, shaping, tables, notebook and scrolling |
| `tests/test_mouse_and_presentation.gd` | 99 | 0 | Mouse capture, crosshair, focus/file-picker transitions and UI tables |
| `tests/test_lab_records.gd` | 462 | 0 | All 21 physical sources, labels, provenance and notes |
| `tests/test_movement.gd` | 21 | 0 | Jump, sprint, landing, normalized diagonals, reading isolation and wall collisions |
| `tests/test_diagnosis.gd` | 64 | 0 | Control/dose/uncertainty evidence, diagnosis rules, summary and earlier-case save conversion |
| `tests/test_elevator.gd` | 143 | 0 | Every cabin/opening/button, 3D raycast click/E, accessible panel, lock rules, actual rides, transit input pause, room/cabin traversal, lobby exit separation, physical door blocking and save/reload |

**Total: 2,564 native checks; zero failures.** These are native scene/physics,
raycast, synthetic-input, UI-state and numerical checks. A live Windows graphics
session was not available: final appearance, physical hardware input and OS cursor
confinement still require local checking. No bug-free or architectural accuracy
claim is made. All scientific observations remain synthetic.

## Reproduce

Run sequentially from the extracted project folder with Godot on PATH:

```
godot --headless --editor --import --path .
godot --headless --path . --script res://tests/run_tests.gd --fixed-fps 60
godot --headless --path . --script res://tests/test_science.gd --fixed-fps 60
godot --headless --path . --script res://tests/test_scope.gd --fixed-fps 60
godot --headless --path . --script res://tests/test_text_visibility.gd --fixed-fps 60
godot --headless --path . --script res://tests/test_mouse_and_presentation.gd --fixed-fps 60
godot --headless --path . --script res://tests/test_lab_records.gd --fixed-fps 60
godot --headless --path . --script res://tests/test_movement.gd --fixed-fps 60
godot --headless --path . --script res://tests/test_diagnosis.gd --fixed-fps 60
godot --headless --path . --script res://tests/test_elevator.gd --fixed-fps 60
```

Tests contain spoilers and some exercise the current profile's saves. Use a separate
test profile or Restart after testing before a fresh playthrough.

## Retained science and progress

The scientific schemas, evidence, clue text, curriculum and diagnostic measurements
were compared with the previous archive and are unchanged. The numerical validators,
worked answers and jump/sprint controller were compared byte-for-byte and are
unchanged. Version 4.1 uses the same version-4 save file; existing progress remains
compatible, including the previously documented conversion from version-3 scope saves.
The elevator test also saves and reloads a position inside a new cabin.

The original room furniture and evidence are retained. New rear openings and cabin
colliders extend the walkable area. The lobby now has six stations so its front exit
and rear lift are separate. Actual routes and door passage are tested with the native
CharacterBody3D. See [ELEVATOR.md](ELEVATOR.md) for controls and editable files.

## Independent mathematical checks

The unchanged validation bundle contains 23 independent standard-library Python
comparisons: 11 in `validation/independent_checks.py`, 5 in `validation/scope_checks.py`
and 7 in `validation/diagnostic_checks.py`. Their earlier passing CSV/JSON outputs
remain bundled and the relevant native reference tests pass in this update. These
Python scripts were not rerun for the navigation-only elevator change. Numerical
verification is not experimental validation; errors/tolerances are not measurement
uncertainties. No measured AES spectrum or material-specific EAL dataset was fitted.
