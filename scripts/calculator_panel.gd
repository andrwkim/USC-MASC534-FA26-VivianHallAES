extends Control
## Persistent, draggable sidecar. It never replaces the current clue/form and
## never submits an answer or alters specimen/progression state.
signal close_requested
const Math=preload("res://scripts/calculator_math.gd")
const Solvers=preload("res://scripts/calculator_solvers.gd")
var tools: Array=[]
var equations: Dictionary={}
var panel: PanelContainer
var scroll: ScrollContainer
var mode: OptionButton
var degrees: OptionButton
var expression: LineEdit
var general_host: VBoxContainer
var guided_host: VBoxContainer
var tool_choice: OptionButton
var tool_host: VBoxContainer
var result_host: VBoxContainer
var history_text: RichTextLabel
var status: Label
var context_label: Label
var ans_label: Label
var formula_fields={}
var tool_drafts={}
var selected_tool=""
var current_floor=7
var previous_floor=-1
var ans=0.0
var history: Array=[]
var last_results: Array=[]
var dragging=false
var drag_offset=Vector2.ZERO
var positioned=false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	tools=JSON.parse_string(FileAccess.get_file_as_string("res://data/calculator_tools.json"))
	equations=JSON.parse_string(FileAccess.get_file_as_string("res://data/equations.json"))
	_build()
	resized.connect(_fit)
	_fit()
	hide()

func _label(parent: Node,text: String,font_size=16) -> Label:
	var label=Label.new()
	label.text=text
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",font_size)
	parent.add_child(label)
	return label
func _rich(parent: Node,text: String) -> RichTextLabel:
	var rich=RichTextLabel.new()
	rich.bbcode_enabled=true
	rich.text=text
	rich.fit_content=true
	rich.scroll_active=false
	rich.selection_enabled=true
	rich.add_theme_color_override("default_color",Color("213d4b"))
	rich.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(rich)
	return rich
func _button(parent: Node,text: String,callback: Callable) -> Button:
	var button=Button.new()
	button.text=text
	button.custom_minimum_size.y=36
	button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	parent.add_child(button)
	return button
func _clear(parent: Node) -> void:
	for child in parent.get_children():parent.remove_child(child);child.queue_free()
