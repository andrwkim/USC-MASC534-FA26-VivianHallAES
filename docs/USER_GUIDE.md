# User guide — question-set edition 4.10.0

Question-set update 4.10.0 adopts all 35 questions from Worked Answers.pdf.
The full question text appears in each numbered group. Floor 4 asks for every
qualifying probe, floor 2 explicitly checks the three uncertainty comparisons,
and floor 3 asks whether the uniform model explains both follow-ups.
The missing first angle in PDF floor 6 question 1 is restored as 0°.
Map counts use dwell time in seconds at constant beam current.
Existing completed floors keep their status. Restart begins a fresh current run.


Course update 4.9.0 adds Quantitative checks & worked example under Scope & science. It displays the synthetic patchy/uniform comparison, units and all 23 independent mathematical checks. The README supplies the course scientific documentation.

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

**Fix 4.1.1:** the decorative center window, mullion and sill across the new
elevator entrance are removed on all seven floors. Existing progress is retained.

## Open and play

Extract the entire ZIP into a new folder. In Godot standard (tested with 4.7.2),
choose **Import**, select `project.godot`, choose **Import & Edit**, then press **F5**.
If asked, choose `scenes/Main.tscn`. No Python, pip, .NET or plugin is needed to play.
Godot download: https://godotengine.org/download/windows/

The case goal is now to diagnose the film contamination. Floors 7–3 retain their
required AES assessments; floors 2–1 now require a control/dose workup and a
supported final diagnosis. [Case details](CONTAMINATION_CASE.md) include spoilers.

A recognized version-3 save can carry lesson progress on floors 7–3 into the new
version-4 save. The changed final two floors reopen. Completing the earlier five
resumes at floor 2; partial playthroughs keep their current unlocked lesson.
The original scope save remains untouched. Fresh users begin at floor 7.

Read physical sources with E or the sidebar. Originals stay in place; attributed
transcriptions enter your notebook. Scope & science opens all five topic areas,
models and optional parameter studies without awarding game progress.

**Elevator update 4.1.0:** 4.0.0 progress is compatible. The rear cabin has
physical numbered buttons: step inside, aim and press E or left-click. E elsewhere
inside opens the accessible floor panel. Sidebar floor shortcuts walk to the lift
rather than teleport from the room. Arrivals are inside the destination cabin;
walk out into the lab. The lobby has a separate front exit. [Details](ELEVATOR.md).

## Controls

| Action | Control |
|---|---|
| Walk forward/back | W/S or up/down arrows |
| Strafe | A/D |
| Jump (one press while grounded) | Space |
| Sprint (hold while moving) | Shift |
| Turn | Left/right arrows |
| Look around | Move mouse; cursor is captured automatically |
| Release cursor for menus / resume exploration | M or Escape |
| Open notebook directly | N |
| Close a puzzle and resume captured mouse look | Escape or Back to lab |
| Interact near a station | E or the Interact button |
| Press a physical elevator floor button | Aim inside cabin, then E or left-click |
| Walk to and open a station automatically | Click its sidebar button |
| Fullscreen | F11 |

The game starts in captured mouse-look mode. The system pointer is hidden and
locked at the crosshair. Move your mouse to turn; do not hold a mouse button.
Use Esc or M when you want to click a sidebar or top-bar button. Exploration
pauses while the cursor is free. Click **Resume exploring**, press Esc/M again,
or choose a station to resume. N opens the notebook without needing the pointer.

Clues, puzzles, menus and file pickers release the pointer automatically. Closing
a clue or puzzle resumes captured exploration; numerical typing cannot move the
player. Scroll inside the puzzle to reach all fields, hints and notebook review.
Moving the mouse while automatically walking cancels that route and returns
control to you.

## Progression and open exploration

Recover three records on each floor, solve the main station, then take the elevator.
The PI countdown runs during play. Inputs use decimal points without units; use the method card's
specified fractions, percentages or percentage points. Scroll to see all fields.
Hints progress to worked solutions and their use is recorded in the notebook.
The accepted contamination diagnosis unlocks the front exit; visit it and clock out to finish.

**Scope & science** in the top bar opens every floor's equations, sources and parameter lab
without unlocking floors or changing the assessed specimen. Floors 7–2 have
editable numerical controls and plots. Floor 1 compares available techniques.
The floor-3 assessment also has a fitted-model preview and a two-scan budget.

On floor 4, either 20 or 35 nm probe passes the supplied stripe threshold. Select
a probe and click Acquire map. Classify the raw exposure-normalized tile data,
then calculate area-weighted coverage. Do not simply count covered tiles.

## Saves and reports

Progress saves automatically to `user://vivian_aes_contamination_v4_progress.json`.
On Windows this is normally inside:
`%APPDATA%\Godot\app_userdata\Vivian Hall After Hours\`

Previous saves, including `vivian_aes_scope_v3_progress.json`, are untouched. Export writes a JSON report
at a location you choose. Restart asks before resetting this science edition.
Form drafts survive panel closing within one session, not application relaunch.

## Edit the project

The code is commented and divided by responsibility:

- `project.godot`: editor configuration, main scene and Compatibility renderer.
- `scenes/Main.tscn`: entry scene. Its controller loads the current floor at runtime.
- `scenes/floors/Floor1.tscn` through `Floor7.tscn`: distinct native Godot scenes.
  Open one to inspect its desks, furniture, walls, colors, labels and collision bodies.
- `scripts/main.gd`: progression, floor loading, user interface, notebook and saves.
- `scripts/player.gd`: first-person camera, native collision movement and auto-walking.
- `scripts/case_rules.gd`: equations, acquisition constraints and answer validation.
- `scripts/chart.gd`: spectrum, stripe-response and attenuation plots drawn by Godot.
- `data/case.json`: readable prompts, fields, hints, clues and navigation metadata.
- `tests/`: optional regression suite and worked answers. **Contains spoilers.**

**Main's edit viewport initially looks empty** because it loads a floor at runtime.
Open `Floor7.tscn` to see an editable room in the 3D editor. **F5** starts the entire
game; **F6** on a floor scene runs only that room without the controller or puzzle UI.

Station markers and furniture nodes are named. Workstation meshes and their
colliders share a parent, so moving the parent moves both. To keep the optional
auto-walking feature consistent after moving furniture or station locations, also
update that floor's `collision`, `stations` and `devices` entries in `data/case.json`.
Its BFS metadata describes the supplied layouts; this project does not bake an
editable navigation mesh. Manual movement uses the scene's actual physics shapes.

## Troubleshooting

- Import the extracted `project.godot`; do not create an empty project or run inside the ZIP.
- Run F5 for the complete game. F6 on a floor scene omits the controller and puzzle UI.
- Press Esc/M for the cursor, N for notebook. Close panels to walk again.
- Collect all three records before submitting. Use the unlocked elevator after success.
- Reset two slots clears only the floor-3 follow-up plan when you want to replan.
- Use F11 or scroll the panel if content does not fit. Minimum window is 1100×700.
- If rendering fails, update the graphics driver. Compatibility renderer is already selected.
- Report bugs with Godot version, floor/station/action and the first red Debugger error.

See [ANSWER_KEY.md](ANSWER_KEY.md) for spoilers and [VERIFICATION.md](VERIFICATION.md)
for the exact testing scope and limitations.
