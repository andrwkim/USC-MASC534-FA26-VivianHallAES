extends SceneTree
## Numeric/domain regressions for the arithmetic parser and every guided tool.
## Golden results cover case questions plus independent synthetic inverse tests.
const Math=preload("res://scripts/calculator_math.gd")
const Solvers=preload("res://scripts/calculator_solvers.gd")
var checks=0
var failures=0
var tools: Array
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("CALCULATOR MATH: "+message)
func near(a: float,b: float,tol: float=0.00000001) -> bool:return is_finite(a) and abs(a-b)<=tol*maxf(1.0,abs(b))
func expression(text: String,expected: float,degrees=true,ans=0.0) -> void:
	var r=Math.evaluate(text,degrees,ans)
	check(r.ok and near(r.get("value",NAN),expected),"expression "+text+": "+str(r))
func tool(id: String,raw: Dictionary,expected: Array) -> void:
	var schema=[]
	for record in tools:
		if record.id==id:schema=record.fields;break
	var r=Solvers.solve(id,raw,schema)
	check(r.ok,"tool "+id+": "+r.message)
	if r.ok:
		check(r.results.size()==expected.size(),"result count "+id)
		for i in range(mini(r.results.size(),expected.size())):check(near(r.results[i].value,expected[i],0.000001),"result %s/%d"%[id,i])
	# Missing inputs must not silently use zero or retain an old result.
	check(not Solvers.solve(id,{},schema).ok,"blank inputs "+id)
func reject(id: String,raw: Dictionary) -> void:
	var schema=[]
	for record in tools:
		if record.id==id:schema=record.fields;break
	check(not Solvers.solve(id,raw,schema).ok,"invalid domain "+id+str(raw))
