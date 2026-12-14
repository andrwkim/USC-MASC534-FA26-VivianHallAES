# Running Escape from Vivian Hall

Follow these instructions to download and play the complete Godot project.

The game window may be titled **Vivian Hall After Hours**. This is the same project.

## What you need

- A computer with a keyboard, mouse, and graphics support for Godot's **Compatibility** renderer.
- The **standard edition of Godot 4**, compatible with the project's Godot 4.7 configuration. The project documentation records testing with **Godot 4.7.2**.
- The complete project folder from this repository.

Gameplay does not require Python, pip, VS Code, the .NET edition of Godot, or additional plugins.

## 1. Download Godot

1. Visit the [official Godot download page](https://godotengine.org/download/).
2. Choose the standard edition for your operating system. Use the project's documented version when available.
3. On Windows, extract the downloaded Godot ZIP and open the Godot application inside it. On macOS, open the downloaded Godot application. On Linux, extract and launch the Godot executable.
4. The first window should be the **Project Manager**.

## 2. Download the game

1. Open the [Escape from Vivian Hall repository](https://github.com/andrwkim/USC-MASC534-FA26-VivianHallAES).
2. Click **Code → Download ZIP**.
3. Extract the entire ZIP. On Windows, right-click it and choose **Extract All**.
4. Open the extracted folder and locate `project.godot`. The outer ZIP folder may contain another folder with the project files inside it.

The folder containing `project.godot` must also contain these folders:

| Item | Purpose |
|---|---|
| `project.godot` | Godot project configuration |
| `scenes/` | Main scene and seven floor scenes |
| `scripts/` | Gameplay, movement, calculations, and interface code |
| `data/` | Questions, evidence, and case settings |
| `assets/` | Equation images, audio, and other assets |

Keep the full project together. Downloading only `project.godot`, a script, or the README will not provide the complete game.

## 3. Import and launch

1. In Godot's **Project Manager**, click **Import**.
2. Select the extracted `project.godot` file.
3. Choose **Import & Edit** and wait for the first asset import to finish.
4. In the editor, press **F5**, or click **Run Project** in the upper-right toolbar. Some keyboards require **Fn + F5**.
5. If Godot asks you to select a main scene, choose `scenes/Main.tscn`.

**Run the whole project with F5.** F6 runs the currently open scene; starting an individual floor this way leaves out the main controller and puzzle interface.

The project already selects the **Compatibility** renderer. The main scene can appear empty in the editor because the game loads its current floor when it runs.

## 4. Play the investigation

Start on **floor 7** and work down toward the lobby. Investigate contamination on a copper contact using the laboratory evidence.

On each floor:

1. Explore the signed rooms and read the **three required evidence records**. Stand near a record, aim toward it, and press **E**.
2. Open the main assessment station and complete its **five question groups**. Scroll down to see every question and input.
3. Use **Check question** to check a group, then submit the completed floor assessment.
4. Once accepted, enter the rear elevator, aim at an available floor button, and press **E** or left-click. Pressing **E** elsewhere inside the cabin opens its larger floor panel.
5. Continue to the next unlocked floor.

Face a **LAB ENTRY** door and press **E** to open or close it. Additional laboratory objects provide optional clues that are copied into the notebook.

After the final report is accepted on floor 1, use the lobby's **front exit** to clock out and complete the game.

## Controls

| Action | Key or input |
|---|---|
| Move | W, A, S, D |
| Look around | Move the mouse |
| Sprint | Hold Shift while moving |
| Jump | Space |
| Interact with records, doors, or elevator controls | E |
| Release or capture the cursor | Esc or M |
| Open the notebook | N |
| Open the calculator | F2 |
| Open or close Building Access | B |
| Toggle the flashlight | F |
| Toggle fullscreen | F11 |
| Pause the countdown | On-screen Pause button or Pause/Break key |

Mouse look starts automatically. Move the mouse to turn without clicking and dragging. Press **Esc** or **M** when you want to click interface buttons, then use **Resume exploring** or press Esc/M again to return to exploration.

Releasing the cursor stops exploration movement; the countdown continues until you use **Pause**.

## Calculator, notebook, and answers

- Press **N** to review collected evidence and unlocked clues.
- Press **F2** for scientific arithmetic and guided AES equation tools. Drag the calculator's title bar if it covers evidence you need to read.
- Keep full precision during intermediate calculations. Final numerical answers can be rounded to **two decimal places**.
- Enter numbers without unit symbols or percent signs. Follow each field's instructions for fractions, percentages, and percentage-point differences.
- Angles are measured from the surface normal. The scientific calculator starts in **DEG** mode, and the guided tools use degrees.
- A third incorrect check on a question reveals a targeted clue and adds it to the notebook. Blank entries and missing required evidence do not count toward that clue trigger.

**Scope & science** opens the explanations, references, and parameter workspaces from the beginning. These workspaces support practice and demonstrations without changing the assessed case values or unlocking floors.

## The two-hour PI countdown

The game provides **02:00:00** to finish the investigation and clock out. Reading evidence, using the notebook or calculator, navigating menus, and riding the elevator all use time.

Use the top-bar **Pause** button or **Pause/Break** for a break. The pause screen covers the evidence. Switching to another application also pauses the game until you explicitly resume. Time while the game is closed does not count.

If the timer reaches zero, your PI arrives. You can continue the investigation or select **Restart** for a fresh timed run. The timer stops when you finish through the front exit.

## Saving, exporting, and restarting

Progress and remaining time save automatically. Reopen the same project to resume. Unsubmitted answer drafts and calculator scratch work are retained while switching panels within a session, but may need to be reentered after closing the application.

Use **Export** to save a JSON investigation report at a location you choose. Use **Restart** and confirm the prompt to reset the investigation.

The current save filename is `vivian_aes_contamination_v4_progress.json`. On Windows, it is normally stored in:

```text
%APPDATA%\Godot\app_userdata\Vivian Hall After Hours\
```

## Troubleshooting

| Problem | What to check |
|---|---|
| `project.godot` is missing | Extract the full repository ZIP and check inside its inner folder. |
| `Preload file "res://scripts/diagnosis_rules.gd" does not exist` | Confirm `scripts/diagnosis_rules.gd` and `scripts/answer_precision.gd` exist beside the imported project. Download and extract a fresh complete copy if they are missing. |
| Godot reports an incompatible project version | Check your Godot version against the project's 4.7 configuration and documented 4.7.2 environment. |
| Only a room appears, with no puzzles or game interface | Stop the individual scene and run the complete project with F5. |
| The cursor is hidden or trapped | Press Esc or M to release it. |
| The character will not move | Close the reading or puzzle panel, resume any pause screen, and select Resume exploring. |
| A question or answer field seems missing | Scroll inside the panel. Use fullscreen or a window at least 1100 × 700 pixels. |
| The room is too dark | Press F for the flashlight. Open Building Access with B and adjust Night visibility. |
| A floor remains locked | Collect all three required records, complete all five question groups, and submit the floor assessment. |
| The elevator does not select a floor | Step into the cabin and aim at an available floor button before pressing E. |
| The game has a black screen or rendering error | Confirm Compatibility rendering is selected, let asset importing finish, and check that your graphics driver supports that renderer. |
| The PI timer is paused after switching windows | Return to the game and explicitly resume. |

For an unresolved error, record your operating system, Godot version, floor, the action that triggered it, and the **first red error message** in Godot's Debugger panel.

## More information

- [Project README](README.md)
- [Detailed player guide](docs/USER_GUIDE.md)
- [Calculator instructions](docs/CALCULATOR.md)
- [PI challenge details](docs/PI_CHALLENGE.md)
- [Numerical verification and reproducibility](docs/REPRODUCIBILITY.md)
- [Godot Project Manager documentation](https://docs.godotengine.org/en/stable/tutorials/editor/project_manager.html)
