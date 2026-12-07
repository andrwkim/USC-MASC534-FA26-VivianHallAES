# Doorway fix 4.1.1

Removed the original center window pane, mullion and sill from the new elevator
opening on every floor. They were decorative meshes without collision, which is
why physical passage tests passed even though the doorway appeared obstructed.
The new geometry-clearance check inspects visible mesh bounds, independently of
physics colliders. Side windows remain. No save or scientific-answer changes.

# Walk-in elevator — update 4.1.0

Every floor now has a physical elevator cabin behind the main room, reached through
a new opening in the rear wall. The existing room layouts and evidence desks stay
in place. The lobby has both a rear elevator and its original separate front exit.
This is fictional game architecture, not a replica of USC Vivian Hall.

## Use the elevator

1. Walk to the **rear** of the room and through the open elevator doors. Alternatively,
   click **Walk into elevator** in the sidebar to walk there automatically.
2. Step fully inside the cabin. Aim the crosshair at a numbered wall button and
   press **E** or **left-click**.
3. For a larger control panel, press **E** inside while not aiming at a numbered
   button. Select an available floor in the panel. Esc closes it so you can walk out.
4. Doors close, the travel status appears, and the destination cabin opens. You
   arrive **inside the elevator**, facing the doorway. Walk forward to enter the lab.

Physical colors: **green** is available, **gold** is the current floor, and **gray**
is locked. The larger panel labels floors AVAILABLE / HERE / LOCKED and disables
unavailable choices. Complete the current assessment to unlock the next floor;
previously unlocked floors remain available. On a fresh case, floor 7 is current
and the other floors remain locked until the first lesson passes.

Sidebar floor-number shortcuts no longer teleport you from the lab. Outside the
cabin they walk you into the lift and open its panel; select the destination there.
Inside the cabin they request the chosen unlocked destination directly. Manual
movement or a jump can cancel automatic walking, as before. Release movement keys
before using an automatic route.

The lobby's front exit still requires the accepted contamination diagnosis. Taking
the elevator to floor 1, or returning to earlier floors, does not clock you out or
bypass the final report. The fictional game gate is not real laboratory egress policy.

## Travel behavior and saves

The short travel sequence pauses walking, sprinting, jumping, mouse look and
additional floor requests. Doors are native sliding meshes with actual colliders.
After arrival, controls and captured mouse look resume. Waiting doors remain open
so the player can leave even when no other floor is available.

Version 4.1.0 uses the **same** `vivian_aes_contamination_v4_progress.json` as 4.0.0.
No Restart or assessment migration is required. Existing saved lab positions remain
valid; positions saved inside the new cabin also restore. The contamination case,
all scientific inputs, accepted answers and jump/sprint controller are unchanged.
The earlier version-3-to-4 case conversion remains as documented in
[CONTAMINATION_CASE.md](CONTAMINATION_CASE.md).

A ride replaces the active floor scene behind the closed doors; it is not a fully
simulated seven-story shaft. The game has no elevator audio. Headless tests verify
native collisions, raycasts, inputs and transitions; live Windows appearance and
OS mouse confinement still need local checking.

## Editing

- `scenes/ElevatorCabin.tscn`: shared native cabin, doors, rails, indicator and seven buttons.
- `scripts/elevator.gd`: physical button states/raycast selection and door animation.
- Each `scenes/floors/FloorN.tscn`: rear opening wall segments and an Elevator instance.
- `scripts/main.gd`: accessible panel, input pause, destination validation, ride and save integration.
- `data/case.json`: station/auto-walking metadata. Floor 1 has six stations because
  its exit and elevator are distinct; other floors retain five.
- `tests/test_elevator.gd`: physics, raycast, availability, ride, input and save checks.

The navigation domain now includes only the original room, the narrow doorway and
the cabin footprint. Moving the cabin/opening requires corresponding navigation
metadata/code edits. `change_floor()` remains an internal immediate scene-change
hook used by regression tests; player-facing floor controls use the physical lift.