func _initialize() -> void:
	tools=JSON.parse_string(FileAccess.get_file_as_string("res://data/calculator_tools.json"))
	for pair in [["2+3*4",14],["(2+3)*4",20],["2^3^2",512],["-2^2",-4],["(-2)^2",4],["2^-2",0.25],["70%",0.7],["200*5%",10],["1.2e-3 + .5",0.5012],["sqrt(9)+abs(-2)",5],["ln(exp(2))",2],["log10(1000)",3],["sin(30)",0.5],["cos(60)",0.5],["tan(45)",1],["max(2,min(5,3))",3],["3² + 2×4 ÷ 2",13],["exp(-3.2/(1.6*cos(60)))",0.0183156388887342]]:expression(pair[0],pair[1])
	expression("cos(pi)",-1,false)
	expression("sin(pi/2)",1,false)
	expression("ans*100",1.41421356237,true,0.0141421356237)
	for text in ["","1/0","sqrt(-1)","ln(0)","ln(-2)","tan(90)","2(3)","sqrt()","min(1)","unknown(2)","log(100)","sin(2,3)","(1+2","1+2)","1e309","exp(1000)","(-1)^0.5","0^-1","1;2",'load("res://project.godot")',"OS.execute(1)","get_tree()","1=1","[1,2]","2".repeat(513),"(".repeat(50)+"1"+")".repeat(50)]:check(not Math.evaluate(text).ok,"reject expression "+text.left(50))
	for value in [0.0,1.012,1.0/3.0,0.01414213562373095,1.0e-30,1.0e100,-167.0]:
		var r=Math.evaluate(Math.precise(value))
		check(r.ok and near(r.get("value",NAN),value,0.000000000001),"copy precision roundtrip "+str(value))
	check(Math.rounded(-0.0001)=="0.00","no negative display zero")
	check(Math.rounded(0.01414213562)=="0.01","hundredths uncertainty")
	tool("emission",{"ei":1000,"ef":80,"radiative":0.4},[920,0.6])
	tool("escape",{"z":3.2,"length":1.6,"angle":60,"fraction":0.95},[0.0183156388887,2.39658581884,0.8])
	tool("calibration",{"true1":500,"display1":512,"true2":1500,"display2":1524},[1.012,6])
	tool("correct",{"display":1827.6,"gain":1.012,"offset":6,"beam":3000},[1800,1200])
	tool("holdout",{"true":1000,"display":1018.4,"gain":1.012,"offset":6,"tolerance":0.5},[1018,0.4])
	tool("shift",{"feature1":1800,"feature2":2300,"beam1":3000,"beam2":3500},[500,1,1200,1200])
	tool("response",{"i1":180,"s1":0.25,"i2":300,"s2":1},[720,300,2.4])
	tool("resolution",{"intrinsic":3,"instrument":2,"separation":6,"factor":1.5},[sqrt(13),1.5*sqrt(13)])
	tool("tile",{"cu":600,"carbon":100,"exposure":2,"reference":1000,"cu_limit":0.4,"c_limit":25},[300,50,0.3])
	tool("coverage",{"covered":"2+3+1+3+2+3","total":20},[0.7,70])
	tool("count_known",{"signal":20,"background":80,"time":1,"target":5},[20,80,2,6.25])
	tool("count_measured",{"signal":20,"background":80,"time":1,"target":5},[20,80,20/sqrt(180),11.25,22.5])
	tool("uniform_inverse",{"ratio":0.4561911,"length":1.6,"angle":0},[-1.6*log(0.4561911)])
	tool("uniform_forward",{"thickness":1.6,"length":1.6,"angle":0},[exp(-1),100*exp(-1)])
	tool("patchy_forward",{"coverage":0.7,"thickness":2.4,"length":1.6,"angle":0},[0.456191112104,45.6191112104])
	tool("patchy_inverse",{"ratio":0.456191112104,"coverage":0.7,"length":1.6,"angle":0},[2.4])
	tool("gap",{"observed":0.4,"predicted":0.25},[15])
	tool("two_angle",{"normal":0.8944733,"grazing":0.8446260,"length":1.6},[0.2,1.2])
	tool("carbon",{"coverage":0.2,"thickness":1.2,"length":1.2},[0.126424111766,12.6424111766])
	tool("difference",{"suspect":0.6053,"reference":0.04,"u1":0.01,"u2":0.01,"k":3},[0.5653,sqrt(0.0002),3*sqrt(0.0002)])
	tool("resistance",{"before":250,"after":80,"control_before":245,"control_after":242},[-170,-3,-167])
	tool("uniform_uncertainty",{"ratio":0.5,"length":1.6,"u_ratio":0.02,"u_length":0.1},[-1.6*log(0.5),sqrt(pow(0.1*log(0.5),2)+pow(1.6*0.02/0.5,2))])
	var pre=0.3+0.7*exp(-2.4/cos(deg_to_rad(45)))
	var post=0.8+0.2*exp(-1.2/cos(deg_to_rad(45)))
	tool("transfer",{"pre_f":0.7,"pre_t":2.4,"post_f":0.2,"post_t":1.2,"length":1,"angle":45},[100*pre,100*post,100*(post-pre)])
	reject("escape",{"z":3.2,"length":0,"angle":0,"fraction":0.95})
	reject("escape",{"z":3.2,"length":1.6,"angle":90,"fraction":0.95})
	reject("escape",{"z":3.2,"length":1.6,"angle":0,"fraction":1})
	reject("calibration",{"true1":500,"display1":512,"true2":500,"display2":1524})
	reject("patchy_inverse",{"ratio":0.3,"coverage":0.7,"length":1.6,"angle":0})
	reject("patchy_inverse",{"ratio":0.4,"coverage":0,"length":1.6,"angle":0})
	reject("two_angle",{"normal":1,"grazing":1,"length":1.6})
	reject("two_angle",{"normal":0.8,"grazing":0.1,"length":1.6})
	reject("uniform_inverse",{"ratio":1.2,"length":1.6,"angle":0})
	reject("uniform_inverse",{"ratio":0,"length":1.6,"angle":0})
	reject("coverage",{"covered":21,"total":20})
	reject("count_known",{"signal":0,"background":80,"time":1,"target":5})
	# Inversion roundtrips at different independent physical parameters.
	var schema=[]
	for t in tools:
		if t.id=="two_angle":schema=t.fields
	for f in [0.15,0.45,0.9,1.0]:
		for thickness in [0.3,1.8,3.2]:
			var r0=1-f+f*exp(-thickness/1.7)
			var r60=1-f+f*exp(-2*thickness/1.7)
			var solved=Solvers.solve("two_angle",{"normal":r0,"grazing":r60,"length":1.7},schema)
			check(solved.ok,"independent two-angle fit")
			if solved.ok:
				check(near(solved.results[0].value,f),"fit recovers independent coverage")
				check(near(solved.results[1].value,thickness),"fit recovers independent thickness")
	print("CALCULATOR MATH TESTS: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