func _build() -> void:
	panel=PanelContainer.new()
	var style=StyleBoxFlat.new()
	style.bg_color=Color("f7fbfa")
	style.border_color=Color("337c89")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(14)
	style.shadow_color=Color(0,0,0,0.25)
	style.shadow_size=10
	panel.add_theme_stylebox_override("panel",style)
	panel.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(panel)
	panel.minimum_size_changed.connect(func():call_deferred("_fit"))
	var column=VBoxContainer.new()
	column.add_theme_constant_override("separation",8)
	panel.add_child(column)
	var header=HBoxContainer.new()
	column.add_child(header)
	var handle=_label(header,"LAB CALCULATOR · drag here",18)
	handle.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	handle.mouse_filter=Control.MOUSE_FILTER_STOP
	handle.mouse_default_cursor_shape=Control.CURSOR_MOVE
	handle.gui_input.connect(_drag_input)
	_button(header,"×",func():close_requested.emit()).size_flags_horizontal=0
	context_label=_label(column,"",14)
	ans_label=_label(column,"ans = 0 · select Use as ans for a specific result",13)
	mode=OptionButton.new()
	mode.add_item("Scientific calculator")
	mode.add_item("Guided AES equations")
	mode.clip_text=true
	column.add_child(mode)
	mode.selected=1
	mode.item_selected.connect(func(_index):_update_mode())
	scroll=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var body=VBoxContainer.new()
	body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",10)
	scroll.add_child(body)
	general_host=VBoxContainer.new()
	general_host.add_theme_constant_override("separation",8)
	body.add_child(general_host)
	degrees=OptionButton.new()
	degrees.add_item("DEG · sin/cos/tan use degrees")
	degrees.add_item("RAD · sin/cos/tan use radians")
	general_host.add_child(degrees)
	expression=LineEdit.new()
	expression.placeholder_text="e.g. exp(-3.2/(1.6*cos(60)))"
	expression.custom_minimum_size.y=46
	expression.max_length=512
	general_host.add_child(expression)
	expression.text_submitted.connect(func(_text):calculate_expression())
	var keys=GridContainer.new()
	keys.columns=5
	general_host.add_child(keys)
	for text in ["7","8","9","/","(","4","5","6","*",")","1","2","3","-","^","0",".","%","+","="]:
		var token=text
		_button(keys,token,func():
			if token=="=":calculate_expression()
			else:_insert(token))
	var functions=GridContainer.new()
	functions.columns=4
	general_host.add_child(functions)
	for text in ["sin","cos","tan","ln","log10","exp","sqrt","abs","pi","e","ans","^2"]:
		var token=text
		_button(functions,token,func():_insert(token+"(" if token in ["sin","cos","tan","ln","log10","exp","sqrt","abs"] else token))
	var edit_row=HBoxContainer.new()
	general_host.add_child(edit_row)
	_button(edit_row,"Backspace",func():
		expression.grab_focus()
		expression.delete_char_at_caret())
	_button(edit_row,"Clear entry",func():expression.clear();expression.grab_focus())
	_button(edit_row,"Calculate",calculate_expression)
	_label(general_host,"Replace variable names with numbers, or use Guided AES equations. Use * for multiplication and ^ for powers. % means divide by 100 (not modulo). ln is natural log; log10 is base 10. ans stores the last result without rounding. Enter calculates. Parentheses matter.",14)
	guided_host=VBoxContainer.new()
	guided_host.add_theme_constant_override("separation",8)
	body.add_child(guided_host)
	_button(guided_host,"Choose this floor’s first equation",select_floor_tool)
	tool_choice=OptionButton.new()
	tool_choice.clip_text=true
	for tool in tools:
		tool_choice.add_item("F%d · %s"%[tool.floor,tool.title])
		tool_choice.set_item_metadata(tool_choice.item_count-1,tool.id)
	guided_host.add_child(tool_choice)
	tool_choice.item_selected.connect(func(_index):_build_tool(str(tool_choice.get_selected_metadata())))
	tool_host=VBoxContainer.new()
	tool_host.add_theme_constant_override("separation",8)
	guided_host.add_child(tool_host)
	status=_label(body,"",15)
	result_host=VBoxContainer.new()
	result_host.add_theme_constant_override("separation",10)
	body.add_child(result_host)
	_label(body,"RECENT CALCULATIONS · this play session",15)
	history_text=_rich(body,"No calculations yet.")
	_label(column,"F2 / Esc closes only the calculator. Movement pauses while open. Drag the title to uncover the clue. Inputs and results stay when hidden.",13)
	_build_tool(str(tools[0].id))
	_update_mode()

func _insert(text: String) -> void:
	expression.grab_focus()
	expression.insert_text_at_caret(text)
func _drag_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		dragging=event.pressed
		drag_offset=get_global_mouse_position()-panel.global_position
		accept_event()
func _input(event: InputEvent) -> void:
	if not visible:return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:dragging=false
	if event is InputEventMouseMotion and dragging:
		panel.global_position=get_global_mouse_position()-drag_offset
		_clamp_position()
		get_viewport().set_input_as_handled()
func _fit() -> void:
	if not is_instance_valid(panel):return
	panel.size=Vector2(minf(460.0,size.x-24.0),maxf(360.0,minf(730.0,size.y-90.0)))
	if not positioned:
		panel.position=Vector2(size.x-panel.size.x-18.0,80.0)
		positioned=true
	_clamp_position()
func _clamp_position() -> void:
	panel.position=Vector2(clampf(panel.position.x,8.0,maxf(8.0,size.x-panel.size.x-8.0)),clampf(panel.position.y,80.0,maxf(80.0,size.y-panel.size.y-8.0)))
func show_for_floor(number: int) -> void:
	current_floor=number
	context_label.text="FLOOR %d · use the measurements as given; round final answers only"%number
	if previous_floor!=number:
		select_floor_tool()
		previous_floor=number
	show()
	_fit()
	call_deferred("_fit")
	if mode.selected==0:expression.grab_focus()
func _update_mode() -> void:
	general_host.visible=mode.selected==0
	guided_host.visible=mode.selected==1
func select_floor_tool() -> void:
	for i in range(tools.size()):
		if int(tools[i].floor)==current_floor:
			tool_choice.select(i)
			_build_tool(str(tools[i].id))
			return
func _remember_tool() -> void:
	if selected_tool.is_empty():return
	var draft={}
	for key in formula_fields:draft[key]=formula_fields[key].text
	tool_drafts[selected_tool]=draft
