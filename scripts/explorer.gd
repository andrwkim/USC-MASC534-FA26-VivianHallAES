extends VBoxContainer
## Open parameter studies complement the case's fixed assessment questions.
## Their values never overwrite the assessment answers or specimen parameters.
const Scope=preload("res://scripts/scope_rules.gd")
const Rules=preload("res://scripts/case_rules.gd")
const Chart=preload("res://scripts/chart.gd")
var background_mode: OptionButton
var floor_number=0
var controls={}
var chart: Control
var readout: RichTextLabel
var rendered_text=""

func configure(number: int) -> void:
	floor_number=number
	add_theme_constant_override("separation",10)
	var heading=Label.new()
	heading.text="PARAMETER LAB / change a value to test the model"
	heading.add_theme_font_size_override("font_size",18)
	heading.add_theme_color_override("font_color",Color("236b77"))
	add_child(heading)
	var specs=[]
	match number:
		7: specs=[["initial","Initial-state energy (eV)",1000,200,1600,10],["final","Final-state energy (eV)",80,0,400,10],["beam","Primary beam energy (eV)",3000,200,5000,100],["omega","Radiative probability",0.4,0,1,0.05]]
		6: specs=[["length","Supplied IMFP (nm)",1.6,0.5,3,0.1],["angle","Angle from normal (degrees)",0,0,60,5],["depth","Test depth (nm)",3.2,0,8,0.2]]
		5: specs=[["instrument","Instrument Gaussian FWHM (eV)",2,0.5,10,0.5],["intrinsic","Intrinsic Gaussian FWHM (eV)",3,1,6,0.5],["gap","Equal-peak separation (eV)",6,2,12,0.5]]
		4: specs=[["signal","Net signal rate (counts/s)",20,5,100,5],["background","Known background rate (counts/s)",80,0,400,10],["dwell","Dwell time (s)",1,0.1,20,0.1]]
		3: specs=[["f","Covered-area fraction",0.7,0,1,0.05],["t","Covered-layer thickness (nm)",2.4,0,8,0.1],["length","Overlayer-thickness EAL (nm)",1.6,0.5,3,0.1],["angle","Test angle from normal (degrees)",0,0,60,5]]
		2: specs=[["ratio","Uniform benchmark substrate ratio",0.5,0.1,0.95,0.01],["length","Overlayer-thickness EAL (nm)",1.6,0.5,3,0.1],["u_ratio","Standard u(ratio)",0.02,0,0.1,0.005],["u_length","Standard u(EAL) (nm)",0.1,0,0.3,0.01]]
	for spec in specs:
		var row=HBoxContainer.new()
		add_child(row)
		var label=Label.new()
		label.text=spec[1]
		label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(label)
		var input=SpinBox.new()
		input.min_value=spec[3]
		input.max_value=spec[4]
		input.step=spec[5]
		input.value=spec[2]
		input.custom_minimum_size.x=150
		row.add_child(input)
		controls[spec[0]]=input
		input.value_changed.connect(func(_value): refresh())
	if number==4:
		background_mode=OptionButton.new()
		background_mode.add_item("Known expected background / variance S+B")
		background_mode.add_item("Independent equal-dwell background / variance S+2B")
		add_child(background_mode)
		background_mode.item_selected.connect(func(_index): refresh())
	readout=RichTextLabel.new()
	readout.fit_content=true
	readout.scroll_active=false
	readout.selection_enabled=true
	readout.add_theme_color_override("default_color",Color("213d4b"))
	add_child(readout)
	chart=Chart.new()
	add_child(chart)
	refresh()

func value(key: String) -> float:
	return controls[key].value

func refresh() -> void:
	if not is_instance_valid(readout) or not is_instance_valid(chart): return
	match floor_number:
		7:
			var kinetic=value("initial")-value("final")
			var allowed=value("beam")>=value("initial") and kinetic>0.0
			chart.kind="levels"
			chart.parameters.initial=value("initial")
			chart.parameters.final=value("final")
			chart.parameters.beam=value("beam")
			rendered_text="Primary beam = %.1f eV; toy EK = %.1f eV; Auger branching = %.2f. %s\nThis is total-state energy bookkeeping for toy atom T, not a real Cu KLL calculation." % [value("beam"),kinetic,1.0-value("omega"),"Energetically allowed by the stated threshold (not a yield prediction)." if allowed else "Not energetically accessible under these toy inputs."]
		6:
			chart.kind="escape"
			chart.parameters.length=value("length")
			chart.parameters.angle=value("angle")
			var probability=Rules.atten(value("depth"),value("length"),value("angle"))
			rendered_text="P(no inelastic loss from %.2f nm) = %.6f\nD95 = %.4f nm; mean depth in this distribution = %.4f nm.\nGreen: fixed-depth survival P(z). Gold: cumulative contribution F(z). These are different quantities." % [value("depth"),probability,Rules.information_depth(value("length"),value("angle"),0.95),value("length")*cos(deg_to_rad(value("angle")))]
		5:
			chart.kind="resolution"
			chart.parameters.instrument=value("instrument")
			chart.parameters.intrinsic=value("intrinsic")
			chart.parameters.gap=value("gap")
			var width=Rules.gaussian_width(value("intrinsic"),value("instrument"))
			rendered_text="Total Gaussian FWHM = %.5f eV; declared threshold 1.5 W = %.5f eV; separation = %.2f eV.\n%s\nThis I(E) test pair is separate from the approximate derivative AES reference spectrum below." % [width,1.5*width,value("gap"),"Separation passes the teaching heuristic." if value("gap")>=1.5*width else "Separation fails the teaching heuristic."]
		4:
			chart.kind="noise"
			chart.parameters.signal=value("signal")
			chart.parameters.background=value("background")
			var dwell=value("dwell")
			var estimated=background_mode.selected==1
			chart.parameters.estimated_background=estimated
			var target=Scope.target_dwell(value("signal"),value("background"),5.0,estimated)
			rendered_text="Net S = %.2f counts; expected B = %.2f counts; SNR = %.4f\nDwell for SNR 5 = %.4f s PER acquisition. %s\nLonger exposure does not cure drift, damage or an incorrect background model." % [value("signal")*dwell,value("background")*dwell,Scope.counting_snr(value("signal"),value("background"),dwell,estimated),target,"Independent background: two sequential acquisitions total %.4f s, excluding overhead." % (2.0*target) if estimated else "Known expected background: variance S+B."]
		3:
			chart.kind="model"
			chart.parameters.f=value("f")
			chart.parameters.t=value("t")
			chart.parameters.length=value("length")
			chart.parameters.case_points=false
			rendered_text="Predicted substrate ratio at %.1f° = %.6f (%.3f%%).\nA model prediction under planar area averaging; no observed data are being fitted in this open lab." % [value("angle"),Rules.ratio(value("f"),value("t"),value("length"),value("angle")),100.0*Rules.ratio(value("f"),value("t"),value("length"),value("angle"))]
		2:
			chart.kind="uncertainty"
			chart.parameters.length=value("length")
			var thickness=-value("length")*log(value("ratio"))
			var uncertainty=Rules.thickness_uncertainty(value("ratio"),value("length"),value("u_ratio"),value("u_length"))
			rendered_text="Separate UNIFORM benchmark: d = %.5f nm; combined standard u(d) = %.5f nm.\nIndependent inputs, first-order propagation, normal emission. This is k=1 and omits model/morphology error." % [thickness,uncertainty]
	readout.text=rendered_text
	chart.queue_redraw()
