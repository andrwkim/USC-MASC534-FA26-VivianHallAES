extends Node3D
## Entry point: imports case data, loads one native floor scene at a time,
## and presents evidence/puzzles through Godot Control nodes.
## No Python, plugins or external assets are required to run this project.
const Diagnosis = preload("res://scripts/diagnosis_rules.gd")
const Rules = preload("res://scripts/case_rules.gd")
const PlayerScript = preload("res://scripts/player.gd")
const ChartScript = preload("res://scripts/chart.gd")
const ExplorerScript = preload("res://scripts/explorer.gd")
const NightAtmosphere = preload("res://scripts/night_atmosphere.gd")
const CalculatorPanel = preload("res://scripts/calculator_panel.gd")
const PIChallenge = preload("res://scripts/pi_challenge.gd")
const SAVE_PATH = "user://vivian_aes_contamination_v4_progress.json"

var data: Dictionary
var state: Dictionary
var player: CharacterBody3D
const FloorSuites = preload("res://scripts/floor_suites.gd")
var suites = FloorSuites.new()
var floor_scene: Node3D
var ui: Control
var header: Label
var footer: Label
var evidence_status: Label
var stats: Label
var room_title: Label
var progress: ProgressBar
var floor_buttons: Dictionary = {}
var station_buttons: Array = []
var overlay: ColorRect
var dialog_title: Label
var dialog_body: VBoxContainer
var dialog_scroll: ScrollContainer
var feedback: Label
var hints_text: RichTextLabel
var values: Dictionary = {}
var drafts: Dictionary = {}
var form_floor = 0
var chart: Control
var map_text: RichTextLabel
var scan_text: RichTextLabel
var probe: OptionButton
var scan_length: OptionButton
var scan_angle: LineEdit
var auto_save: Timer
var elevator: Node3D
var elevator_in_transit=false
var transit_label: Label
var elevator_floor_buttons={}
var busy = false
var dialog_kicker: Label
var modal_margin: MarginContainer
var resume_button: Button
var reticle: Control
var external_dialog_open = false
var recapture_on_focus = false
var mouse_captured = false
var table_host: VBoxContainer
var scan_table_host: VBoxContainer
var body_font: SystemFont
var heading_font: SystemFont
var number_font: SystemFont
var calculator: Control
var calculator_resume_exploration=false
var night_environment: Environment
var flashlight: SpotLight3D
var flashlight_button: Button
var ambience_enabled=true
var ambience: AudioStreamPlayer
var ambience_button: Button
var night_visibility: HSlider
var access_panel: PanelContainer
var access_tab: Button
var access_resume_exploration=false
var question_feedback: Dictionary = {}
var question_messages: Dictionary = {}
var challenge_clock: Control
var arrival_notice_pending = false
var challenge_resume_exploration = false

func _ready() -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string("res://data/case.json"))
	data.question_help = JSON.parse_string(FileAccess.get_file_as_string("res://data/question_help.json"))
	state = Rules.fresh()
	_load_progress()
	_setup_lighting()
	_build_ui()
	player = PlayerScript.new()
	player.name = "Player"
	add_child(player)
	_setup_flashlight()
	player.interaction_requested.connect(interact)
	player.route_finished.connect(_arrive_at_station)
	_build_floor(false)
	_refresh_ui()
	auto_save = Timer.new()
	auto_save.wait_time = 5.0
	auto_save.autostart = true
	auto_save.timeout.connect(save_progress)
	add_child(auto_save)
	get_tree().auto_accept_quit = false
	get_window().focus_exited.connect(_focus_lost)
	get_window().focus_entered.connect(_focus_returned)
	_set_mouse_capture(true)

func _exit_tree() -> void:
	if is_instance_valid(ambience):
		ambience.stop()
		ambience.stream=null

func _notification(what: int) -> void:
	# Application focus excludes our own file-picker windows. A desktop/app
	# switch pauses the challenge; opening a game dialog keeps the clock running.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(challenge_clock):
		challenge_clock.set_paused(true)
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_progress()
		get_tree().quit()

func _setup_lighting() -> void:
	night_environment=Environment.new()
	night_environment.background_mode=Environment.BG_COLOR
	night_environment.background_color=Color("080f20")
	night_environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	night_environment.ambient_light_color=Color("8c9fb9")
	night_environment.ambient_light_energy=0.20
	night_environment.tonemap_mode=Environment.TONE_MAPPER_LINEAR
	var world=WorldEnvironment.new()
	world.name="NightEnvironment"
	world.environment=night_environment
	add_child(world)
	var moon=DirectionalLight3D.new()
	moon.name="Moonlight"
	moon.rotation_degrees=Vector3(-35,-30,0)
	moon.light_color=Color("9fb5df")
	moon.light_energy=0.10
	moon.shadow_enabled=true
	add_child(moon)
	ambience=AudioStreamPlayer.new()
	ambience.name="VentilationAmbience"
	var sound=load("res://assets/audio/night_ventilation.wav") as AudioStreamWAV
	sound.loop_mode=AudioStreamWAV.LOOP_FORWARD
	sound.loop_begin=0
	sound.loop_end=sound.data.size()/2
	ambience.stream=sound
	ambience.volume_db=-24.0
	add_child(ambience)
	# Automated headless runs have no audible output or mixer lifecycle.
	if DisplayServer.get_name()!="headless":ambience.play()

func _setup_flashlight() -> void:
	flashlight=SpotLight3D.new()
	flashlight.name="Flashlight"
	flashlight.position=Vector3(0.14,-0.10,-0.08)
	flashlight.light_color=Color("fff0d9")
	flashlight.light_energy=2.0
	flashlight.light_specular=0.15
	flashlight.spot_angle=34.0
	flashlight.spot_range=10.0
	flashlight.spot_attenuation=0.65
	flashlight.spot_angle_attenuation=0.8
	flashlight.shadow_enabled=true
	flashlight.shadow_bias=0.03
	player.camera.add_child(flashlight)

func _toggle_flashlight() -> void:
	if not is_instance_valid(flashlight):return
	flashlight.visible=not flashlight.visible
	flashlight_button.text="Flashlight · F: "+("ON" if flashlight.visible else "OFF")

func _toggle_ambience() -> void:
	ambience_enabled=not ambience_enabled
	if not ambience_enabled:ambience.stop()
	elif DisplayServer.get_name()!="headless":ambience.play()
	ambience_button.text="Room hum: "+("ON" if ambience_enabled else "OFF")

func _night_hud_theme() -> Theme:
	# Apply only to navigation chrome. Paper records, equations, forms and the
	# calculator continue inheriting the original high-contrast reading theme.
	var hud=ui.theme.duplicate() as Theme
	hud.set_stylebox("panel","PanelContainer",_style(Color("15202b"),Color("50606b")))
	for type in ["Label","Button","OptionButton"]:
		for state_color in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
			hud.set_color(state_color,type,Color("e2e8e4"))
	hud.set_color("font_disabled_color","Button",Color("82909b"))
	hud.set_stylebox("normal","Button",_style(Color("263845"),Color("586c75")))
	hud.set_stylebox("hover","Button",_style(Color("3c515c"),Color("d6b47c")))
	hud.set_stylebox("pressed","Button",_style(Color("536272"),Color("e9c287")))
	return hud

func room() -> Dictionary:
	return suites.room_data

func station_names() -> Array:
	var f = str(int(state.floor))
	var names = [data.main_stations[f]]
	for i in range(3):
		names.append(data.artifacts[f][i].title)
	names.append("Front exit" if int(state.floor)==1 else "Walk into elevator")
	if int(state.floor)==1:names.append("Walk into elevator")
	for record in suites.lab_catalog[f].records:
		names.append("Lab · "+str(record.object))
	return names

func _build_floor(entering: bool) -> void:
	if is_instance_valid(floor_scene):
		remove_child(floor_scene)
		floor_scene.queue_free()
	var scene = load("res://scenes/floors/Floor%d.tscn" % int(state.floor)) as PackedScene
	floor_scene = scene.instantiate()
	floor_scene.name = "CurrentFloor"
	add_child(floor_scene)
	suites.build(floor_scene, int(state.floor), data.rooms[str(int(state.floor))])
	NightAtmosphere.dress(floor_scene,int(state.floor))
	elevator=floor_scene.get_node("Elevator")
	elevator.configure(int(state.floor),int(state.lowest))
	elevator.destination_requested.connect(_ride_elevator)
	player.velocity = Vector3.ZERO
	player.route.clear()
	player.dragging = false
	player.global_position = Vector3(5.5,0.08,12.8) if entering else Vector3(5.5,0.08,9.8)
	player.rotation.y = 0.0
	player.camera.rotation.x = -0.035
	if not entering and state.has("player"):
		var p = state.player
		if p is Array and p.size()==2 and can_stand(Vector2(float(p[0]),float(p[1]))):
			player.global_position = Vector3(float(p[0]),0.08,float(p[1]))
	var saved_doors: Dictionary = state.get("lab_doors",{}).get(str(int(state.floor)),{})
	for door in suites.lab_doors:
		door.player=player
		door.restore(saved_doors.get(str(door.name),false))
		door.changed.connect(_remember_lab_door.bind(str(int(state.floor)),str(door.name)))
	if state.escaped and int(state.floor)==1:
		_release_doors()

func _remember_lab_door(opened: bool, floor_key: String, door_name: String) -> void:
	if not state.has("lab_doors"): state.lab_doors={}
	if not state.lab_doors.has(floor_key): state.lab_doors[floor_key]={}
	state.lab_doors[floor_key][door_name]=opened

