extends Control
## A native Godot chart widget. Numerical evidence remains in the case tables.
const Scope = preload("res://scripts/scope_rules.gd")
const Rules = preload("res://scripts/case_rules.gd")
var kind = "spectrum"
var parameters = {"beam":3000.0,"width":85.0,"f":0.5,"t":1.5,"length":1.6}
var scans: Array = []

func _ready() -> void:
	custom_minimum_size = Vector2(0,245)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resized.connect(queue_redraw)

func _draw() -> void:
	draw_style_box(_background(),Rect2(Vector2.ZERO,size))
	if size.x < 100:
		return
	if kind=="levels":
		_draw_levels()
		return
	var font = ThemeDB.fallback_font
	var r = Rect2(60,30,size.x-80,size.y-75)
	var xmin = 200.0
	var xmax = 2400.0
	var ymin = -1.1
	var ymax = 1.1
	var xlabel = "Calibrated kinetic energy (eV)"
	var ylabel = "dN/dE (a.u.)"
	if kind=="escape":
		xmin=0.0; xmax=10.0; ymin=0.0; ymax=1.05
		xlabel="Depth below surface (nm)"; ylabel="Survival P(z) / cumulative F(z)"
	elif kind=="resolution":
		xmin=590.0; xmax=622.0; ymin=0.0; ymax=2.05
		xlabel="Test-pair kinetic energy (eV)"; ylabel="I(E), normalized Gaussian peaks"
	elif kind=="noise":
		xmin=0.0; xmax=20.0; ymin=0.0; ymax=maxf(10.0,Scope.counting_snr(parameters.signal,parameters.background,20.0,parameters.get("estimated_background",false))*1.05)
		xlabel="Dwell time (s)"; ylabel="SNR / "+("independent equal-dwell background" if parameters.get("estimated_background",false) else "known expected background")
	elif kind=="uncertainty":
		xmin=0.1; xmax=0.95; ymin=0.0; ymax=8.0
		xlabel="Uniform-film substrate ratio R"; ylabel="Uniform inferred thickness (nm)"
	elif kind == "stripe":
		xmin=-100.0; xmax=100.0; ymin=0.0; ymax=1.05
		xlabel="Across reference stripe (nm)"; ylabel="Relative stripe response"
	elif kind == "model":
		xmin=0.0; xmax=60.0; ymin=0.0; ymax=1.05
		xlabel="Emission angle from normal (degrees)"; ylabel="Substrate ratio / EAL %.2f nm" % parameters.length
	for i in range(5):
		var fraction = float(i)/4.0
		var y = r.end.y-fraction*r.size.y
		draw_line(Vector2(r.position.x,y),Vector2(r.end.x,y),Color("38515d"))
		draw_string(font,Vector2(6,y+5),"%.2f" % lerp(ymin,ymax,fraction),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("dfebef"))
		draw_string(font,Vector2(r.position.x+fraction*r.size.x-10,r.end.y+20),("%.2f" if kind=="uncertainty" else "%.0f") % lerp(xmin,xmax,fraction),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("dfebef"))
	draw_string(font,Vector2(16,18),ylabel,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("dfebef"))
	draw_string(font,Vector2(size.x/2-120,size.y-7),xlabel,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("dfebef"))
	var points = PackedVector2Array()
	for i in range(1601):
		var x = lerp(xmin,xmax,float(i)/1600.0)
		var y = 0.0
		if kind=="escape":
			y=Rules.atten(x,parameters.length,parameters.angle)
		elif kind=="resolution":
			var sigma=Rules.gaussian_width(parameters.intrinsic,parameters.instrument)/(2.0*sqrt(2.0*log(2.0)))
			y=exp(-0.5*pow((x-600.0)/sigma,2))+exp(-0.5*pow((x-600.0-parameters.gap)/sigma,2))
		elif kind=="noise": y=Scope.counting_snr(parameters.signal,parameters.background,x,parameters.get("estimated_background",false))
		elif kind=="uncertainty": y=-parameters.length*log(x)
		elif kind == "stripe":
			y = Rules.stripe(x,parameters.width)
		elif kind == "model":
			y = Rules.ratio(parameters.f,parameters.t,parameters.length,x)
		else:
			for peak in [[272.0,0.55],[510.0,0.38],[776.0,0.18],[840.0,0.30],[920.0,0.8],[parameters.beam-1200.0,0.45]]:
				var z = (x-(peak[0]-4.0))/4.0
				y -= peak[1]*z*exp((1.0-z*z)/2.0)
		points.append(Vector2(r.position.x+(x-xmin)/(xmax-xmin)*r.size.x,r.end.y-(y-ymin)/(ymax-ymin)*r.size.y))
	draw_polyline(points,Color("b7df82"),2.0,true)
	if kind=="model" and parameters.has("uniform_thickness"):
		var uniform_points = PackedVector2Array()
		for i in range(301):
			var angle = 60.0*float(i)/300.0
			var ratio = Rules.atten(parameters.uniform_thickness,parameters.length,angle)
			uniform_points.append(Vector2(r.position.x+angle/60.0*r.size.x,r.end.y-ratio/1.05*r.size.y))
		draw_polyline(uniform_points,Color("8dcbff"),2.0,true)
		draw_string(font,r.position+Vector2(12,18),"Patchy model",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("b7df82"))
		draw_string(font,r.position+Vector2(12,35),"Baseline-fitted uniform model",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("8dcbff"))
	if kind=="escape":
		var cumulative=PackedVector2Array()
		for i in range(501):
			var depth=10.0*float(i)/500.0
			var fraction=1.0-Rules.atten(depth,parameters.length,parameters.angle)
			cumulative.append(Vector2(r.position.x+depth/10.0*r.size.x,r.end.y-fraction/1.05*r.size.y))
		draw_polyline(cumulative,Color("ffd05a"),2.0,true)
	if kind=="noise":
		var y=r.end.y-5.0/ymax*r.size.y
		draw_line(Vector2(r.position.x,y),Vector2(r.end.x,y),Color("ffd05a"),1.0)
	if kind == "model" and parameters.get("case_points",true):
		for scan in [{"length":1.6,"angle":0.0,"ratio":Rules.baseline()}]+scans:
			if is_equal_approx(scan.length,parameters.length):
				var point = Vector2(r.position.x+scan.angle/60.0*r.size.x,r.end.y-scan.ratio/1.05*r.size.y)
				draw_circle(point,4,Color("ffd05a"))

