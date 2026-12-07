# Vivian Hall After Hours — AES contamination investigation 4.8.1

OPEN THIS COMPLETE PROJECT — VERSION 4.8.1

1. Close the older Godot project.
2. In Windows File Explorer, right-click the downloaded ZIP and choose Extract All.
3. Open Godot Project Manager and choose Import.
4. Select project.godot inside the extracted Vivian_Hall_4_8_1 folder.
5. Choose Import & Edit, wait for importing to finish, then press F5.

The selected project.godot must be beside the scripts, scenes, data and assets
folders. Keep that whole folder together. Godot resolves res:// from this folder.

For the reported preload error, verify this file is present beside the project:
scripts/diagnosis_rules.gd
Its dependency scripts/answer_precision.gd is also included.

This package includes the two-hour PI challenge and three-incorrect-check clues.
Your saved progress loads through the existing save location.


QUESTION CLUES 4.8.0: Each floor now has five numbered question groups with
individual Check question buttons. The third incorrect check of a question
reveals a targeted clue below it and copies the clue into the notebook.
Blank entries and missing required evidence do not spend an incorrect check.
A full-floor submission checks each completed question. Failed probe/scan
acquisition choices count toward their acquisition question. Counters and clues
save with progress; Restart clears them for a fresh investigation.
See docs/QUESTION_CLUES.md for details.


PI CHALLENGE 4.8.0: Clear all seven floors and clock out before your PI arrives.
The default countdown is 2 hours. A top bar stays visible over clues
and the calculator. Reading, calculations, menus and elevator travel use time.
Use Pause in the top bar (release the cursor with Esc/M first) or Pause/Break
for a break. The pause screen covers your evidence; Esc resumes. Switching to
another app also pauses until you resume. Remaining time saves with progress,
and the clock holds while the game is closed. Existing investigations receive
the full budget on their first launch of this update.
At zero, a PI-arrival message appears. Continue to finish the case or use Restart
to begin again. The exported report records the timed outcome. The clock stops
when you use the front exit after the final report passes.
See docs/PI_CHALLENGE.md for timing and save details.


Laboratory annexes: Face LAB ENTRY on the landing and press E to slide the doors open. Walk through, turn back and press E to close them once you are clear. On floor 1 the lab door is beside HOME. The east-wing door also opens into the lab. Walking shortcuts through either door open it on approach. Each floor has two optional physical clues. Press E at either artifact to copy its observation into the Laboratory clues section of the notebook (N). All seven original puzzles still use their original three required sources.

Each floor now has an elevator landing and four signed rooms. Follow the door signs or use B for walking shortcuts. Look for the wall exhibit on each floor. In the Floor 5 spectrum gallery, press E beside the two-run print to open the original log and a larger plot.

BUILDING ACCESS 4.5.1: The side panel now starts closed. Press B or click the slim right-edge ACCESS tab to open/close it. Esc or M resumes exploring and collapses the panel; choosing a walking shortcut also closes it. Scroll position is retained. All controls and saved progress remain compatible.

AFTER-HOURS UPDATE 4.5.0: All seven floors now use a darker night-shift atmosphere: dark skyline windows, sparse warm ceiling light, lit evidence desks, security cameras and a dark navigation HUD. Press F for the flashlight. The sidebar Night visibility slider raises room fill; Room hum toggles quiet ventilation ambience. Papers, equations and the F2 calculator retain their bright reading theme. Existing progress is compatible. See docs/NIGHT_MODE.md.

CALCULATOR UPDATE 4.4.0: Press F2 or click Calculator from the game header or any reading/puzzle panel. The draggable calculator stays over your current screen. Choose scientific arithmetic or 23 guided AES equation tools; copy a result or keep full precision with ans. Typed game answers, clue position and existing progress are preserved. See docs/CALCULATOR.md. Extract into a new folder; no Restart needed.

TEACHING UPDATE 4.3.0: All 21 clues now explain the AES physics, define symbols and units, and show worked examples. 33 bundled typeset equations include calculator-friendly text. Use the expandable teaching notes beside each puzzle or docs/TEACHING_GUIDE.md. Questions, answers, two-decimal grading, progress and the elevator fix are retained. Extract into a new folder; no Restart is needed.

Numeric answers can now be rounded to at most TWO decimal places. More precise answers still work. Keep full precision in intermediate calculations. See docs/ANSWER_KEY.md for rounded answers. Existing progress is retained; no Restart needed.

**Wording update 4.2.0:** all seven puzzles and 21 clues now use shorter instructions, clearer question labels and simpler choices. Numbers, units, assumptions, answers and saved progress are unchanged. Optional science notes retain the deeper explanations. Close the old game and extract this update into a new folder; no Restart is needed.