func _load_progress() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		var prior_path="user://vivian_aes_scope_v3_progress.json"
		if FileAccess.file_exists(prior_path):
			var prior=JSON.parse_string(FileAccess.get_file_as_string(prior_path))
			if prior is Dictionary and prior.get("version")==3 and prior.get("completed") is Dictionary and prior.get("notes") is Array:
				state.merge(Diagnosis.upgrade_scope_save(prior),true)
				_refresh_record_sources()
		return
	var old = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if old is Dictionary and old.get("version")==4 and int(old.get("floor",0)) in range(1,8) and int(old.get("lowest",0)) in range(1,8):
		if old.get("completed") is Dictionary and old.get("inspected") is Dictionary and old.get("notes") is Array and old.get("scans") is Array:
			state.merge(old,true)
			_refresh_record_sources()

func _refresh_record_sources() -> void:
	# Evidence indices and assessment answers are unchanged. Attribute older
	# science-edition transcriptions without resetting progress or adding duplicates.
	for note in state.notes:
		var key=str(int(note.get("floor",0)))
		if not data.artifacts.has(key): continue
		if note.get("title","")=="Method card":
			note.text=data.evidence[key]
			continue
		for i in range(3):
			var source=data.artifacts[key][i]
			if note.get("title","") in [source.title,source.legacy_title]:
				note.title=source.title
				note.text=data.clues[key][i][1]
				note.source=source.duplicate(true)
				break

func save_progress() -> void:
	if not is_instance_valid(player):
		return
	state.player = [player.global_position.x,player.global_position.z]
	var file = FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(state,"\t"))

func _theme() -> Theme:
	var theme = Theme.new()
	theme.default_font_size = 17
	body_font = SystemFont.new()
	body_font.font_names = PackedStringArray(["Segoe UI","Inter","Noto Sans","DejaVu Sans"])
	body_font.font_weight = 400
	heading_font = SystemFont.new()
	heading_font.font_names = body_font.font_names
	heading_font.font_weight = 650
	number_font = SystemFont.new()
	number_font.font_names = PackedStringArray(["Consolas","Cascadia Mono","DejaVu Sans Mono"])
	theme.default_font = body_font
	theme.set_font("normal_font","RichTextLabel",body_font)
	theme.set_font("bold_font","RichTextLabel",heading_font)
	theme.set_font_size("normal_font_size","RichTextLabel",18)
	theme.set_constant("line_separation","RichTextLabel",5)
	theme.set_constant("paragraph_separation","RichTextLabel",12)
	for type in ["Label","CheckBox","Button","OptionButton","LineEdit"]:
		for state_color in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
			theme.set_color(state_color,type,Color("213d4b"))
		theme.set_color("font_disabled_color",type,Color("647981"))
	# RichTextLabel uses DEFAULT_COLOR, not Label's font_color theme item.
	# Without this, evidence is white text on the light panel even when its data
	# and layout are correct. Keep the override here AND in _rich below.
	theme.set_color("default_color","RichTextLabel",Color("213d4b"))
	theme.set_color("font_selected_color","RichTextLabel",Color.WHITE)
	theme.set_color("selection_color","RichTextLabel",Color("236b77"))
	theme.set_color("font_placeholder_color","LineEdit",Color("526d78"))
	theme.set_color("font_uneditable_color","LineEdit",Color("526d78"))
	var normal = _style(Color("e7f0f1"),Color("9cb8bd"))
	var hover = _style(Color("cfE4e7"),Color("589aab"))
	for type in ["Button","OptionButton"]:
		theme.set_stylebox("normal",type,normal)
		theme.set_stylebox("hover",type,hover)
		theme.set_stylebox("pressed",type,_style(Color("ffd05a"),Color("b59030")))
		theme.set_stylebox("focus",type,_style(Color(0,0,0,0),Color("b77520")))
	theme.set_stylebox("normal","LineEdit",_style(Color.WHITE,Color("8da9b0")))
	theme.set_stylebox("focus","LineEdit",_style(Color.WHITE,Color("b77520")))
	theme.set_color("caret_color","LineEdit",Color("213d4b"))
	theme.set_color("font_selected_color","LineEdit",Color.WHITE)
	theme.set_stylebox("panel","PanelContainer",_style(Color("fffef8"),Color("b9d0d0")))
	return theme

func _style(background: Color, border: Color) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left=12
	style.content_margin_right=12
	style.content_margin_top=8
	style.content_margin_bottom=8
	return style

func _label(parent: Node, text: String, font_size=16) -> Label:
	var label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size",font_size)
	if font_size>=18: label.add_theme_font_override("font",heading_font)
	parent.add_child(label)
	return label

func _button(parent: Node, text: String, callback: Callable) -> Button:
	var button = Button.new()
	button.text = text
	button.custom_minimum_size.y=40
	if text.begins_with("Submit") or text.begins_with("Clock out"):
		button.add_theme_stylebox_override("normal",_style(Color("ffe09a"),Color("d3ac51")))
		button.add_theme_stylebox_override("hover",_style(Color("ffedbd"),Color("c29735")))
	button.pressed.connect(func():
		if not elevator_in_transit:callback.call())
	parent.add_child(button)
	return button

func _rich(parent: Node, text: String) -> RichTextLabel:
	var label = RichTextLabel.new()
	# A local override protects dynamically created clue/notebook widgets even
	# when they are later reparented or the surrounding theme is changed.
	label.add_theme_color_override("default_color",Color("213d4b"))
	label.add_theme_color_override("font_selected_color",Color.WHITE)
	label.add_theme_color_override("selection_color",Color("236b77"))
	label.selection_enabled = true
	# Only authored lesson markup is parsed; ordinary text stays literal.
	# The formulas are bundled textures, so no runtime math plugin is needed.
	label.bbcode_enabled = text.contains("[b]") or text.contains("[img ")
	label.text = text
	label.set_meta("source_text",text)
	label.fit_content = true
	label.scroll_active = false
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(label)
	return label

func _build_ui() -> void:
	var layer = CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.theme = _theme()
	layer.add_child(ui)
	var margin = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+side,14)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(margin)
	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation",10)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_top",80)
	margin.add_child(column)
	var top_panel = PanelContainer.new()
	top_panel.theme=_night_hud_theme()
	column.add_child(top_panel)
	var top = HBoxContainer.new()
	top_panel.add_child(top)
	var titles = VBoxContainer.new()
	titles.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	top.add_child(titles)
	_label(titles,"VIVIAN HALL  /  AFTER HOURS",26).add_theme_color_override("font_color",Color("e4be83"))
	header = _label(titles,"",16)
	header.clip_text=true
	_button(top,"How to play",_help)
	_button(top,"Scope & science",_science_library)
	_button(top,"Notebook",_notebook)
	_button(top,"Calculator · F2",_toggle_calculator)
	_button(top,"Export",_export)
	_button(top,"Restart",_confirm_restart)
	progress = ProgressBar.new()
	progress.max_value = 7
	progress.show_percentage = false
	progress.custom_minimum_size.y=7
	column.add_child(progress)
	var middle = HBoxContainer.new()
	middle.size_flags_vertical=Control.SIZE_EXPAND_FILL
	middle.mouse_filter=Control.MOUSE_FILTER_IGNORE
	column.add_child(middle)
	var space = Control.new()
	space.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	space.mouse_filter=Control.MOUSE_FILTER_IGNORE
	middle.add_child(space)
	var access_dock=HBoxContainer.new()
	access_dock.name="BuildingAccessDock"
	access_dock.mouse_filter=Control.MOUSE_FILTER_IGNORE
	middle.add_child(access_dock)
	access_tab=_button(access_dock,"ACCESS\n[B]\n◀",_toggle_building_access)
	access_tab.name="BuildingAccessTab"
	access_tab.add_theme_font_size_override("font_size",14)
	access_tab.theme=_night_hud_theme()
	access_tab.custom_minimum_size=Vector2(58,128)
	access_tab.size_flags_horizontal=Control.SIZE_SHRINK_END
	access_tab.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	access_tab.tooltip_text="Building access · B to open or close"
	access_tab.toggle_mode=true
	var sidebar=PanelContainer.new()
	access_panel=sidebar
	sidebar.name="BuildingAccessPanel"
	sidebar.theme=_night_hud_theme()
	sidebar.custom_minimum_size.x=280
	access_dock.add_child(sidebar)
	sidebar.hide()
	var side = VBoxContainer.new()
	side.add_theme_constant_override("separation",10)
	var side_scroll=ScrollContainer.new()
	side_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	side_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	sidebar.add_child(side_scroll)
	side.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	side_scroll.add_child(side)
	_label(side,"BUILDING ACCESS",19)
	var floors = HBoxContainer.new()
	side.add_child(floors)
	for f in range(7,0,-1):
		var floor_value = f
		var button = _button(floors,str(f),func(): _request_floor(floor_value))
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size",15)
		floor_buttons[f]=button
	room_title = _label(side,"",16)
	room_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	room_title.custom_minimum_size.x=250
	_label(side,"WALK TO A STATION",15)
	for i in range(8):
		var index = i
		var button = _button(side,"",func(): travel(index))
		button.alignment=HORIZONTAL_ALIGNMENT_LEFT
		button.clip_text=true
		station_buttons.append(button)
	evidence_status=_label(side,"")
	evidence_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	stats=_label(side,"")
	flashlight_button=_button(side,"Flashlight · F: ON",_toggle_flashlight)
	ambience_button=_button(side,"Room hum: ON",_toggle_ambience)
	_label(side,"Night visibility",14)
	night_visibility=HSlider.new()
	night_visibility.min_value=0.12
	night_visibility.max_value=0.45
	night_visibility.step=0.01
	night_visibility.value=0.20
	night_visibility.tooltip_text="Raise room fill light if the shadows are too dark. Reading panels stay unchanged."
	night_visibility.value_changed.connect(func(value):night_environment.ambient_light_energy=value)
	side.add_child(night_visibility)
	var instructions=_label(side,"W/S: walk · Shift: sprint\nA/D: strafe · arrows: turn / walk\nMouse: look · Space: jump\nF: flashlight · B: building access\nEsc / M: release or capture cursor\nE: interact · N: notebook\nF11: fullscreen\n\nButtons walk automatically.\nF2: calculator / equation tools\n\nPI countdown: 2 hours.\nUse Pause for a break.",14)
	instructions.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var footer_panel=PanelContainer.new()
	footer_panel.theme=_night_hud_theme()
	column.add_child(footer_panel)
	var footer_row=HBoxContainer.new()
	footer_panel.add_child(footer_row)
	footer=_label(footer_row,"")
	footer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_button(footer_row,"Interact · E",interact)
	reticle=preload("res://scripts/reticle.gd").new()
	reticle.custom_minimum_size=Vector2(24,24)
	reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	reticle.offset_left=-12
	reticle.offset_right=12
	reticle.offset_top=-12
	reticle.offset_bottom=12
	reticle.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(reticle)
	transit_label=_label(ui,"",23)
	transit_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	transit_label.offset_left=-290
	transit_label.offset_right=290
	transit_label.offset_top=110
	transit_label.offset_bottom=155
	transit_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	transit_label.add_theme_color_override("font_color",Color("213d4b"))
	transit_label.add_theme_stylebox_override("normal",_style(Color("ffe7a4"),Color("d4b159")))
	transit_label.hide()
	resume_button=Button.new()
	resume_button.text="Resume exploring  ·  click here or press Esc / M"
	resume_button.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	resume_button.offset_left=-235
	resume_button.offset_right=235
	resume_button.offset_top=-100
	resume_button.offset_bottom=-52
	resume_button.pressed.connect(func(): _set_mouse_capture(true))
	ui.add_child(resume_button)
	resume_button.hide()
	# Modal overlay intercepts mouse input. The player is disabled while it is up.
	overlay=ColorRect.new()
	overlay.color=Color(0.10,0.20,0.25,0.64)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter=Control.MOUSE_FILTER_STOP
	ui.add_child(overlay)
	modal_margin=MarginContainer.new()
	modal_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal_margin.add_theme_constant_override("margin_left",170)
	modal_margin.add_theme_constant_override("margin_right",170)
	modal_margin.add_theme_constant_override("margin_top",80)
	modal_margin.add_theme_constant_override("margin_bottom",35)
	overlay.add_child(modal_margin)
	var panel=PanelContainer.new()
	modal_margin.add_child(panel)
	var modal_column=VBoxContainer.new()
	modal_column.add_theme_constant_override("separation",12)
	panel.add_child(modal_column)
	var heading=HBoxContainer.new()
	modal_column.add_child(heading)
	var heading_group=VBoxContainer.new()
	heading_group.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading_group.add_theme_constant_override("separation",4)
	heading.add_child(heading_group)
	dialog_kicker=_label(heading_group,"VH–Cu–17  /  CASE EVIDENCE",12)
	dialog_kicker.add_theme_color_override("font_color",Color("356d78"))
	dialog_title=_label(heading_group,"",29)
	dialog_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_button(heading,"Calculator · F2",_toggle_calculator)
	var back=_button(heading,"Back to lab · Esc",close_dialog)
	back.add_theme_stylebox_override("normal",_style(Color("ffe7a4"),Color("d4b159")))
	dialog_scroll=ScrollContainer.new()
	dialog_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	dialog_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	modal_column.add_child(dialog_scroll)
	dialog_body=VBoxContainer.new()
	dialog_body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	dialog_body.add_theme_constant_override("separation",20)
	dialog_scroll.add_child(dialog_body)
	overlay.hide()
	ui.resized.connect(_resize_reading_panel)
	_resize_reading_panel()
	calculator=CalculatorPanel.new()
	ui.add_child(calculator)
	calculator.close_requested.connect(_toggle_calculator)
	challenge_clock = PIChallenge.new()
	ui.add_child(challenge_clock)
	challenge_clock.bind_state(state)
	challenge_clock.pause_changed.connect(_challenge_pause_changed)
	challenge_clock.arrived.connect(func(): arrival_notice_pending = true)
	challenge_clock.checkpoint_requested.connect(save_progress)