func _background() -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color=Color("102936")
	style.set_corner_radius_all(8)
	return style

func _draw_levels() -> void:
	var font=ThemeDB.fallback_font
	var ink=Color("dfebef")
	var x=50.0
	var right=size.x-40.0
	draw_string(font,Vector2(x,24),"Toy total-state energy diagram / not atomic subshell binding energies",HORIZONTAL_ALIGNMENT_LEFT,-1,15,ink)
	var initial=parameters.get("initial",1000.0)
	var final=parameters.get("final",80.0)
	for item in [[70.0,"Initial core-hole state",initial,Color("ffd05a")],[155.0,"Final two-L-vacancy state",final,Color("b7df82")]]:
		draw_line(Vector2(x,item[0]),Vector2(right-170,item[0]),item[3],3.0)
		draw_string(font,Vector2(x,item[0]-12),"%s / %.1f eV" % [item[1],item[2]],HORIZONTAL_ALIGNMENT_LEFT,-1,16,ink)
	var arrow_x=right-115.0
	draw_line(Vector2(arrow_x,72),Vector2(arrow_x,153),Color("81bfdf"),3.0)
	draw_line(Vector2(arrow_x,153),Vector2(arrow_x-8,141),Color("81bfdf"),3.0)
	draw_line(Vector2(arrow_x,153),Vector2(arrow_x+8,141),Color("81bfdf"),3.0)
	draw_string(font,Vector2(arrow_x+12,112),"EK %.1f eV" % (initial-final),HORIZONTAL_ALIGNMENT_LEFT,-1,16,ink)
	draw_string(font,Vector2(x,205),"K vacancy + L filling electron + L emitted electron => KLL; final state has two L holes",HORIZONTAL_ALIGNMENT_LEFT,-1,14,ink)
