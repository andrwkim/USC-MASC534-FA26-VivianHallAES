extends SceneTree
## Grading regression: every final numeric entry accepts hundredths, while
## wrong answers, blanks and scientific interpretation traps still fail.
const Rules = preload("res://scripts/case_rules.gd")
const Precision = preload("res://scripts/answer_precision.gd")
var checks=0
var failures=0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("ROUNDING: "+message)
func _initialize() -> void:
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/case.json"))
	var fixture=JSON.parse_string(FileAccess.get_file_as_string("res://tests/answers.json"))
	for rounded in [false,true]:
		var state=Rules.fresh()
		for floor_number in range(7,0,-1):
			var key=str(floor_number)
			state.floor=floor_number
			state.inspected[key]=[1,2,3]
			var answers=fixture[key].duplicate(true)
			if rounded:
				for field in data.fields[key]:
					if field[2]=="number":answers[field[0]]=snappedf(float(answers[field[0]]),0.01)
			if floor_number==4:
				state.map_acquired=true
				state.map_probe=35.0
			if floor_number==3:
				check(Rules.acquire(state,0.75,0.0).ok,"first scan")
				check(Rules.acquire(state,1.6,60.0).ok,"last scan")
			var result=Rules.validate(state,answers,data.fields[key])
			check(result.ok,"F%d %s: %s"%[floor_number,"hundredths" if rounded else "precise",result.message])
			if not result.ok:continue
			for field in data.fields[key]:
				if field[2]!="number":continue
				var bad=answers.duplicate(true)
				bad[field[0]]=float(answers[field[0]])+1000.0
				check(not Rules.validate(state,bad,data.fields[key]).ok,"wrong "+key+"/"+field[0])
				bad[field[0]]=""
				check(not Rules.validate(state,bad,data.fields[key]).ok,"blank "+key+"/"+field[0])
				bad[field[0]]="nan"
				check(not Rules.validate(state,bad,data.fields[key]).ok,"nonfinite "+key+"/"+field[0])
			state.merge(result.updates,true)
	check(Precision.accepts(0.14,Rules.atten(3.2,1.6,0.0),0.001),"rounded probability")
	check(not Precision.accepts(0.13,Rules.atten(3.2,1.6,0.0),0.001),"adjacent wrong hundredth rejected")
	check(Precision.accepts(0.37,exp(-1.0),0.0001),"rounded limiting ratio")
	check(not Precision.accepts(0.36,exp(-1.0),0.0001),"wrong limiting ratio rejected")
	check(Precision.accepts(0.01,sqrt(0.0002),0.0002),"rounded standard uncertainty")
	check(not Precision.accepts(0.02,sqrt(0.0002),0.0002),"linear uncertainty sum still rejected")
	check(not Precision.accepts(NAN,0.0,0.1),"NaN rejected")
	check(not Precision.accepts(INF,0.0,0.1),"infinity rejected")
	# Half-cent endpoints permit either tie-rounding convention, with float slack.
	check(Precision.accepts(1.00,1.005,0.0),"lower half-cent boundary")
	check(Precision.accepts(1.01,1.005,0.0),"upper half-cent boundary")
	print("ANSWER ROUNDING TESTS: %d checks; %d failures"%[checks,failures])
	quit(0 if failures==0 else 1)
