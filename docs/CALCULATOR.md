# In-game calculator and AES equation tools — 4.4.0

Press **F2**, or click **Calculator · F2** in the main header or the header of an
open clue, notebook or puzzle. The floating calculator does not replace that
screen. Your entered answers and reading position stay in place.

Drag the calculator's title bar to uncover the part of a clue you need. Scroll
inside the calculator to see all inputs, results and recent calculations.
**Esc**, **F2** or **×** closes only the calculator. Movement pauses while it is
open. Closing it returns to the underlying form or prior exploration mode.

## Scientific calculator

Select **Scientific calculator** at the top. Type an expression and press Enter
or Calculate, or use the on-screen keypad. Replace variable names with numbers.

- `+`, `-`, `*`, `/`, parentheses and `^` perform ordinary arithmetic and powers.
- `exp(x)` means e raised to x. `ln(x)` is natural logarithm; `log10(x)` is base 10.
- `sqrt(x)`, `abs(x)`, `sin(x)`, `cos(x)` and `tan(x)` are available.
- `pi`, `e` and `ans` are named numeric constants/memory. `min(a,b)` and `max(a,b)`
  are also supported. Multiplication must be explicit: write `2*cos(60)`.
- `%` divides by 100: `70%` is `0.70`; it is not a remainder operator.
- Scientific notation is accepted, for example `1.2e-3`.
- DEG is the default. Select RAD only when the expression uses radians.
  Guided equation tools always use degrees, independently of this setting.

A practice example, using different inputs from the assessed case:
`exp(-1/(2*cos(60)))` in DEG mode gives about `0.37`. The parentheses ensure that
the complete attenuation length/angle term is the denominator.

## Guided AES equations

Select **Guided AES equations**. The tool list starts with the current floor's
first equation when you move to a new floor; all 23 tools remain available.
Each tool explains its assumptions, shows its governing equation and labels the
input units. Enter measurements with **all digits provided in the records**.
Fields also accept arithmetic, such as `2+3+1`, and `ans`.

| Floor | Tools |
|---|---|
| 7 | Whole-state Auger energy and complementary branching probability |
| 6 | No-inelastic-loss probability, cumulative information depth and mean depth |
| 5 | Two-standard calibration; energy correction/loss; unused-standard check; feature/beam shifts; sensitivity-corrected response; Gaussian widths/separation |
| 4 | Map-tile normalization/classification; area-weighted coverage; known-background and independently measured-background counting time |
| 3 | Uniform-film forward/inverse models; patchy-film forward prediction; thickness from mapped coverage; signed observed/uniform gap |
| 2 | Two-angle patchy fit; carbon-response prediction; difference/standard uncertainty/threshold; control-adjusted resistance; optional uniform uncertainty benchmark |
| 1 | Transfer both pre/post patchy models to a shared new setting |

The two-angle fit is specifically for **0° and 60° at the same EAL**. It cannot
be applied to an arbitrary pair of angles or different EALs. Clean/no-layer or
saturated measurements may not uniquely determine coverage and thickness; the
tool explains those failures rather than returning an arbitrary fit. For floor 3,
use mapped coverage with the patchy inverse tool, then verify the remaining scans
using the forward model. A single inversion does not validate the whole model.

## Precision, copying and memory

Results show both a **two-decimal answer** and an unrounded numeric value.

- **Copy full** copies the number without units, suitable for Ctrl+V into a field
  or another calculator step. The last displayed digit is still subject to
  floating-point representation.
- **Copy 2 dp** copies the rounded answer for final entry in the game.
- **Use as ans** selects a specific result for the next expression/input. Without
  choosing one, ans is the last quantity returned. Match units yourself: ans
  stores a number, not a unit-aware quantity.

For example, a calibration gain entered to two decimals can be accepted by the
game, but using that rounded gain in later energy corrections can introduce an
error. Use the unrounded result/ans for intermediate calculations. Similarly,
use unrounded standard uncertainty to compute a decision threshold.

Inputs, results and the last 20 calculations remain while you hide/reopen the
calculator. Tool inputs remain when switching tools. This scratch history lasts
for the current play session; it is not a permanent lab notebook. Existing case
progress still saves normally. The calculator does not fill, submit or approve
answers, collect evidence, unlock floors, or modify the specimen data.

No Python, plugins, internet connection or extra installation is needed to use it.
