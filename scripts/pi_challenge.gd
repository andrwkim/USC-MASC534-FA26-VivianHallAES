extends Control
## A persistent session-time challenge. Monotonic ticks keep the deadline accurate
## across long frames. Pausing covers the evidence without rebuilding any forms.
signal pause_changed(paused: bool)
signal arrived
signal checkpoint_requested

const TOTAL_SECONDS = 120 * 60
var progress: Dictionary = {}
var paused = false
var arrival_notice = false
var last_tick_msec = 0
var next_checkpoint = 0
var countdown: Label
var explanation: Label
var pause_button: Button
var blocker: ColorRect
var pause_title: Label
var pause_text: Label
var continue_button: Button
var bar: PanelContainer

static func fresh() -> Dictionary:
	return {"total_seconds": TOTAL_SECONDS, "remaining_seconds": float(TOTAL_SECONDS),
		"pi_arrived": false, "finished": false, "completed_before_pi": false}

static func time_text(seconds: float) -> String:
	var whole = int(ceil(maxf(0.0, seconds)))
	return "%02d:%02d:%02d" % [whole / 3600, (whole / 60) % 60, whole % 60]

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 100
	_build()
	last_tick_msec = Time.get_ticks_msec()

func bind_state(state: Dictionary) -> void:
	if not state.get("challenge") is Dictionary or state.challenge.is_empty():
		state.challenge = fresh()
		# An old, already-completed save has no timed result to award.
		if state.get("escaped", false):
			state.challenge.finished = true
			state.challenge.completed_before_pi = false
	if is_same(progress, state.challenge):
		return
	progress = state.challenge
	var remaining = float(progress.get("remaining_seconds", TOTAL_SECONDS))
	progress.remaining_seconds = clampf(remaining if is_finite(remaining) else TOTAL_SECONDS, 0.0, TOTAL_SECONDS)
	progress.total_seconds = TOTAL_SECONDS
	progress.pi_arrived = bool(progress.get("pi_arrived", false)) or progress.remaining_seconds <= 0.0
	progress.finished = bool(state.get("escaped", false)) or bool(progress.get("finished", false))
	progress.completed_before_pi = bool(progress.get("completed_before_pi", false))
	# A missed deadline stays missed when an investigation is reopened.
	if progress.pi_arrived:
		progress.remaining_seconds = 0.0
	next_checkpoint = int(ceil(progress.remaining_seconds / 60.0)) - 1
	last_tick_msec = Time.get_ticks_msec()
	refresh()

func _process(_delta: float) -> void:
	var now = Time.get_ticks_msec()
	advance(maxf(0.0, float(now - last_tick_msec) / 1000.0))
	last_tick_msec = now

func advance(seconds: float) -> void:
	if progress.is_empty() or paused or progress.finished or progress.pi_arrived:
		return
	progress.remaining_seconds = maxf(0.0, progress.remaining_seconds - seconds)
	if progress.remaining_seconds <= 0.0:
		progress.pi_arrived = true
		checkpoint_requested.emit()
		arrived.emit()
	elif int(progress.remaining_seconds) <= next_checkpoint * 60:
		next_checkpoint = int(ceil(progress.remaining_seconds / 60.0)) - 1
		checkpoint_requested.emit()
	refresh()

func set_paused(value: bool) -> void:
	if arrival_notice or paused == value:
		return
	# Settle elapsed time before changing mode, so clicks cannot lose a partial
	# second and time spent in a suspended process cannot leak into the resume.
	if value:
		var now = Time.get_ticks_msec()
		advance(maxf(0.0, float(now - last_tick_msec) / 1000.0))
		if arrival_notice:
			return
	paused = value
	last_tick_msec = Time.get_ticks_msec()
	blocker.visible = paused
	if paused:
		pause_title.text = "INVESTIGATION PAUSED"
		pause_text.text = "The PI countdown is on hold. Resume when you are ready to return to your evidence."
		continue_button.text = "Resume investigation"
	pause_changed.emit(paused)
	checkpoint_requested.emit()
	refresh()

