extends SceneTree
## Run with a separate XDG_DATA_HOME so persistence checks never touch a player's save.
const Rules = preload("res://scripts/case_rules.gd")
const Clock = preload("res://scripts/pi_challenge.gd")
var game
var checks = 0
var failures = 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PI CHALLENGE: " + message)

func settle() -> void:
	await process_frame
	await process_frame
	await process_frame

func press(key: int) -> void:
	var event = InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	game._input(event)

func new_game() -> void:
	game = load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	game.auto_save.stop()
	game.challenge_clock.set_process(false)
	await settle()

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	await new_game()
	game.state = Rules.fresh()
	game._refresh_ui()
	var clock = game.challenge_clock
	check(clock.progress.remaining_seconds == 7200.0, "fresh run gets 120 minutes")
	check(clock.countdown.text.contains("02:00:00"), "HH:MM:SS budget")
	check(Clock.time_text(3600) == "01:00:00" and Clock.time_text(59.1) == "00:01:00", "ceiling display avoids premature zero")
	clock.advance(120.5)
	check(is_equal_approx(clock.progress.remaining_seconds, 7079.5), "elapsed time is deducted")
	var draft_key = game.data.fields["7"].filter(func(field): return field[2] == "number")[0][0]
	game._puzzle()
	game.values[draft_key].text = "123.45"
	game._toggle_calculator()
	game.calculator.expression.text = "ln(exp(2))"
	clock.advance(10)
	check(is_equal_approx(clock.progress.remaining_seconds, 7069.5), "clue/form/calculator time counts")
	clock.set_paused(true)
	var before = clock.progress.remaining_seconds
	clock.advance(500)
	check(clock.progress.remaining_seconds == before, "manual pause freezes budget")
	check(clock.blocker.visible and not game.player.enabled and not game.mouse_captured, "pause covers reading and stops movement")
	press(KEY_F2)
	check(game.calculator.visible, "pause blocks calculator shortcut")
	press(KEY_ESCAPE)
	check(not clock.paused and not clock.blocker.visible, "Esc resumes")
	check(game.values[draft_key].text == "123.45", "pause keeps typed answer")
	check(game.calculator.expression.text == "ln(exp(2))", "pause keeps calculator expression")
	game._toggle_calculator()
	game.close_dialog()
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	game._focus_lost()
	before = clock.progress.remaining_seconds
	clock.advance(100)
	game._focus_returned()
	check(clock.paused and clock.progress.remaining_seconds == before, "switching apps holds time until explicit resume")
	check(not game.player.enabled, "focus return cannot bypass pause")
	press(KEY_ESCAPE)
	check(not clock.paused and game.player.enabled, "resume restores exploration")
	game._puzzle()
	game.values[draft_key].text = "99.99"
	game._toggle_calculator()
	game.calculator.expression.text = "7*8"
	clock.progress.remaining_seconds = 0.1
	clock.advance(1.0)
	await settle()
	check(clock.progress.remaining_seconds == 0.0 and clock.progress.pi_arrived, "deadline clamps to zero")
	check(clock.arrival_notice and clock.blocker.visible, "PI arrival shows once")
	check(game.values[draft_key].text == "99.99" and game.calculator.expression.text == "7*8", "expiry preserves current work")
	press(KEY_ESCAPE)
	clock.advance(300)
	await settle()
	check(not clock.arrival_notice and clock.progress.remaining_seconds == 0.0, "continue has no repeat arrival popup")
	check(game.overlay.visible and game.calculator.visible, "continue restores form and calculator")
	game.save_progress()
	game.queue_free()
	await settle()
	await new_game()
	clock = game.challenge_clock
	check(clock.progress.pi_arrived and clock.progress.remaining_seconds == 0, "missed deadline survives reload")
	# A pre-update save retains completed floors and gets a fresh countdown.
	game.state = Rules.fresh()
	game.state.completed["7"] = "earlier result"
	game.state.floor = 6
	game.state.lowest = 6
	game._refresh_ui()
	clock = game.challenge_clock
	check(game.state.completed.has("7") and clock.progress.remaining_seconds == 7200, "old save migration preserves lesson progress")
	clock.advance(123.75)
	var saved = clock.progress.remaining_seconds
	game.save_progress()
	game.queue_free()
	await settle()
	await new_game()
	clock = game.challenge_clock
	check(is_equal_approx(clock.progress.remaining_seconds, saved), "save/reload preserves fractional remaining time without offline deduction")
	# Exercise the actual lobby finish entry point and stop timing afterward.
	game.state.floor = 1
	game.state.report_ready = true
	game.state.fit = {"f": 0.7, "t": 2.4}
	game.state.validation = {"f": 0.2, "t": 1.2}
	game.state.contamination_workup = {"carbon_excess": 0.5653, "standard_u_excess": 0.01414}
	game.state.diagnosis = Rules.Diagnosis.summary(game.state)
	game._finish()
	check(game.state.escaped and clock.progress.finished and clock.progress.completed_before_pi, "front-exit completion awards on-time result")
	var completed_at = clock.progress.remaining_seconds
	clock.advance(500)
	check(clock.progress.remaining_seconds == completed_at, "clock stays frozen after checkout")
	check(game.dialog_body.find_children("*", "RichTextLabel", true, false)[0].text.contains("remaining"), "completion reports remaining time")
	game.close_dialog()
	game._confirm_restart()
	var restart_buttons = game.dialog_body.find_children("*", "Button", true, false)
	for button in restart_buttons:
		if button.text.begins_with("Clear progress"):
			button.pressed.emit()
	check(game.state.floor == 7 and game.state.completed.is_empty() and clock.progress.remaining_seconds == 7200, "confirmed restart resets all floors and timer")
	game.state.report_ready = true
	game.state.fit = {"f": 0.7, "t": 2.4}
	game.state.validation = {"f": 0.2, "t": 1.2}
	game.state.contamination_workup = {"carbon_excess": 0.5653, "standard_u_excess": 0.01414}
	game.state.diagnosis = Rules.Diagnosis.summary(game.state)
	clock.progress.remaining_seconds = 0.0
	clock.progress.pi_arrived = true
	game._finish()
	check(clock.progress.finished and not clock.progress.completed_before_pi, "finishing after PI arrival records missed deadline")
	# The permanent bar, reading panel and draggable calculator share clear space.
	for dimensions in [Vector2i(1100, 700), Vector2i(1360, 860)]:
		root.size = dimensions
		await settle()
		check(game.ui.get_global_rect().encloses(clock.bar.get_global_rect()), "timer fits viewport " + str(dimensions))
		check(clock.countdown.size.x >= clock.countdown.get_minimum_size().x, "countdown is fully visible " + str(dimensions))
		game._toggle_calculator()
		await settle()
		check(game.calculator.panel.position.y >= clock.bar.get_global_rect().end.y, "calculator header clears clock " + str(dimensions))
		game._toggle_calculator()
	check(not game.data.evidence["5"].is_empty(), "scientific evidence remains available")
	game.queue_free()
	await process_frame
	print("PI CHALLENGE TESTS: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