func _refresh_ui() -> void:
	if not is_instance_valid(header):
		return
	challenge_clock.bind_state(state)
	var f = int(state.floor)
	header.text = "CHECKED OUT · GOOD NIGHT" if state.escaped else "FLOOR %d · %s · %d / 7 CLEARED" % [f,data.titles[str(f)],state.completed.size()]
	progress.value=state.completed.size()
	for floor_value in floor_buttons:
		var button=floor_buttons[floor_value]
		button.disabled=busy or int(floor_value)<int(state.lowest)
		button.text=str(floor_value)+( "✓" if state.completed.has(str(floor_value)) else "")
		button.modulate=Color("ffd05a") if floor_value==f else Color.WHITE
	var names=station_names()
	var lab = suites.lab_catalog[str(f)]
	var first_lab = data.rooms[str(f)].stations.size()
	for i in range(station_buttons.size()):
		station_buttons[i].visible=i<names.size()
		if i>=names.size():continue
		station_buttons[i].text=names[i]
		station_buttons[i].tooltip_text=suites.NAMES[f][i] if i < 4 else names[i]
		if i>=first_lab:
			station_buttons[i].tooltip_text = "%s · %s"%[lab.name,lab.records[i-first_lab].title]
	if is_instance_valid(elevator):elevator.configure(f,int(state.lowest))
	room_title.text=room().name
	var lab_notes = 0
	for note in state.notes:
		if int(note.floor)==f and note.get("source",{}).get("collection","")=="lab":
			lab_notes += 1
	evidence_status.text="Evidence packet: %d / 3\nAll three records required.\nOptional lab clues: %d / 2" % [state.inspected.get(str(f),[]).size(),lab_notes]
	var attempts=0
	var hints=0
	for n in state.attempts.values(): attempts+=int(n)
	for n in state.hints.values(): hints+=int(n)
	var automatic_clues = 0
	for floor_clues in state.get("question_clues",{}).values():
		automatic_clues += floor_clues.size()
	stats.text="Submissions: %d\nHints revealed: %d\nQuestion clues unlocked: %d" % [attempts,hints,automatic_clues]

func _process(_delta: float) -> void:
	if not is_instance_valid(player): return
	if arrival_notice_pending and not busy and not elevator_in_transit and not external_dialog_open:
		arrival_notice_pending = false
		challenge_clock.show_arrival()
	if challenge_clock.paused:
		return
	if elevator_in_transit:
		footer.text="Elevator in transit · movement and floor buttons pause until arrival."
		return
	if is_instance_valid(elevator) and elevator.inside(player.global_position) and mouse_captured and not overlay.visible:
		var aim=elevator.aimed_floor(player.camera)
		if aim>0:
			footer.text="Floor %d · %s"%[aim,"press E or left click" if elevator.available(aim) else ("you are here" if aim==int(state.floor) else "locked · complete the preceding lesson")]
		else:footer.text="Inside elevator · aim at a floor and press E / click, or press E for the panel. Walk out to return to the lab."
		return
	if not mouse_captured and not overlay.visible:
		footer.text="Cursor released · choose a menu or station, or press Esc / M to resume exploring."
		return
	var door = suites.reachable_door()
	if door!=null:
		footer.text=door.prompt()
		return
	var index=neighboring()
	footer.text=interaction_prompt(index)+" · press E" if index>=0 else ("Walking to station…" if not player.route.is_empty() else "Explore the signed rooms or press B for walking shortcuts.")

func interaction_prompt(index: int) -> String:
	if index>=suites.lab_start: return "Inspect "+str(suites.lab.records[index-suites.lab_start].title)
	if index==0 or index>=4: return station_names()[index]
	var source=data.artifacts[str(int(state.floor))][index-1]
	var verb="Inspect " if source.kind=="sample_tray" else "Read "
	return verb+source.title

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and mouse_captured and not overlay.visible and not busy:
		if is_instance_valid(elevator) and elevator.inside(player.global_position):
			var floor_number=elevator.aimed_floor(player.camera)
			if floor_number>0:elevator.press_floor(floor_number)
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode==KEY_F and not overlay.visible and not _calculator_open():
			_toggle_flashlight()
		if event.physical_keycode==KEY_F11:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)


func can_stand(p: Vector2) -> bool:
	return suites.can_stand(p)

func route_to(start: Vector2, goal: Vector2) -> Array:
	return suites.route_to(start, goal)

func neighboring() -> int:
	var best=1.3
	var index=-1
	for i in range(room().stations.size()):
		var target=room().stations[i]
		var distance=Vector2(target.x-player.global_position.x,target.y-player.global_position.z).length()
		if i==FloorSuites.EXHIBIT_STATION[int(state.floor)]:
			# Read the display while standing close to the wall or beside its log.
			var front = Vector2(target.x,target.y)
			var device = room().devices[i]
			var desk = floor_scene.get_node("StationDesk%d"%i)
			var visitor = Vector2(player.position.x,player.position.z)
			var end = Vector2(device.x,device.y)
			var near_print = Geometry2D.get_closest_point_to_segment(visitor,front,end)
			var near_log = Vector2(front.x,desk.position.z)
			distance = minf(visitor.distance_to(near_print),visitor.distance_to(near_log))
		if distance<best:
			best=distance
			index=i
	return index

func travel(index: int) -> void:
	if overlay.visible or busy or _calculator_open() or index<0 or index>=room().stations.size(): return
	var target=room().stations[index]
	player.route=route_to(Vector2(player.position.x,player.position.z),Vector2(target.x,target.y))
	player.auto_target=index
	_set_mouse_capture(true)
	if player.route.is_empty(): footer.text="No route found. Move away from furniture and try again."

func _arrive_at_station() -> void:
	# An automatic arrival opens the lift controls. Only a deliberate E/click
	# should press whichever cabin button the camera happens to be facing.
	if player.auto_target==elevator_station_index() and elevator.inside(player.global_position):
		_elevator()
	else:
		_interact_with_station()

