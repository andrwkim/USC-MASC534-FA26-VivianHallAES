extends RefCounted
## Guided equation tools operate only on supplied user inputs. No case state is
## read or written. Full precision is retained; rounding happens only in the UI.
const Math=preload("res://scripts/calculator_math.gd")
static func failure(message: String) -> Dictionary:return {"ok":false,"message":message,"results":[]}
static func item(name: String,value: float,unit: String="") -> Dictionary:return {"name":name,"value":value,"unit":unit}
static func solve(id: String,raw: Dictionary,schema: Array,ans: float=0.0) -> Dictionary:
	var v={}
	for field in schema:
		var evaluated=Math.evaluate(str(raw.get(field.key,"")),true,ans)
		if not evaluated.ok:return failure(field.label+": "+evaluated.message)
		v[field.key]=evaluated.value
	var out=[]
	var note=""
	# Guard physical domains before evaluating powers, logarithms or divisions.
	for key in ["length","exposure","reference_rate","total","s1","s2","gain","factor","target","k"]:
		if v.has(key) and v[key]<=0.0:return failure(key.replace("_"," ")+" must be positive.")
	for key in ["z","thickness","pre_t","post_t","intrinsic","instrument","separation","background","time","cu","carbon","u1","u2","u_ratio","u_length","covered","cu_limit","c_limit","before","after","control_before","control_after"]:
		if v.has(key) and v[key]<0.0:return failure(key.replace("_"," ")+" cannot be negative.")
	for key in ["coverage","pre_f","post_f","radiative"]:
		if v.has(key) and (v[key]<0.0 or v[key]>1.0):return failure(key+" must be a fraction from 0 to 1, not a percent.")
	if v.has("angle") and (v.angle<0.0 or v.angle>=90.0):return failure("Use an angle from the normal in degrees: 0 to less than 90.")
	var c=cos(deg_to_rad(v.get("angle",0.0)))
	match id:
		"emission":
			if v.ei<0.0 or v.ef<0.0 or v.ei<v.ef:return failure("Use nonnegative whole-state energies with initial energy at least final energy.")
			out=[item("Auger kinetic energy",v.ei-v.ef,"eV"),item("Auger branching probability",1.0-v.radiative,"fraction")]
		"escape":
			if v.fraction<=0.0 or v.fraction>=1.0:return failure("Contribution target must be strictly between 0 and 1.")
			out=[item("No-inelastic-loss probability",exp(-v.z/(v.length*c)),"fraction"),item("Cumulative information depth",-v.length*c*log(1.0-v.fraction),"nm"),item("Mean depth in this distribution",v.length*c,"nm")]
		"calibration":
			if v.true1<0.0 or v.true2<0.0 or v.display1<0.0 or v.display2<0.0:return failure("Standard energies must be nonnegative.")
			if v.true1==v.true2:return failure("Use two different true energies.")
			var g=(v.display2-v.display1)/(v.true2-v.true1)
			if g<=0.0:return failure("The standard pairs must give a positive gain; check their order.")
			out=[item("Calibration gain g",g),item("Calibration offset b",v.display1-g*v.true1,"eV")]
		"correct":
			var energy=(v.display-v.offset)/v.gain
			if energy<0.0 or v.beam<0.0:return failure("Corrected feature and beam energies must be nonnegative.")
			out=[item("Corrected feature energy",energy,"eV"),item("Beam minus corrected feature",v.beam-energy,"eV")]
		"holdout":
			if v.tolerance<0.0 or v["true"]<0.0:return failure("Use nonnegative true energy and residual tolerance.")
			var predicted=v.gain*v["true"]+v.offset
			var residual=v.display-predicted
			out=[item("Predicted displayed energy",predicted,"eV"),item("Measured minus predicted",residual,"eV")]
			note="Passes the declared residual tolerance." if abs(residual)<=v.tolerance+0.000000001 else "Does not pass the declared residual tolerance."
		"shift":
			if v.beam1==v.beam2:return failure("Use two different beam energies.")
			out=[item("Corrected feature shift",v.feature2-v.feature1,"eV"),item("Feature shift / beam shift",(v.feature2-v.feature1)/(v.beam2-v.beam1)),item("Loss at beam 1",v.beam1-v.feature1,"eV"),item("Loss at beam 2",v.beam2-v.feature2,"eV")]
		"response":
			if v.i1<0.0 or v.i2<=0.0:return failure("First amplitude must be nonnegative; reference amplitude must be positive.")
			var first=v.i1/v.s1
			var second=v.i2/v.s2
			out=[item("First corrected response",first),item("Reference corrected response",second),item("Corrected response ratio",first/second)]
		"resolution":
			var width=sqrt(v.intrinsic*v.intrinsic+v.instrument*v.instrument)
			out=[item("Total Gaussian FWHM",width,"eV"),item("Required peak separation",v.factor*width,"eV")]
			note="Passes the declared separation rule." if v.separation>=v.factor*width else "Does not pass the declared separation rule."
		"tile":
			if v.reference<=0.0:return failure("Clean Cu reference rate must be positive.")
			var cu_rate=v.cu/v.exposure
			var carbon_rate=v.carbon/v.exposure
			out=[item("Cu count rate",cu_rate,"counts/s"),item("Carbon count rate",carbon_rate,"counts/s"),item("Cu / clean Cu",cu_rate/v.reference,"fraction")]
			note="COVERED: both strict classification conditions pass." if cu_rate/v.reference<v.cu_limit and carbon_rate>v.c_limit else "NOT COVERED under this exercise's two-condition rule."
		"coverage":
			if v.covered>v.total:return failure("Covered area cannot exceed total sampled area.")
			out=[item("Covered area fraction",v.covered/v.total,"fraction"),item("Covered area percent",100.0*v.covered/v.total,"%")]
		"count_known","count_measured":
			if v.signal<=0.0:return failure("A positive net signal rate is needed for this target-dwell calculation.")
			var variance_rate=v.signal+(2.0 if id=="count_measured" else 1.0)*v.background
			var dwell=v.target*v.target*variance_rate/(v.signal*v.signal)
			out=[item("Expected net S at supplied dwell",v.signal*v.time,"counts"),item("Expected B at supplied dwell",v.background*v.time,"counts"),item("SNR at supplied dwell",v.signal*sqrt(v.time)/sqrt(variance_rate)),item("Target dwell PER acquisition",dwell,"s")]
			if id=="count_measured":out.append(item("Two sequential acquisitions",2.0*dwell,"s"))
		"uniform_inverse","uniform_uncertainty":
			if v.ratio<=0.0 or v.ratio>1.0:return failure("Normalized ratio must be greater than 0 and at most 1.")
			out=[item("Uniform overlayer thickness",-v.length*c*log(v.ratio),"nm")]
			if id=="uniform_uncertainty":out.append(item("Combined standard uncertainty",sqrt(pow(log(v.ratio)*v.u_length,2)+pow(v.length*v.u_ratio/v.ratio,2)),"nm"))
		"uniform_forward":
			var r=exp(-v.thickness/(v.length*c))
			out=[item("Normalized substrate ratio",r,"fraction"),item("Substrate percent",100.0*r,"%")]
		"patchy_forward":
			var r=1.0-v.coverage+v.coverage*exp(-v.thickness/(v.length*c))
			out=[item("Normalized substrate ratio",r,"fraction"),item("Substrate percent",100.0*r,"%")]
		"patchy_inverse":
			if v.coverage<=0.0:return failure("Thickness is not identifiable when coverage is zero.")
			var u=(v.ratio-1.0+v.coverage)/v.coverage
			if u<=0.0 or u>1.0:return failure("With this coverage, R must be above 1-f and at most 1. A boundary R=1-f only gives a saturated/thick limit.")
			out=[item("Thickness on covered patches",-v.length*c*log(u),"nm")]
		"gap":
			if v.observed<0.0 or v.observed>1.0 or v.predicted<0.0 or v.predicted>1.0:return failure("Enter ratios between 0 and 1, not percentages.")
			out=[item("Observed minus uniform",100.0*(v.observed-v.predicted),"percentage points")]
		"two_angle":
			if v.normal<=0.0 or v.normal>=1.0 or v.grazing<=0.0 or v.grazing>=v.normal:return failure("Need 0 < R60 < R0 < 1. A clean/no-layer pair cannot identify coverage and thickness.")
			var u=(v.normal-v.grazing)/(1.0-v.normal)
			if u<=0.0 or u>=1.0:return failure("No finite positive patch thickness fits these two ratios under this model.")
			var f=(1.0-v.normal)/(1.0-u)
			if f<=0.0 or f>1.000000001:return failure("These ratios imply coverage above 1; check precision, normalization or the model.")
			out=[item("Fitted covered fraction",minf(f,1.0),"fraction"),item("Fitted patch thickness",-v.length*log(u),"nm")]
		"carbon":
			var response=v.coverage*(1.0-exp(-v.thickness/v.length))
			out=[item("Total normalized carbon response",response,"fraction"),item("Same response as percent",100.0*response,"%")]
		"difference":
			var difference=v.suspect-v.reference
			var u=sqrt(v.u1*v.u1+v.u2*v.u2)
			out=[item("Suspect/later minus reference/earlier",difference),item("Combined STANDARD uncertainty",u),item("Declared absolute threshold",v.k*u)]
			note="Difference exceeds the declared threshold." if abs(difference)>v.k*u else "No difference resolved under the declared threshold; this does not prove equality."
		"resistance":
			var treated=v.after-v.before
			var control=v.control_after-v.control_before
			out=[item("Treated after minus before",treated,"ohms"),item("Control after minus before",control,"ohms"),item("Control-adjusted change",treated-control,"ohms")]
		"transfer":
			var pre=1.0-v.pre_f+v.pre_f*exp(-v.pre_t/(v.length*c))
			var post=1.0-v.post_f+v.post_f*exp(-v.post_t/(v.length*c))
			out=[item("PRE substrate percent",100.0*pre,"%"),item("POST substrate percent",100.0*post,"%"),item("POST minus PRE",100.0*(post-pre),"percentage points")]
		_:return failure("Choose one of the listed equation tools.")
	for result in out:
		if not is_finite(result.value):return failure("Result is outside the finite number range. Check the inputs.")
	return {"ok":true,"results":out,"message":note}
