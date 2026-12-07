# After-hours setting — 4.5.0

Vivian Hall now has a tense, late-night security-office atmosphere inspired by
survival-horror games: cool shadows, a dark city outside, muted wall/floor colors,
mostly unlit ceiling fixtures, warm desk lamps, luminous wayfinding and wall
security cameras with red status lights. The floor layouts and lab case remain.

The main navigation panels use charcoal and muted amber. Opening a paper,
notebook, equation guide or calculator still gives you a bright reading surface.

## Controls

- **F** or **Flashlight · F** toggles the camera-mounted flashlight. It starts on.
- **Night visibility** in the sidebar raises or lowers the cool room fill light.
  Turn it up if shadows make navigation difficult on your display.
- **Room hum** toggles the quiet ventilation ambience.
- **F2** still opens the calculator; **Space** jumps and **Shift** sprints.

Press B to open the Building Access panel and release the mouse. You can also release the mouse with Esc/M and click the right-edge ACCESS tab. Press B again to close the panel.
The F hotkey is inactive while a reading panel or calculator is open, so typing
cannot accidentally toggle the flashlight. The light follows your view when exploring.

Lighting and ambience controls persist across floor changes for this play
session. The next launch starts with the default night atmosphere and flashlight
on. Case progress continues saving to the same v4 save; no Restart is needed.

## Editing the setting

- `scripts/main.gd`: ambient fill, moon, flashlight, hum and scoped HUD themes.
- `scripts/night_atmosphere.gd`: desk lamps, ceiling pools, recoloring and cameras.
- `shaders/night_window.gdshader`: procedural window skyline/reflections.
- `assets/audio/night_ventilation.wav`: original low-level looping machine bed.

The new props have no collision and do not become evidence stations. Source
scenes and movement boundaries are retained, including the clear elevator
opening. The original scientific questions, teaching notes and answer rules are
unchanged. All assets are bundled; no extra package or internet is required.