func show_arrival() -> void:
	arrival_notice = true
	paused = true
	blocker.show()
	pause_title.text = "YOUR PI HAS ARRIVED"
	pause_text.text = "You reached the deadline before clocking out. Your floor progress and evidence are saved. Continue to finish the investigation, or use Restart in the header to begin a new timed challenge."
	continue_button.text = "Continue investigation"
	pause_changed.emit(true)
	refresh()

func _continue() -> void:
	arrival_notice = false
	set_paused(false)

func complete() -> void:
	# Include the last frame before deciding whether the exit beat the deadline.
	var now = Time.get_ticks_msec()
	advance(maxf(0.0, float(now - last_tick_msec) / 1000.0))
	last_tick_msec = now
	progress.finished = true
	progress.completed_before_pi = not progress.pi_arrived and progress.remaining_seconds > 0.0
	refresh()

func refresh() -> void:
	if progress.is_empty() or not is_instance_valid(countdown):
		return
	var remaining = float(progress.remaining_seconds)
	var prefix = "PI ARRIVES IN"
	explanation.text = "Clear all seven floors and clock out. Reading and calculator time count."
	if progress.finished:
		prefix = "CLOCKED OUT"
		explanation.text = "You left before your PI arrived." if progress.completed_before_pi else "Investigation complete · deadline missed or untimed earlier save."
	elif progress.pi_arrived:
		prefix = "PI HAS ARRIVED"
		explanation.text = "Deadline missed · finish your investigation or restart the challenge."
	elif paused:
		prefix = "PAUSED"
		explanation.text = "Countdown on hold · resume to continue."
	countdown.text = "%s   %s" % [prefix, time_text(remaining)]
	var color = Color("f4d5a3")
	if remaining <= 600.0: color = Color("ffad9f")
	elif remaining <= 1800.0: color = Color("ffda75")
	countdown.add_theme_color_override("font_color", color)
	pause_button.text = "Resume" if paused else "Pause"
	pause_button.disabled = arrival_notice or bool(progress.finished)

func _build() -> void:
	blocker = ColorRect.new()
	blocker.color = Color("101725")
	blocker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(blocker)
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blocker.add_child(center)
	var message_panel = PanelContainer.new()
	message_panel.custom_minimum_size.x = 560
	center.add_child(message_panel)
	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 20)
	message_panel.add_child(column)
	pause_title = Label.new()
	pause_title.add_theme_font_size_override("font_size", 26)
	pause_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(pause_title)
	pause_text = Label.new()
	pause_text.custom_minimum_size.x = 520
	pause_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(pause_text)
	continue_button = Button.new()
	continue_button.custom_minimum_size.y = 44
	continue_button.pressed.connect(_continue)
	column.add_child(continue_button)
	blocker.hide()
	bar = PanelContainer.new()
	bar.name = "PIChallengeBar"
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = 14
	bar.offset_right = -14
	bar.offset_top = 10
	bar.offset_bottom = 65
	var style = StyleBoxFlat.new()
	style.bg_color = Color("151e30")
	style.border_color = Color("ad8250")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	bar.add_theme_stylebox_override("panel", style)
	add_child(bar)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	bar.add_child(row)
	countdown = Label.new()
	countdown.add_theme_font_size_override("font_size", 22)
	row.add_child(countdown)
	explanation = Label.new()
	explanation.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	explanation.clip_text = true
	explanation.add_theme_color_override("font_color", Color("e3e7ef"))
	explanation.add_theme_font_size_override("font_size", 14)
	row.add_child(explanation)
	pause_button = Button.new()
	pause_button.custom_minimum_size = Vector2(85, 35)
	pause_button.pressed.connect(func(): set_paused(not paused))
	row.add_child(pause_button)
