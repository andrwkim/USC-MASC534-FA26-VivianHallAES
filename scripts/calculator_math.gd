extends RefCounted
## Arithmetic-only recursive-descent parser. Never executes GDScript, loads a
## resource, or calls a scene method. Calculator state is separate from the case.
var tokens: Array = []
var cursor=0
var problem=""
var degree_mode=true
var previous_answer=0.0
var depth=0

static func evaluate(text: String, degrees: bool=true, ans: float=0.0) -> Dictionary:
	var parser=load("res://scripts/calculator_math.gd").new()
	parser.degree_mode=degrees
	parser.previous_answer=ans
	return parser.run(text)

func run(text: String) -> Dictionary:
	if text.strip_edges().is_empty():return {"ok":false,"message":"Enter an expression first."}
	if text.length()>512:return {"ok":false,"message":"Use an expression shorter than 513 characters."}
	text=text.replace("×","*").replace("÷","/").replace("−","-").replace("π","pi").replace("²","^2").replace("**","^")
	var number=RegEx.new()
	number.compile("^(?:[0-9]+(?:\\.[0-9]*)?|\\.[0-9]+)(?:[eE][+-]?[0-9]+)?")
	var name=RegEx.new()
	name.compile("^[A-Za-z_][A-Za-z_0-9]*")
	var pos=0
	while pos<text.length():
		var ch=text[pos]
		if ch in [" ","\n","\t","\r"]:pos+=1;continue
		var match_number=number.search(text.substr(pos))
		if match_number:
			var literal=match_number.get_string()
			var value=literal.to_float()
			if not is_finite(value):return {"ok":false,"message":"That number is too large."}
			tokens.append(["number",value]);pos+=literal.length()
		else:
			var match_name=name.search(text.substr(pos))
			if match_name:
				var literal=match_name.get_string()
				tokens.append(["name",literal.to_lower()]);pos+=literal.length()
			elif ch in ["+","-","*","/","^","%","(",")",","]:
				tokens.append([ch,ch]);pos+=1
			else:return {"ok":false,"message":"Unexpected character '%s'. Use numbers, arithmetic and the listed functions."%ch}
		if tokens.size()>256:return {"ok":false,"message":"Split this into shorter calculations."}
	tokens.append(["end",""])
	var result=sum_expression()
	if problem.is_empty() and kind()!="end":problem="Unexpected input. Use * for multiplication and check parentheses."
	if problem.is_empty() and not is_finite(result):problem="Result is outside the finite number range. Check the inputs."
	return {"ok":problem.is_empty(),"value":result if problem.is_empty() else 0.0,"message":problem}

func kind() -> String:return tokens[cursor][0]
func take(token: String) -> bool:
	if kind()==token:cursor+=1;return true
	return false
func bad(message: String) -> float:
	if problem.is_empty():problem=message
	return 0.0
func sum_expression() -> float:
	var result=product()
	while problem.is_empty() and kind() in ["+","-"]:
		var op=kind();cursor+=1
		var right=product()
		result=result+right if op=="+" else result-right
	return result
func product() -> float:
	var result=unary()
	while problem.is_empty() and kind() in ["*","/"]:
		var op=kind();cursor+=1
		var right=unary()
		if op=="/" and right==0.0:return bad("Cannot divide by zero.")
		result=result*right if op=="*" else result/right
	return result
func unary() -> float:
	depth+=1
	if depth>40:depth-=1;return bad("Too many nested operations; split the calculation.")
	var result: float
	if take("+"):result=unary()
	elif take("-"):result=-unary()
	else:result=power()
	depth-=1
	return result
func power() -> float:
	var result=postfix()
	if take("^"):
		var right=unary()
		if result==0.0 and right<=0.0:return bad("Zero needs a positive exponent here.")
		if result<0.0 and not is_equal_approx(right,round(right)):return bad("A negative base needs an integer exponent for a real result.")
		result=pow(result,right)
	return result
func postfix() -> float:
	var result=primary()
	while take("%"):
		result/=100.0
	return result
func primary() -> float:
	if not problem.is_empty():return 0.0
	if kind()=="number":
		var result=float(tokens[cursor][1]);cursor+=1;return result
	if take("("):
		var result=sum_expression()
		if not take(")"):return bad("Missing closing parenthesis.")
		return result
	if kind()=="name":
		var name=str(tokens[cursor][1]);cursor+=1
		if name=="pi":return PI
		if name=="e":return exp(1.0)
		if name=="ans":return previous_answer
		if not take("("):return bad("Unknown name '%s'. Functions need parentheses."%name)
		var arguments: Array = []
		if not take(")"):
			arguments.append(sum_expression())
			while take(",") and problem.is_empty():arguments.append(sum_expression())
			if not take(")"):return bad("Missing closing parenthesis after "+name+".")
		return function_value(name,arguments)
	return bad("Expected a number, function or opening parenthesis.")
func function_value(name: String,args: Array) -> float:
	if name in ["min","max"]:
		if args.size()!=2:return bad(name+" needs two arguments.")
		return minf(args[0],args[1]) if name=="min" else maxf(args[0],args[1])
	if args.size()!=1:return bad(name+" needs one argument.")
	var x=float(args[0])
	match name:
		"sqrt":return sqrt(x) if x>=0.0 else bad("Square root needs a nonnegative input.")
		"ln":return log(x) if x>0.0 else bad("Natural logarithm needs a positive input.")
		"log10":return log(x)/log(10.0) if x>0.0 else bad("log10 needs a positive input.")
		"exp":return exp(x)
		"abs":return abs(x)
		"sin":return sin(deg_to_rad(x) if degree_mode else x)
		"cos":return cos(deg_to_rad(x) if degree_mode else x)
		"tan":
			var angle=deg_to_rad(x) if degree_mode else x
			return tan(angle) if abs(cos(angle))>0.000000000001 else bad("Tangent is undefined at that angle.")
	return bad("Unknown function '%s'. Use the listed functions."%name)

static func precise(value: float) -> String:
	# Enough significant figures to chain the case calculations without first
	# rounding gain, probabilities or uncertainties to two decimal places.
	return var_to_str(value)
static func rounded(value: float) -> String:
	return "%.2f"%(0.0 if abs(value)<0.005 else value)