func interact() -> void:
	if overlay.visible or busy or _calculator_open() or challenge_clock.paused: return
	if is_instance_valid(elevator) and elevator.inside(player.global_position):
		var destination=elevator.aimed_floor(player.camera)
		if destination>0:elevator.press_floor(destination)
		else:_elevator()
		return
	var door = suites.reachable_door()
	if door!=null:
		player.route.clear()
		door.request(not door.opened)
		return
	_interact_with_station()

func _interact_with_station() -> void:
	var index=neighboring()
	if index<0: return
	var device=room().devices[index]
	var offset=Vector2(device.x-player.position.x,device.y-player.position.z)
	player.rotation.y=atan2(-offset.x,-offset.y)
	player.camera.rotation.x=-0.035
	if index==4 and int(state.floor)==1: _front_exit()
	elif index==elevator_station_index(): _elevator()
	elif index>=suites.lab_start: _inspect_lab(index-suites.lab_start)
	elif index>0: _inspect(index)
	else: _puzzle()

func open_dialog(title: String) -> void:
	if form_floor>0: _remember_draft()
	form_floor=0
	values.clear()
	for child in dialog_body.get_children():
		dialog_body.remove_child(child)
		child.queue_free()
	dialog_title.text=title
	dialog_kicker.text="VH–Cu–17   /   FLOOR %d   /   %s" % [int(state.floor),data.titles[str(int(state.floor))].to_upper()]
	dialog_scroll.scroll_vertical=0
	overlay.show()
	player.enabled=false
	player.route.clear()
	player.dragging=false
	_set_mouse_capture(false)

func close_dialog() -> void:
	if form_floor>0: _remember_draft()
	form_floor=0
	overlay.hide()
	player.dragging=false
	get_viewport().gui_release_focus()
	_set_mouse_capture(true)

func _remember_draft() -> void:
	drafts[str(form_floor)]=collect_answers()

func _note(title: String, text: String, source: Dictionary = {}) -> void:
	for note in state.notes:
		if int(note.floor)==int(state.floor) and note.title==title:
			note.text=text
			if not source.is_empty(): note.source=source.duplicate(true)
			save_progress()
			return
	state.notes.append({"floor":int(state.floor),"title":title,"text":text,"source":source.duplicate(true)})
	save_progress()

func _inspect(index: int) -> void:
	var record=data.clues[str(int(state.floor))][index-1]
	open_dialog(record[0])
	_record_card(dialog_body,record[0],record[1],"EXHIBIT %02d / FLOOR %d" % [index,int(state.floor)],data.artifacts[str(int(state.floor))][index-1])

	var key=str(int(state.floor))
	if not state.inspected.has(key): state.inspected[key]=[]
	if not index in state.inspected[key]: state.inspected[key].append(index)
	_note(record[0],record[1],data.artifacts[str(int(state.floor))][index-1])
	_rich(dialog_body,"Saved to your notebook with its source. The original stays here.")
	_refresh_ui()

func _inspect_lab(slot: int) -> void:
	var record: Dictionary = suites.lab.records[slot]
	var room_name: String = suites.lab.name
	var source = {
		"collection":"lab", "kind":record.kind, "record_id":"VH-LAB-%d-%s"%[int(state.floor),char(65+slot)],
		"date":"After-hours shift","author":"VH surface analysis group","location":room_name,
		"status":"Optional case clue","source":"VH–Cu–17 simulated case file",
		"archive":room_name+" / "+str(record.object)
	}
	var entry = "[b]What you found[/b]\n%s\n\n[b]How it helps the diagnosis[/b]\n%s"%[record.observation,record.case_link]
	open_dialog(record.title)
	_record_card(dialog_body,record.title,entry,"LAB CLUE / FLOOR %d"%int(state.floor),source)
	_note(record.title,entry,source)
	_rich(dialog_body,"A copy is in your notebook under Laboratory clues. The original stays on the bench.")
	_refresh_ui()

func elevator_station_index() -> int:
	return 5 if int(state.floor)==1 else 4

func _front_exit() -> void:
	open_dialog("Front exit")
	_rich(dialog_body,"Contamination diagnosis accepted. You may finally clock out." if state.report_ready else "Identify the contamination defect and approve the final report before checking out.")
	_button(dialog_body,"Clock out and go home",_finish).disabled=not state.report_ready

func _request_floor(number: int) -> void:
	# Sidebar floor shortcuts now take the player to the physical elevator.
	if busy or _calculator_open() or number<1 or number>7 or number<int(state.lowest) or number==int(state.floor):return
	if overlay.visible:close_dialog()
	if elevator.inside(player.global_position):
		_ride_elevator(number)
	else:
		travel(elevator_station_index())

func _elevator() -> void:
	if busy:return
	if not elevator.inside(player.global_position):
		open_dialog("Step inside the elevator")
		_rich(dialog_body,"The elevator is at the REAR of this floor. Enter fully, aim at an available floor button, then press E or left-click. Press E elsewhere inside for the larger control panel.")
		_button(dialog_body,"Walk into elevator",func():
			close_dialog()
			travel(elevator_station_index()))
		return
	open_dialog("Elevator / floor %d"%int(state.floor))
	_rich(dialog_body,"Choose a floor: green = available, gold = current, gray = locked. Complete this floor’s tasks to unlock the next. Close this panel to use the cabin buttons or walk out.")
	var grid=GridContainer.new()
	grid.columns=3
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",12)
	dialog_body.add_child(grid)
	elevator_floor_buttons.clear()
	for floor_value in range(7,0,-1):
		var number=floor_value
		var status="HERE" if number==int(state.floor) else ("AVAILABLE" if elevator.available(number) else "LOCKED")
		var button=_button(grid,"%d  /  %s"%[number,status],func(): _ride_elevator(number))
		button.custom_minimum_size=Vector2(190,64)
		button.tooltip_text=data.titles[str(number)]
		button.disabled=not elevator.available(number)
		elevator_floor_buttons[number]=button

func _ride_elevator(number: int) -> void:
	if busy or _calculator_open() or number<1 or number>7 or not elevator.available(number):return
	if not elevator.inside(player.global_position):
		_elevator()
		return
	if overlay.visible:close_dialog()
	busy=true
	elevator_in_transit=true
	player.route.clear()
	player.velocity=Vector3.ZERO
	player.rotation.y=0.0
	player.camera.rotation.x=-0.035
	_set_mouse_capture(false)
	_refresh_ui()
	transit_label.text="LIFT %d → %d · Doors closing"%[int(state.floor),number]
	transit_label.show()
	await elevator.animate_doors(false)
	transit_label.text="Travelling to floor %d…"%number
	await get_tree().create_timer(0.35+0.06*abs(int(state.floor)-number)).timeout
	state.floor=number
	state.erase("player")
	_build_floor(true)
	elevator.set_doors_open(false)
	_refresh_ui()
	await get_tree().process_frame
	await get_tree().physics_frame
	transit_label.text="Floor %d · Doors opening"%number
	await elevator.animate_doors(true)
	elevator_in_transit=false
	busy=false
	transit_label.hide()
	_set_mouse_capture(true)
	_refresh_ui()
	save_progress()

func change_floor(number: int) -> void:
	if busy or _calculator_open() or number<1 or number>7 or number<int(state.lowest) or number==int(state.floor): return
	busy=true
	close_dialog()
	state.floor=number
	state.erase("player")
	_build_floor(true)
	_refresh_ui()
	save_progress()
	# Suppress a duplicate click until the scene and physics world are updated.
	await get_tree().process_frame
	busy=false
	_set_mouse_capture(true)
	_refresh_ui()

func _notebook() -> void:
	if overlay.visible: return
	open_dialog("Evidence notebook")
	_review_records(dialog_body)
	_button(dialog_body,"Export report to a file",_export)

func _review_records(parent: Node) -> void:
	_record_card(parent,"Case objective / VH–Cu–17",data.case_goal.question+"\n\n"+data.case_goal.scope,"CONTAMINATION INVESTIGATION")
	if state.notes.is_empty(): _rich(parent,"No records collected. Consult the three physical evidence sources on floor 7.")
	var lab_notes: Array = state.notes.filter(func(note): return note.get("source",{}).get("collection","")=="lab")
	if not lab_notes.is_empty():
		var lab_cards = VBoxContainer.new()
		var toggle = _button(parent,"Laboratory clues (%d) · open or close"%lab_notes.size(),func(): lab_cards.visible=not lab_cards.visible)
		toggle.tooltip_text="Review optional observations for the final contamination report."
		parent.add_child(lab_cards)
		lab_cards.hide()
		for note in lab_notes:
			_record_card(lab_cards,note.title,note.text,"LAB CLUE / FLOOR %d"%int(note.floor),note.source)
	for note in state.notes:
		if note.get("source",{}).get("collection","")=="lab": continue
		if note.title=="Accepted investigation results":
			_result_card(parent,note)
		else:
			_record_card(parent,note.title,note.text,"NOTEBOOK / FLOOR %d" % int(note.floor),note.get("source",{}))

