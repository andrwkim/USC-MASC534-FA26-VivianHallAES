# Vivian Hall After Hours

A 3D educational escape game about Auger electron spectroscopy (AES), built in
Godot. Investigate contamination on copper film VH–Cu–17 while descending seven
floors of a fictional research building inspired by USC Vivian Hall.

## Play

1. Install Godot 4 standard. This release was tested with Godot 4.7.2.
2. Clone or download this repository.
3. In Godot Project Manager, import project.godot at the repository root.
4. Wait for the assets to import and press F5.

Keep project.godot beside scripts, scenes, data and assets. The complete project
includes scripts/diagnosis_rules.gd and its dependency scripts/answer_precision.gd.

## The investigation

Each floor contributes evidence to one contamination case. Tasks cover Auger
emission, surface sensitivity, energy calibration, elemental assignments, spatial
resolution, counting statistics, attenuation models, controls and final diagnosis.

A two-hour countdown tracks the time until your PI arrives. Each floor has five
numbered question groups. A third incorrect check reveals that question's clue.
The notebook records collected evidence and unlocked clues. A calculator provides
scientific arithmetic and guided AES equations. Progress saves automatically.

## Controls

| Action | Key |
|---|---|
| Walk | WASD |
| Sprint | Shift |
| Jump | Space |
| Look | Mouse |
| Interact | E |
| Release or capture cursor | Esc / M |
| Notebook | N |
| Calculator | F2 |
| Building access | B |
| Flashlight | F |
| Fullscreen | F11 |
| Pause challenge | Top-bar Pause button or Pause/Break |

## Project files

| Location | Contents |
|---|---|
| project.godot | Godot project configuration |
| scenes/ | Main scene and seven floor scenes |
| scripts/ | Movement, interface, science checks, timer and calculator |
| data/ | Case measurements, questions, equations and targeted clues |
| assets/ | Equation images, exhibits and audio |
| docs/ | Player guide, worked answers and design notes |
| tests/ | Regression scripts and worked-answer fixtures |

The case uses synthetic teaching data and a fictional building layout.
Worked solutions are in docs/ANSWER_KEY.md. Publishing instructions for a new
repository are in docs/GITHUB_SETUP.md. Earlier release notes are retained in
docs/RELEASE_NOTES.md.

## Contributor checks

From the repository root, with the Godot executable available as godot, run

~~~sh
godot --headless --path . --editor --import --quit
godot --headless --path . --script res://tests/run_tests.gd --fixed-fps 60
~~~

Godot regenerates its .godot cache locally. Commit the source files, including
.gd.uid files and asset .import sidecars.