A native Godot seven-floor escape-room investigation: identify the unexpected
contamination on copper thin-film contact VH–Cu–17, locate the supported defect,
and defend the diagnosis before clocking out. All signals and records are synthetic;
the after-hours Vivian Hall setting is fictional and unofficial.

**Fix 4.1.1:** removed the old center window pane, mullion and sill from the
elevator doorway on all seven floors. Existing version-4 progress is compatible.

## Run on Windows

Extract the entire ZIP → Godot standard **Import** → select `project.godot` →
**Import & Edit** → **F5**. Tested with Godot 4.7.2 Compatibility renderer.
No Python packages, plugins, .NET or external art are needed to play.

WASD walks, **Space jumps**, **hold Shift to sprint**, mouse looks without dragging,
E reads/interacts, N opens the notebook, Esc/M releases or captures the cursor,
and F11 toggles fullscreen. Panels pause movement. [Full user guide](docs/USER_GUIDE.md).

**Update 4.1.0:** walk into the elevator at the rear of each floor. Aim at a
numbered button and press E or left-click, or use the larger panel from inside.
Only unlocked floors can be selected. Doors close for travel; you arrive inside
the destination cabin. The lobby's front exit remains separate.
[Elevator controls and editing](docs/ELEVATOR.md). **4.0.0 progress stays compatible.**

## Case progression

| Floor | Role |
|---|---|
| 7 | Explain Auger emission and begin the unknown film-contamination case |
| 6 | Interpret escape depth, angle and surface sensitivity |
| 5 | Calibrate and interpret elemental features and energy resolution |
| 4 | Evaluate probe/counting limits and map the affected regions |
| 3 | Reconstruct overlayer coverage/thickness with independent follow-ups |
| 2 | Audit contamination with matched-film controls, dose comparison, uncertainty and model predictions |
| 1 | Identify the supported defect and select confirmation; approve report and clock out |

The last two floors now solve the contamination case. Physical papers, notebooks,
printouts, whiteboards, folders, closed sample holders and source attribution remain.
The final report names the supported contamination class and location and explains
what remains unknown; it does not infer an exact molecule from an elemental list.
The Scope & science menu retains all five topic areas and optional parameter labs.

## Updating

Version 4 uses a separate contamination save. If no version-4 save exists, recognized
version-3 progress on floors 7–3 is carried forward and the two redesigned final
floors reopen. If the first five lessons are complete, play resumes on floor 2.
Partial playthroughs remain at their current lesson. The original scope save stays
untouched. [Detailed conversion and case logic](docs/CONTAMINATION_CASE.md).

## Scientific documentation and reproducibility

- [Case design, evidence and limitations](docs/CONTAMINATION_CASE.md) — contains outcome spoilers.
- [Five-area scope map](docs/SCOPE_MAP.md) and [level design](docs/LEVEL_DESIGN.md).
- [Scientific report](docs/SCIENTIFIC_REPORT.md), [references](docs/REFERENCES.md), and [verification](docs/VERIFICATION.md).
- [Physical research records](docs/LAB_RECORDS.md).
- [Answer key](docs/ANSWER_KEY.md) and `tests/answers.json` — spoilers.
- [Submission checklist](docs/SUBMISSION_CHECKLIST.md) and [ten-minute video outline](docs/VIDEO_WALKTHROUGH.md).

Native code is in `scripts/`, floor geometry in `scenes/floors/`, and all prompts,
controls and supplied measurements in `data/case.json`. Independent standard-library
Python checks: `validation/independent_checks.py`, `validation/scope_checks.py` and
`validation/diagnostic_checks.py`. Optional SVG figure regeneration uses matplotlib.
None of these Python tools is needed for gameplay. Tests can exercise the test
profile's save files; see VERIFICATION before running them.

## Scope and authorship

Models use illustrative IMFPs/EALs and constrained geometry/chemistry assumptions.
Mathematical verification is not experimental validation. Elemental co-presence,
carbon excess and a good attenuation fit do not uniquely determine a molecule,
source, full bulk composition or an electrical failure mechanism.

**Course:** USC MASC 534, Fall 2026. **Team names/GitHub usernames and contributions:**
TO COMPLETE. **Repository:** team to create `USC-MASC534-FA26-ProjectName`.
**Video:** outline provided; team to record and submit. No repository or video was
published by this update. ChatGPT/Codex assisted with design, code, synthetic examples,
source discovery and documentation. The team must independently verify and understand
the science, references, results and contributions before submission.