func _help() -> void:
	if overlay.visible: return
	open_dialog("How to play")
	_rich(dialog_body,"Investigate contamination on copper contact VH–Cu–17. Start on floor 7 and work down to the lobby.\n\nON EACH FLOOR\n1. Follow room signs from the elevator landing. Some rooms open through a neighboring room. Consult the landing directory. Read the three required evidence sources. Face LAB ENTRY and press E to open or close its sliding doors from either side. On floor 1, use LAB ENTRY beside HOME. The east wing also opens into the same laboratory. Press E near either lab artifact to copy its optional clue into the notebook. B offers walking shortcuts.\n2. Open the main station and complete the tasks.\n3. Submit your answers to unlock the next floor. Use hints if needed.\n\nUse the rear elevator: enter, aim at an available floor button, then press E or left-click. Press E elsewhere inside for the larger control panel. After the final report passes, leave through the lobby’s front exit.\n\nCONTROLS\nWASD: walk · Shift: sprint · Space: jump\nMouse: look · Esc/M: release or capture cursor\nE: interact · N: notebook · F11: fullscreen\n\nScroll to see every question. Round final answers to at most 2 decimals; omit units or % signs. Keep calculator precision in intermediate steps. Progress saves automatically. Scope & science contains the fuller explanations and references. Each puzzle also has an expandable teaching-notes button. Equations include calculator text: exp is e to a power, ln is natural logarithm, sqrt is square root, and ^2 means squared. Use degree mode for angles.\n\nPress F2 or click Calculator for the scientific calculator and guided AES equation tools. Drag its title to uncover your clue. It keeps your form and calculations open. Copy full precision for intermediate steps; final answers may use two decimals.\n\nBUILDING ACCESS: Press B or use the slim right-edge ACCESS tab to open or close the station/floor panel. It starts closed. Opening it releases the cursor; choosing a walking destination closes it automatically.\n\nAFTER-HOURS LIGHTING: F toggles the flashlight. The sidebar Night visibility slider raises room fill light. Room hum toggles the quiet ventilation ambience. These controls affect atmosphere only; the paper and calculator remain bright.\n\nQUESTION CHECKS: Each floor groups its tasks into five numbered questions. Use Check question to assess one group. On its third incorrect check, a targeted clue appears below that question and enters your notebook. Blank fields and missing evidence do not count. Whole-floor submissions check all completed questions.\n\nPI CHALLENGE: You have 2 hours to clear all seven floors and clock out through the front exit. The countdown runs while reading, calculating, using menus and riding the elevator. Use Pause in the top bar or the Pause/Break key for a break; the pause screen covers the evidence. Esc resumes. Switching away pauses until you resume. Closing the game saves the remaining time. At zero your PI arrives; you can continue the investigation or restart. Earlier saves begin with the full budget when opened in this update. This fictional teaching game uses synthetic data.")

func _export() -> void:
	if elevator_in_transit:return
	external_dialog_open=true
	_set_mouse_capture(false)
	var picker=FileDialog.new()
	picker.file_mode=FileDialog.FILE_MODE_SAVE_FILE
	picker.access=FileDialog.ACCESS_FILESYSTEM
	picker.title="Export evidence report"
	picker.current_file="Vivian_Hall_AES_Report.json"
	picker.add_filter("*.json","JSON report")
	ui.add_child(picker)
	picker.file_selected.connect(func(path: String):
		var file=FileAccess.open(path,FileAccess.WRITE)
		if file: file.store_string(JSON.stringify(state,"\t"))
		else: push_warning("Could not export the report to "+path)
		picker.queue_free()
		external_dialog_open=false
		_set_mouse_capture(not overlay.visible))
	picker.canceled.connect(func():
		picker.queue_free()
		external_dialog_open=false
		_set_mouse_capture(not overlay.visible))
	picker.popup_centered_ratio(0.75)

func _confirm_restart() -> void:
	if overlay.visible: return
	open_dialog("Restart this investigation?")
	_rich(dialog_body,"This clears the Godot edition's progress. Export the notebook first if you want a copy. Other editions are unaffected.")
	_button(dialog_body,"Keep playing",close_dialog)
	_button(dialog_body,"Clear progress and start on floor 7",func():
		close_dialog()
		state=Rules.fresh()
		arrival_notice_pending=false
		challenge_clock.bind_state(state)
		drafts.clear()
		question_messages.clear()
		_build_floor(false)
		_refresh_ui()
		save_progress())

func _release_doors() -> void:
	var doors=floor_scene.get_node_or_null("ExitDoors")
	if doors:
		doors.hide()
		for child in doors.get_children():
			if child is StaticBody3D: child.collision_layer=0

func _finish() -> void:
	if not state.report_ready or state.get("diagnosis",{}).is_empty(): return
	challenge_clock.bind_state(state)
	challenge_clock.complete()
	state.escaped=true
	_release_doors()
	save_progress()
	_refresh_ui()
	open_dialog("Case solved. Contamination identified.")
	if state.challenge.completed_before_pi:
		_rich(dialog_body,"You clocked out with %s remaining before your PI arrived." % PIChallenge.time_text(state.challenge.remaining_seconds))
	else:
		_rich(dialog_body,"You completed the investigation after the deadline, or resumed an earlier untimed completion. The timed result is included in your exported report.")
	_diagnosis_card(dialog_body)
	_rich(dialog_body,"Seven floors cleared. You used Auger physics, depth weighting, calibrated spectra, mapping, attenuation, controls and uncertainty to diagnose the film’s contamination defect. The class and modeled distribution are supported; exact identity, source and sole electrical causation remain open. You may finally go home.\n\nYour notebook and earlier floors remain available for review.")
	_button(dialog_body,"Export the complete case report",_export)

func _puzzle() -> void:
	var key=str(int(state.floor))
	open_dialog(data.main_stations[key])
	_note("Method card",data.evidence[key])
	if state.completed.has(key):
		if int(state.floor)==1 and not state.get("diagnosis",{}).is_empty(): _diagnosis_card(dialog_body)
		else: _rich(dialog_body,"FLOOR CLEARED\n\n"+state.completed[key])
		_button(dialog_body,"Return and walk to the elevator / exit",func():
			close_dialog()
			travel(4))
		return
	form_floor=int(state.floor)
	_record_card(dialog_body,"The evidence",data.evidence[key],"01 / ANALYZE")
	if data.get("floor_intros",{}).has(key):
		_rich(dialog_body,data.floor_intros[key])
	# Optional depth is available beside the task without replacing the form
	# or losing typed answers. Notes use the same physical source content.
	var teaching_notes=VBoxContainer.new()
	teaching_notes.visible=false
	_button(dialog_body,"Explain the physics, symbols and method",func():
		if teaching_notes.get_child_count()==0:
			_record_card(teaching_notes,"Teaching notes / "+data.titles[key],data.theory[key].text,"OPTIONAL / LEARN THE METHOD")
		teaching_notes.visible=not teaching_notes.visible)
	dialog_body.add_child(teaching_notes)
	_curriculum_card(dialog_body,form_floor)
	if form_floor==2:
		_table(dialog_body,["Matched record","Response","Standard u","Context"],data.diagnostic_measurements.rows)
	if form_floor==5:
		_table(dialog_body,["Training standard","True energy","Displayed energy"],[["A","500.0 eV","512.0 eV"],["B","1500.0 eV","1524.0 eV"]])
	if form_floor in [7,6,5,4,2]:
		var explorer=ExplorerScript.new()
		dialog_body.add_child(explorer)
		explorer.configure(form_floor)
	_rich(dialog_body,"Evidence packet: %d / 3 recovered. All three records are required before submitting. Round final numeric answers to at most 2 decimal places." % state.inspected.get(key,[]).size())
	if form_floor==5:
		var beam=OptionButton.new()
		beam.add_item("Primary beam 3000 eV")
		beam.add_item("Primary beam 3500 eV")
		dialog_body.add_child(beam)
		chart=ChartScript.new()
		chart.kind="spectrum"
		dialog_body.add_child(chart)
		beam.item_selected.connect(func(index: int):
			chart.parameters.beam=3000.0 if index==0 else 3500.0
			chart.queue_redraw())
	elif form_floor==4:
		var row=HBoxContainer.new()
		dialog_body.add_child(row)
		_label(row,"Probe FWHM (nm)")
		probe=OptionButton.new()
		for width in [20,35,50,85]:
			probe.add_item(str(width))
			probe.set_item_metadata(probe.item_count-1,float(width))
		probe.select(3)
		row.add_child(probe)
		_button(row,"Preview stripe",_preview_stripe)
		_button(row,"Acquire map",_acquire_map)
		chart=ChartScript.new()
		chart.kind="stripe"
		dialog_body.add_child(chart)
		map_text=_rich(dialog_body,"")
		table_host=VBoxContainer.new()
		dialog_body.add_child(table_host)
		_show_map()
	elif form_floor==3:
		var row=HBoxContainer.new()
		dialog_body.add_child(row)
		_label(row,"EAL (nm)")
		scan_length=OptionButton.new()
		for length in [1.6,0.75]:
			scan_length.add_item("%.2f" % length)
			scan_length.set_item_metadata(scan_length.item_count-1,length)
		row.add_child(scan_length)
		_label(row,"Angle (°)")
		scan_angle=LineEdit.new()
		scan_angle.text="0"
		scan_angle.custom_minimum_size.x=85
		row.add_child(scan_angle)
		_button(row,"Acquire follow-up",_acquire_scan)
		_button(row,"Reset two slots",func():
			state.scans=[]
			_show_scans("Two slots reset.")
			save_progress())
		scan_text=_rich(dialog_body,"")
		scan_table_host=VBoxContainer.new()
		dialog_body.add_child(scan_table_host)
		_show_scans()
	_section(dialog_body,"02 / YOUR ANALYSIS","Use the records and method card. Round final answers to at most 2 decimal places. Keep full precision in intermediate calculations. Omit units and % signs.")
	var draft=drafts.get(key,{})
	question_feedback.clear()
	for question in data.question_help[key]:
		var number = int(question.number)
		_section(dialog_body,"QUESTION %d / %s" % [number, question.title],"A clue unlocks after 3 incorrect checks of this question.")
		_rich(dialog_body,question.prompt)
		for field in data.fields[key]:
			if field[0] in question.fields:
				_build_answer_field(field,draft)
		_button(dialog_body,"Check question %d" % number,func(): _check_question(number))
		var question_status = _label(dialog_body,"",15)
		question_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var question_clue = _rich(dialog_body,"")
		question_feedback[number] = {"status":question_status,"clue":question_clue}
		_refresh_question_feedback(number)
	if form_floor==3:
		_button(dialog_body,"Preview my model at the selected EAL",_preview_model)
		chart=ChartScript.new()
		chart.kind="model"
		chart.scans=state.scans.duplicate(true)
		dialog_body.add_child(chart)
	_section(dialog_body,"03 / CHECK & CONTINUE", "A successful submission releases access to the next floor.")
	feedback=_label(dialog_body,"")
	feedback.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	feedback.add_theme_color_override("font_color",Color("9c2434"))
	_button(dialog_body,"Submit evidence and unlock next floor" if form_floor>1 else "Submit final report",_submit)
	_section(dialog_body,"NEED A NUDGE?","Hints progress from a small prompt to a worked solution.")
	hints_text=_rich(dialog_body,"")
	_show_hints()
	_button(dialog_body,"Reveal next hint",func():
		state.hints[key]=mini(int(state.hints.get(key,0))+1,data.hints[key].size())
		_show_hints()
		_refresh_ui()
		save_progress())
	var records=VBoxContainer.new()
	var review=_button(dialog_body,"Review collected evidence below",func():
		for child in records.get_children():
			records.remove_child(child)
			child.queue_free()
		_review_records(records))
	review.tooltip_text="Keep your form open while reading the notebook."
	dialog_body.add_child(records)

