# PI challenge — 4.8.0

You have 120 minutes (02:00:00) to clear all seven floors, accept the contamination
report and use the lobby's front exit before your PI checks on you.

## Two-hour challenge

The selected 120-minute budget averages roughly 17 minutes per floor including
navigation. The current case contains 35 question groups and 21 required records.
Automatic question clues provide support during the timed run. The budget is a
design choice pending timed playtesting.

## Clock behavior

- The clock starts when a fresh investigation opens and spans the whole building.
- Evidence reading, notebook review, hints, scientific reference screens,
  calculator use, menus and elevator rides all use the same budget.
- Release the cursor with Esc/M and click Pause in the persistent top bar, or
  press Pause/Break. Pausing covers the evidence and disables interaction.
  Resume with the button or Esc. Forms, clue position and calculator work survive.
- Switching away from the game opens the same pause screen. Resume explicitly
  after returning.
- Closing the window saves the remaining time. Time while the application is
  closed does not count. Autosave runs every five seconds, with extra checkpoints
  when pausing, at minute boundaries and at PI arrival.
- The display uses HH:MM:SS and turns amber at 30 minutes, then coral at 10.
- At zero your PI arrives and the timed challenge is missed. A one-time notice
  lets you continue the investigation with your existing evidence and answers.
  Use Restart in the main header for a fresh timed run.
- Finishing every floor unlocks checkout. Using the front exit freezes the clock
  and records whether you completed the case before the PI arrived.

## Existing saves

The existing version-4 save path is retained. An investigation without countdown
data receives all 120 minutes on its first launch of this release and keeps its
floor progress. An earlier, already-completed investigation stays complete and
does not receive an on-time award. Use Restart for a full timed run.

A recognized version-3 save first follows the existing lesson-progress migration,
then receives the new clock. An expired countdown stays expired after reopening.

## Exported result

The report's challenge object contains total_seconds, remaining_seconds,
pi_arrived, finished and completed_before_pi. Ordinary active/incomplete runs
have finished=false. A timed success has finished=true and
completed_before_pi=true. Read completed_before_pi only together with finished.

## Change the default duration

Edit TOTAL_SECONDS near the top of scripts/pi_challenge.gd. The default is
120 * 60 seconds. Restart the investigation after changing the budget.