func tool_schema(id: String) -> Dictionary:
	for tool in tools:
		if tool.id==id:return tool
	return {}
func select_tool(id: String) -> void:
	for i in range(tool_choice.item_count):
		if str(tool_choice.get_item_metadata(i))==id:
			tool_choice.select(i)
			_build_tool(id)
			return
func _build_tool(id: String) -> void:
	_remember_tool()
	selected_tool=id
	if is_instance_valid(result_host):
		_clear(result_host)
		last_results=[]
		status.text=""
	_clear(tool_host)
	formula_fields.clear()
	var tool=tool_schema(id)
	_label(tool_host,tool.title,18)
	_label(tool_host,tool.guide,15)
	for eq in tool.equations:
		if equations.has(eq):_rich(tool_host,"[img width=100%]"+equations[eq].asset+"[/img]\n"+equations[eq].calculator)
	_label(tool_host,"Enter all supplied measurement digits. Each field also accepts arithmetic or ans. Guided angles always use DEGREES. ans is a number only; match the next field’s units.",14)
	var draft=tool_drafts.get(id,{})
	for field in tool.fields:
		_label(tool_host,field.label,15)
		var entry=LineEdit.new()
		entry.text=str(draft.get(field.key,field.default))
		entry.placeholder_text="Number or expression; no units"
		entry.max_length=512
		entry.custom_minimum_size.y=38
		tool_host.add_child(entry)
		formula_fields[field.key]=entry
		entry.text_submitted.connect(func(_text):calculate_tool())
	_button(tool_host,"Calculate this equation",calculate_tool)
func calculate_expression() -> void:
	var result=Math.evaluate(expression.text,degrees.selected==0,ans)
	if not result.ok:_error(result.message);return
	show_results(expression.text+" · "+("DEG" if degrees.selected==0 else "RAD"),[Solvers.item("Result",result.value)])
func calculate_tool() -> void:
	var raw={}
	for key in formula_fields:raw[key]=formula_fields[key].text
	var tool=tool_schema(selected_tool)
	var result=Solvers.solve(selected_tool,raw,tool.fields,ans)
	if not result.ok:_error(result.message);return
	_remember_tool()
	show_results(tool.title,result.results,result.message)
func _reveal_status() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(scroll) and visible and not status.text.is_empty():scroll.ensure_control_visible(status)

func _use_answer(value: float) -> void:
	ans=value
	ans_label.text="ans = "+Math.precise(value)
	status.text="ans set. Type ans in an expression or a guided input."

func _error(message: String) -> void:
	_clear(result_host)
	last_results=[]
	status.text=message
	status.add_theme_color_override("font_color",Color("9c2434"))
	_reveal_status()
func show_results(title: String,results: Array,note: String="") -> void:
	_clear(result_host)
	last_results=results.duplicate(true)
	_label(result_host,"RESULTS / "+title,15)
	status.text=note if not note.is_empty() else "Calculated. Copy full precision when chaining steps."
	status.add_theme_color_override("font_color",Color("236b77"))
	var summary=[]
	for result in results:
		var value=float(result.value)
		ans=value
		_label(result_host,result.name+(" ("+result.unit+")" if not result.unit.is_empty() else ""),16)
		_label(result_host,"Answer, 2 decimals: "+Math.rounded(value),20)
		var full=_label(result_host,"Full precision: "+Math.precise(value),14)
		full.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var row=HBoxContainer.new()
		result_host.add_child(row)
		_button(row,"Copy full",func():_copy(Math.precise(value)))
		_button(row,"Copy 2 dp",func():_copy(Math.rounded(value)))
		_button(row,"Use as ans",func():_use_answer(value))
		summary.append(result.name+" = "+Math.precise(value)+(" "+result.unit if not result.unit.is_empty() else ""))
	ans_label.text="ans = "+Math.precise(ans)+" · last quantity; Use as ans selects another"
	history.push_front(title+"\n"+"; ".join(summary))
	if history.size()>20:history.resize(20)
	history_text.text="\n\n".join(history)
	# History contains user expressions, so keep it literal rather than parsing
	# typed brackets as formatting. Formula cards alone use authored BBCode.
	history_text.bbcode_enabled=false
	_reveal_status()
func _copy(text: String) -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.clipboard_set(text)
	status.text="Copied "+text+". Paste with Ctrl+V into the desired field."