func collect_answers() -> Dictionary:
	var answers={}
	for key in values:
		var widget=values[key]
		if not is_instance_valid(widget): continue
		if widget is CheckBox: answers[key]=widget.button_pressed
		elif widget is OptionButton: answers[key]=widget.get_selected_metadata()
		elif widget is LineEdit: answers[key]=widget.text
	return answers

func _preview_stripe() -> void:
	var width=probe.get_selected_metadata()
	chart.parameters.width=width
	chart.queue_redraw()
	if is_instance_valid(feedback): feedback.text="Stripe center: %.3f%%" % (100.0*Rules.stripe(0.0,width))

func _acquire_map() -> void:
	_preview_stripe()
	var width=probe.get_selected_metadata()
	if Rules.stripe(0.0,width)<0.9:
		feedback.text="Resolution fails: the stripe center is below 90%."
		_check_question(1,true,{"status":"wrong","message":feedback.text})

	else:
		state.map_acquired=true
		state.map_probe=width
		_show_map()
		feedback.text="Map acquired. Normalize counts by each tile's exposure, then weight by area. Both 20 and 35 nm pass this simplified stripe criterion."
		save_progress()

func _show_map() -> void:
	if not state.map_acquired:
		map_text.text="Map unavailable until the supplied stripe-resolution criterion is met."
		return
	var lines=["TILE  /  AREA (µm²)  /  DWELL TIME (s)  /  Cu COUNTS  /  C COUNTS"]
	for row in data.map_rows:
		lines.append("%d   /   %s   /   %s   /   %s   /   %s" % row)
	map_text.text="Map acquired · ten unequal-area tiles. Counts are raw totals; normalize by exposure."
	map_text.set_meta("raw_table_text","\n".join(lines))
	_clear_children(table_host)
	_table(table_host,["Tile","Area (µm²)","Dwell (s)","Cu counts","C counts"],data.map_rows)

func _acquire_scan() -> void:
	if not scan_angle.text.strip_edges().is_valid_float():
		_show_scans("Enter a numerical angle from 0 to 60 degrees.")
		if not scan_angle.text.strip_edges().is_empty():
			_check_question(1,true,{"status":"wrong","message":"Use a numerical angle from 0 to 60 degrees."})
		return
	var result=Rules.acquire(state,scan_length.get_selected_metadata(),scan_angle.text.to_float())
	_show_scans(result.message)
	if not result.ok:
		_check_question(1,true,{"status":"wrong","message":result.message})
	if is_instance_valid(chart):
		chart.scans=state.scans.duplicate(true)
		chart.queue_redraw()
	save_progress()

func _show_scans(message="") -> void:
	var lines=["Initial: Λ=1.60 nm, θ=0°, ratio=%.3f%%" % (100.0*Rules.baseline())]
	for i in range(state.scans.size()):
		var scan=state.scans[i]
		lines.append("Follow-up %d: Λ=%.2f nm, θ=%s°, ratio=%.3f%%" % [i+1,scan.length,scan.angle,100.0*scan.ratio])
	if message!="": lines.append(message)
	scan_text.text="\n".join(lines)
	_clear_children(scan_table_host)
	var rows=[["Initial","1.60 nm","0°","%.3f%%" % (100.0*Rules.baseline())]]
	for i in range(state.scans.size()):
		var scan=state.scans[i]
		rows.append(["Follow-up %d" % (i+1),"%.2f nm" % scan.length,"%s°" % scan.angle,"%.3f%%" % (100.0*scan.ratio)])
	_table(scan_table_host,["Reading","EAL","Angle","Substrate ratio"],rows)

func _preview_model() -> void:
	var answers=collect_answers()
	var f=Rules.num(answers,"f")
	var t=Rules.num(answers,"t")
	if not is_finite(f) or not is_finite(t) or f<0.0 or f>1.0 or t<=0.0 or t>100.0:
		feedback.text="Enter physical coverage (0–1) and positive thickness to preview."
		return
	chart.parameters.f=f
	chart.parameters.t=t
	chart.parameters.length=scan_length.get_selected_metadata()
	chart.scans=state.scans.duplicate(true)
	chart.queue_redraw()

func _show_hints() -> void:
	var key=str(int(state.floor))
	var count=int(state.hints.get(key,0))
	var lines=[]
	for i in range(count): lines.append("HINT %02d\n%s" % [i+1,data.hints[key][i]])
	hints_text.text="\n\n".join(lines) if count>0 else "Optional hints progress from a small nudge to a worked answer. Hints have no added time penalty; the countdown keeps running."

func _submit() -> void:
	var key=str(int(state.floor))
	var answers=collect_answers()
	state.attempts[key]=int(state.attempts.get(key,0))+1
	var result=Rules.validate(state,answers,data.fields[key])
	feedback.text=result.message
	if not result.ok:
		for number in range(1,6):
			_check_question(number,false)
	if result.ok:
		state.merge(result.updates,true)
		var record=JSON.stringify({"accepted_answers":answers,"accepted_results":result.updates,"question_set":data.question_set.id},"\t")
		state.completed[key]=record
		state.lowest=mini(int(state.lowest),maxi(1,int(state.floor)-1))
		_note("Accepted investigation results",record)
		close_dialog()
		open_dialog("Floor cleared" if int(state.floor)>1 else "Contamination diagnosis accepted")
		if int(state.floor)==1:_diagnosis_card(dialog_body)
		_rich(dialog_body,result.message)
		_button(dialog_body,"Return and walk to the elevator / exit",func():
			close_dialog()
			travel(4))
	save_progress()
	_refresh_ui()

func _resize_reading_panel() -> void:
	# A bounded reading column avoids paragraphs spanning an entire wide monitor.
	if not is_instance_valid(modal_margin): return
	var gutter=maxi(36,int((ui.size.x-1040.0)/2.0))
	modal_margin.add_theme_constant_override("margin_left",gutter)
	modal_margin.add_theme_constant_override("margin_right",gutter)

func _section(parent: Node, title: String, subtitle="") -> void:
	var group=VBoxContainer.new()
	group.add_theme_constant_override("separation",5)
	parent.add_child(group)
	var title_label=_label(group,title,18)
	title_label.add_theme_color_override("font_color",Color("236b77"))
	if subtitle!="":
		var description=_label(group,subtitle,15)
		description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		description.add_theme_color_override("font_color",Color("526d78"))

func _record_card(parent: Node, title: String, text: String, tag: String, source: Dictionary = {}) -> void:
	var panel=PanelContainer.new()
	panel.set_meta("source_text",text)
	var paper_colors={"paper":"fff8e7","notebook":"fffbee","clipboard":"f7f2e8","binder":"edf4f8","printout":"fafbf8","folder":"fff2d7","whiteboard":"edf8f5","sample_tray":"eef3f6"}
	var background=Color(paper_colors.get(source.get("kind",""),"f3f7f5"))
	var style=_style(background,Color("d2e2de"))
	style.border_width_left=4
	style.border_color=Color("82b4aa")
	style.content_margin_left=21
	style.content_margin_right=21
	style.content_margin_top=18
	style.content_margin_bottom=18
	panel.add_theme_stylebox_override("panel",style)
	parent.add_child(panel)
	var body=VBoxContainer.new()
	body.add_theme_constant_override("separation",10)
	panel.add_child(body)
	if not source.is_empty():
		panel.set_meta("artifact_source",source.duplicate(true))
	var stamp=_label(body,tag+(" / "+str(source.kind).replace("_"," ").to_upper() if not source.is_empty() else ""),12)
	stamp.add_theme_font_override("font",heading_font)
	stamp.add_theme_color_override("font_color",Color("356d78"))
	_label(body,title,21)
	if not source.is_empty():
		# Metadata uses wrapped Labels, leaving the complete scientific payload
		# selectable as one RichTextLabel and maintaining the accessibility fix.
		var identity=_label(body,source.record_id+"  |  "+source.date+"  |  "+source.author,14)
		identity.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		identity.add_theme_color_override("font_color",Color("425b65"))
		var provenance=_label(body,"FOUND AT: "+source.location+"\nRECORD TYPE: "+source.status+"\nSOURCE: "+source.source,14)
		provenance.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		provenance.add_theme_color_override("font_color",Color("425b65"))
	if source.get("record_id", "") == data.artifacts["5"][2].record_id:
		# The same wall print is available at reading size in the log and notebook.
		var print_view = TextureRect.new()
		print_view.name = "SpectrumPrint"
		print_view.texture = FloorSuites.POSTER
		print_view.expand_mode = TextureRect.EXPAND_FIT_HEIGHT_PROPORTIONAL
		print_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		print_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body.add_child(print_view)
	_rich(body,text)
	if text.contains("[img "):
		var math_help=_label(body,"Calculator notation: exp(x) means e raised to x; ln(x) is the natural logarithm; sqrt(x) is square root; ^2 means squared. Use degree mode for cos(theta). Round only final entries.",15)
		math_help.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		math_help.add_theme_color_override("font_color",Color("35616d"))
	if not source.is_empty():
		var archive=_label(body,"Notebook reference: "+source.archive+"\nSynthetic teaching record. Fictional initials; literature notes are paraphrases. The original stays here.",13)
		archive.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		archive.add_theme_color_override("font_color",Color("425b65"))

func _clear_children(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func _table(parent: Node, headers: Array, rows: Array) -> void:
	# Real GridContainer cells keep numerical columns aligned in all system fonts.
	var grid=GridContainer.new()
	grid.set_meta("data_table",true)
	grid.columns=headers.size()
	grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",2)
	grid.add_theme_constant_override("v_separation",2)
	parent.add_child(grid)
	var all_rows=[headers]+rows
	for r in range(all_rows.size()):
		for c in range(headers.size()):
			var cell=PanelContainer.new()
			cell.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			var background=Color("234b58") if r==0 else (Color("edf4f2") if r%2==1 else Color("fafbf7"))
			var style=_style(background,Color(0,0,0,0))
			style.set_corner_radius_all(3)
			style.content_margin_top=10
			style.content_margin_bottom=10
			cell.add_theme_stylebox_override("panel",style)
			grid.add_child(cell)
			var value=_label(cell,str(all_rows[r][c]),14 if r==0 else 16)
			value.custom_minimum_size.x=55
			value.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			value.add_theme_font_override("font",heading_font if r==0 else number_font)
			value.add_theme_color_override("font_color",Color.WHITE if r==0 else Color("213d4b"))

func _result_card(parent: Node, note: Dictionary) -> void:
	# The saved/exported report retains the complete raw answers. The notebook
	# presents human-readable field labels rather than internal JSON keys.
	var record=JSON.parse_string(note.text)
	if not record is Dictionary:
		_record_card(parent,note.title,note.text,"ACCEPTED / FLOOR %d" % int(note.floor))
		return
	_section(parent,"FLOOR %d / ACCEPTED ANALYSIS" % int(note.floor),"Your submitted answers and accepted reconstruction are preserved in the exported report.")
	var rows=[]
	var answers=record.get("accepted_answers",{})
	for field in data.fields[str(int(note.floor))]:
		var key=str(field[0])
		if not answers.has(key): continue
		var display=str(answers[key])
		if field[2]=="check": display="Selected" if answers[key] else "Not selected"
		elif field[2]=="choice":
			for item in field[3]:
				if item[0]==answers[key]: display=item[1]
		rows.append([field[1],display])
	_table(parent,["Analysis item","Accepted answer"],rows)

func _set_building_access(open: bool) -> void:
	# Visibility only: does not rebuild the panel, reset its scroll or touch data.
	if not is_instance_valid(access_panel):return
	access_panel.visible=open
	access_tab.text="ACCESS\n[B]\n"+("▶" if open else "◀")
	access_tab.set_pressed_no_signal(open)

func _toggle_building_access() -> void:
	if busy or elevator_in_transit or external_dialog_open or overlay.visible or _calculator_open():
		access_tab.set_pressed_no_signal(access_panel.visible)
		return
	if access_panel.visible:
		_set_building_access(false)
		_set_mouse_capture(access_resume_exploration)
	else:
		access_resume_exploration=mouse_captured
		_set_building_access(true)
		_set_mouse_capture(false)

func _calculator_open() -> bool:
	return is_instance_valid(calculator) and calculator.visible

func _toggle_calculator() -> void:
	if busy or elevator_in_transit or external_dialog_open:return
	if _calculator_open():
		calculator.hide()
		get_viewport().gui_release_focus()
		_set_mouse_capture(calculator_resume_exploration and not overlay.visible)
	else:
		calculator_resume_exploration=mouse_captured or overlay.visible
		calculator.show_for_floor(int(state.floor))
		_set_mouse_capture(false)

func _set_mouse_capture(capture: bool) -> void:
	if capture:_set_building_access(false)
	# One owner for mouse/keyboard exploration state prevents panel close, Esc,
	# file dialogs and focus changes from fighting over the cursor.
	var exploring=capture and not overlay.visible and not external_dialog_open and not busy and not challenge_clock.paused and not _calculator_open()
	mouse_captured=exploring
	player.mouse_look_active=exploring
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if exploring else Input.MOUSE_MODE_VISIBLE
	player.enabled=exploring
	player.dragging=false
	if not exploring:
		player.route.clear()
		player.velocity=Vector3.ZERO
	reticle.visible=exploring
	resume_button.visible=not exploring and not overlay.visible and not external_dialog_open and not busy and not challenge_clock.paused and not _calculator_open() and not access_panel.visible
	if exploring: get_viewport().gui_release_focus()

func _input(event: InputEvent) -> void:
	if not is_instance_valid(player) or not event is InputEventKey or not event.pressed or event.echo:
		return
	if challenge_clock.paused:
		if event.physical_keycode==KEY_ESCAPE:
			challenge_clock._continue()
		get_viewport().set_input_as_handled()
		return
	if event.physical_keycode==KEY_PAUSE:
		challenge_clock.set_paused(true)
		get_viewport().set_input_as_handled()
		return
	if external_dialog_open or elevator_in_transit: return
	if event.physical_keycode==KEY_F2:
		_toggle_calculator()
		get_viewport().set_input_as_handled()
		return
	if _calculator_open():
		if event.physical_keycode==KEY_ESCAPE:
			_toggle_calculator()
			get_viewport().set_input_as_handled()
		return
	if event.physical_keycode==KEY_ESCAPE:
		if overlay.visible: close_dialog()
		else: _set_mouse_capture(not mouse_captured)
		get_viewport().set_input_as_handled()
	elif not overlay.visible and event.physical_keycode==KEY_B:
		_toggle_building_access()
		get_viewport().set_input_as_handled()
	elif not overlay.visible and event.physical_keycode==KEY_M:
		_set_mouse_capture(not mouse_captured)
		get_viewport().set_input_as_handled()
	elif not overlay.visible and event.physical_keycode==KEY_N:
		_notebook()
		get_viewport().set_input_as_handled()

func _focus_lost() -> void:
	recapture_on_focus=mouse_captured
	_set_mouse_capture(false)

func _focus_returned() -> void:
	if recapture_on_focus and not overlay.visible and not external_dialog_open:
		_set_mouse_capture(true)
	recapture_on_focus=false

func _science_library() -> void:
	if overlay.visible: return
	open_dialog("Topic scope and scientific reference desk")
	_button(dialog_body,"View the five topic areas across all seven floors",_scope_overview)
	_button(dialog_body,"Quantitative checks & worked example",_quantitative_checks)
	_record_card(dialog_body,"One case, seven physical questions",data.case_goal.question+"\n\nAll specimen signals are synthetic. Floors 7–3 build the AES evidence; floor 2 audits matched controls, dose and uncertainty; floor 1 diagnoses the contamination defect and selects confirmation. Read docs/CONTAMINATION_CASE.md and SCIENTIFIC_REPORT.md for the case logic, assumptions and validation.","MASC 534 / SCIENTIFIC GUIDE")
	for f in range(7,0,-1):
		var number=f
		_button(dialog_body,"Floor %d / %s — theory & parameter lab" % [number,data.titles[str(number)]],func(): _read_science_floor(number))
	_section(dialog_body,"REFERENCES","Primary research, instrument documentation and formal uncertainty guidance. Paper values are not claimed as measured specimen parameters.")
	for reference in data.references:
		_record_card(dialog_body,reference.id,reference.citation+"\n\nUsed for: "+reference.role+"\n"+reference.url,"SOURCE / "+reference.id)

func _read_science_floor(number: int) -> void:
	open_dialog("Theory / "+data.titles[str(number)])
	_record_card(dialog_body,"How to approach this floor",data.theory[str(number)].objective+"\n\nRead the three teaching records below in order. Each includes the physical meaning, definitions and a method. The parameter lab changes practice inputs only.\n\nNext in the case: "+data.curriculum[str(number)].handoff,"SCIENCE / FLOOR %d" % number)
	_curriculum_card(dialog_body,number)
	if number in [7,6,5,4,3,2]:
		var lab=ExplorerScript.new()
		dialog_body.add_child(lab)
		lab.configure(number)
	for i in range(3):
		var record=data.clues[str(number)][i]
		_record_card(dialog_body,record[0],record[1],"REFERENCE NOTE",data.artifacts[str(number)][i])
	_button(dialog_body,"Back to all scientific references",func():
		close_dialog()
		_science_library())


func _scope_details(parent: Node,number: int) -> void:
	for area in data.scope_areas:
		_record_card(parent,area,data.curriculum[str(number)].areas[area],"FLOOR %d / SCOPE" % number)

func _curriculum_card(parent: Node,number: int) -> void:
	var profile=data.curriculum[str(number)]
	_record_card(parent,profile.question,"PRIMARY SCOPE: "+profile.primary+"\n\nNEXT STEP IN THE CASE: "+profile.handoff,"RESEARCH QUESTION / FLOOR %d" % number)
	var detail=VBoxContainer.new()
	_button(parent,"Show / close learning goals",func():
		if detail.get_child_count()>0: _clear_children(detail)
		else: _scope_details(detail,number))
	parent.add_child(detail)

func _scope_overview() -> void:
	open_dialog("Five topic areas / seven-floor investigation")
	_rich(dialog_body,"One synthetic copper-contact case connects signal generation to a defensible materials interpretation. Every floor links all five scope areas; its main assessment focuses on the question below. Additional checkpoints test unused-data prediction, uncertainty, model failure and complementary methods.")
	for number in range(7,0,-1):
		var profile=data.curriculum[str(number)]
		var status="Scope checkpoint accepted" if state.get("scope_checks",{}).has(str(number)) else "Scope checkpoint pending"
		_record_card(dialog_body,"Floor %d / %s" % [number,data.titles[str(number)]],profile.question+"\n\nMain focus: "+profile.primary+"\n"+profile.handoff+"\n\n"+status,"TOPIC SCOPE")
	_button(dialog_body,"Back to reference desk",func():
		close_dialog()
		_science_library())


func _diagnosis_card(parent: Node) -> void:
	var d=state.get("diagnosis",{})
	if d.is_empty():return
	var text="SUPPORTED DEFECT: "+d.defect+"\n\nLOCATION: "+d.location
	text+="\n\nPre-treatment model: %.1f%% coverage; %.2f nm overlayer thickness ON covered patches. Post-treatment: %.1f%% coverage; %.2f nm on remaining patches." % [100.0*d.pre_coverage,d.pre_overlayer_thickness_nm,100.0*d.post_coverage,d.post_overlayer_thickness_nm]
	text+="\nMatched C excess: %.4f ± %.5f (standard u, normalized line response; not atomic fraction)." % [d.carbon_excess,d.standard_u_excess]
	text+="\n\nWHY: calibrated C features, unexpected matched-reference C excess, co-located C-positive/Cu-attenuated map regions and consistent angle-dependent overlayer reconstruction.\n\nDOSE CHECK: "+d.beam_test
	text+="\n\nUNRESOLVED: "+d.unresolved+". Oxygen is detected, but a unique oxide is not established. Residue and electrical improvement do not prove complete repair.\n\nNEXT: "+d.next_step
	_record_card(parent,d.contaminant_class,text,"FINAL CONTAMINATION DIAGNOSIS / VH–Cu–17")

func _challenge_pause_changed(paused: bool) -> void:
	if paused:
		challenge_resume_exploration = mouse_captured or recapture_on_focus
		_set_mouse_capture(false)
	else:
		_set_mouse_capture(challenge_resume_exploration)

func _build_answer_field(field: Array, draft: Dictionary) -> void:
	var id=str(field[0])
	var label=str(field[1])
	var kind=str(field[2])
	if kind=="check":
		var check=CheckBox.new()
		check.text=label
		check.custom_minimum_size.y=40
		check.button_pressed=draft.get(id,false)
		check.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		dialog_body.add_child(check)
		values[id]=check
	else:
		_label(dialog_body,label)
		if kind=="choice":
			var options=OptionButton.new()
			options.add_item("Select…")
			options.set_item_metadata(0,"")
			var descriptions=[]
			for item in field[3]:
				var text=str(item[1])
				options.add_item(text if text.length()<70 else text.substr(0,67)+"…")
				options.set_item_metadata(options.item_count-1,item[0])
				if draft.get(id,"")==item[0]: options.select(options.item_count-1)
				descriptions.append("%d. %s" % [options.item_count-1,text])
			dialog_body.add_child(options)
			values[id]=options
			if descriptions.any(func(text): return text.length()>73):
				_rich(dialog_body,"\n".join(descriptions))
		else:
			var entry=LineEdit.new()
			entry.placeholder_text="Up to 2 decimals; no units"
			entry.custom_minimum_size.y=44
			entry.add_theme_font_override("font",number_font)
			entry.text=str(draft.get(id,""))
			dialog_body.add_child(entry)
			values[id]=entry


func _question_result(number: int, answers: Dictionary) -> Dictionary:
	var key = str(int(state.floor))
	var question = data.question_help[key][number-1]
	if state.inspected.get(key,[]).size()<3:
		return {"status":"incomplete","message":"Read all three required evidence records first."}
	if int(state.floor)==4 and not state.map_acquired:
		return {"status":"incomplete","message":"Select a passing probe and acquire the map first."}
	if int(state.floor)==3 and state.scans.size()!=2:
		return {"status":"incomplete","message":"Acquire both follow-up scans first."}
	var schema = []
	for field in data.fields[key]:
		if not field[0] in question.fields:
			continue
		schema.append(field)
		if field[2] in ["number","choice"] and str(answers.get(field[0],"")).strip_edges().is_empty():
			return {"status":"incomplete","message":"Complete every entry in this question before checking."}
	var result = Rules.validate(state,answers,schema,number)
	return {"status":"correct" if result.ok else "wrong","message":result.message}

func _check_question(number: int, persist: bool = true, override_result: Dictionary = {}) -> void:
	var key = str(int(state.floor))
	var result = _question_result(number,collect_answers())
	if not override_result.is_empty() and state.inspected.get(key,[]).size()>=3:
		result = override_result
	var message_key = key+"."+str(number)
	question_messages[message_key] = result
	if result.status=="wrong":
		if not state.has("question_attempts"): state.question_attempts = {}
		if not state.has("question_clues"): state.question_clues = {}
		if not state.question_attempts.has(key): state.question_attempts[key] = {}
		if not state.question_clues.has(key): state.question_clues[key] = {}
		var question_key = str(number)
		var count = mini(3,int(state.question_attempts[key].get(question_key,0))+1)
		state.question_attempts[key][question_key] = count
		if count==3 and not state.question_clues[key].get(question_key,false):
			state.question_clues[key][question_key] = true
			var question = data.question_help[key][number-1]
			_note("Question %d clue / %s" % [number,question.title],question.clue)
	_refresh_question_feedback(number)
	_refresh_ui()
	if persist: save_progress()

func _refresh_question_feedback(number: int) -> void:
	if not question_feedback.has(number): return
	var key = str(int(state.floor))
	var controls = question_feedback[number]
	var question_key = str(number)
	var count = int(state.get("question_attempts",{}).get(key,{}).get(question_key,0))
	var result = question_messages.get(key+"."+question_key,{})
	var text = "Incorrect checks: %d / 3." % count
	if not result.is_empty():
		if result.status=="correct": text = "This question checks out. Submit the full floor when ready."
		elif result.status=="incomplete": text = result.message+" No incorrect check recorded."
		else: text += " Revisit this question's evidence."
	controls.status.text = text
	controls.status.add_theme_color_override("font_color",Color("256357") if result.get("status")=="correct" else Color("8c3c2b"))
	var revealed = bool(state.get("question_clues",{}).get(key,{}).get(question_key,false))
	controls.clue.visible = revealed
	if revealed:
		controls.clue.text = "CLUE UNLOCKED AFTER 3 INCORRECT CHECKS\n\n"+data.question_help[key][number-1].clue

func _quantitative_checks() -> void:
	open_dialog("Quantitative analysis and validation")
	_record_card(dialog_body,"Research question","How can calibrated AES signals and angle-dependent attenuation identify carbon-rich surface patches and estimate their coverage and thickness?\n\nOpen the floor 3 parameter lab from Scope & science to vary coverage, thickness, angle and EAL. The example below uses the fixed synthetic case.","USC MASC 534 / QUANTITATIVE PRODUCT")
	_section(dialog_body,"Worked surface reconstruction","All angles are measured from the surface normal. EAL is the supplied overlayer-thickness effective attenuation length.")
	var pre = 100.0*Rules.ratio(0.7,2.4,1.6,60.0)
	var uniform = 100.0*Rules.atten(Rules.uniform_d(),1.6,60.0)
	_table(dialog_body,["Quantity","Value","Meaning"],[
		["Mapped coverage","0.70","Covered surface-area fraction"],
		["Patch thickness","2.40 nm","Thickness on covered regions"],
		["Normal Cu signal","%.2f%%" % (100.0*Rules.baseline()),"Matched clean-reference signal"],
		["Cu signal at 60 degrees","%.2f%%" % pre,"Patchy model at EAL 1.60 nm"],
		["Uniform-film prediction at 60 degrees","%.2f%%" % uniform,"Same normal-emission baseline"],
		["Observed-minus-uniform gap","%.2f percentage points" % (pre-uniform),"Comparison of the two tested models"]
	])
	var model_chart = ChartScript.new()
	model_chart.kind = "model"
	model_chart.parameters = {"f":0.7,"t":2.4,"length":1.6,"uniform_thickness":Rules.uniform_d()}
	model_chart.scans = [{"length":1.6,"angle":60.0,"ratio":pre/100.0}]
	dialog_body.add_child(model_chart)
	_record_card(dialog_body,"Interpret the result","The map supplies coverage independently of the attenuation fit. The high-angle signal is larger than the baseline-fitted uniform-film prediction because uncovered copper contributes directly. This supports the patchy interpretation over that tested uniform competitor under the supplied model. Exact patch shape, residue molecule and an electrical cause need further evidence.","MODEL ASSUMPTIONS")
	var report = JSON.parse_string(FileAccess.get_file_as_string("res://data/validation_summary.json"))
	if not report is Dictionary or not report.get("rows") is Array:
		_rich(dialog_body,"The quantitative report is missing or unreadable. Restore data/validation_summary.json from the complete project, or regenerate it with tools/run_validation.py.")
		return
	_section(dialog_body,"Independent mathematical checks","%d of %d comparisons passed in the packaged report. Reproduce them with Python: tools/run_validation.py." % [report.passed,report.comparisons])
	var rows = []
	for row in report.rows:
		rows.append([row.test+"\n("+row.unit+")",row.expected_display,row.independent_display,row.error_display+" ("+row.tolerance_display+")"])
	_table(dialog_body,["Check and units","Expected","Independent","Abs. error (tolerance)"],rows)
	_record_card(dialog_body,"What has been checked","The independent Python programs use ODE integration, quadrature, probability sums, finite differences and explicit area averaging. The Godot regression suite compares the application with these reference calculations.\n\nThese are mathematical checks using synthetic inputs. Real-material EAL calibration, measured spectra, charging, roughness and elastic-scattering effects require additional physical validation. Supplied tolerances are numerical acceptance limits.","VALIDATION DOMAIN")
	_record_card(dialog_body,"Counting and map units","Map counts are divided by dwell time in seconds at constant beam current, giving counts per second. The map uses a clean-Cu reference of 1000 counts/s. Coverage describes surface area, while carbon line response is separately normalized.","UNITS")
	_button(dialog_body,"Back to scientific reference desk",func():
		close_dialog()
		_science_library())
